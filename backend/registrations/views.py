from rest_framework import viewsets, permissions, status
from rest_framework.decorators import action
from rest_framework.response import Response
from django.http import HttpResponse
from django.template.loader import get_template
from xhtml2pdf import pisa

from .models import Registration, HallTicket
from .serializers import (
    RegistrationSerializer,
    RegistrationStatusSerializer,
    HallTicketSerializer,
)
from notifications.utils import send_notification


class IsAdmin(permissions.BasePermission):
    def has_permission(self, request, view):
        return request.user.is_authenticated and request.user.role == 'admin'


class IsStudent(permissions.BasePermission):
    def has_permission(self, request, view):
        return request.user.is_authenticated and request.user.role == 'student'


# ─────────────────────────────────────────────
# Registration ViewSet
# ─────────────────────────────────────────────
class RegistrationViewSet(viewsets.ModelViewSet):
    serializer_class = RegistrationSerializer
    http_method_names = ['get', 'post', 'delete', 'head', 'options']

    def create(self, request, *args, **kwargs):
        # 1. Get the exam ID from the request data
        exam_id = request.data.get('exam')
        
        # 2. Check if this specific student is already registered for this specific exam
        if Registration.objects.filter(student=request.user, exam_id=exam_id).exists():
            return Response(
                {"error": "You have already registered for this exam."}, 
                status=status.HTTP_400_BAD_REQUEST
            )
        
        # 3. If not, proceed with the default create logic (saving the registration)
        return super().create(request, *args, **kwargs)
    

    def get_permissions(self):
        if self.action in ('list', 'retrieve'):
            return [permissions.IsAuthenticated()]
        if self.action in ('approve', 'reject'):
            return [IsAdmin()]
        return [IsStudent()]

    def get_queryset(self):
        user = self.request.user
        if user.role == 'admin':
            return Registration.objects.select_related('student', 'exam').all()
        return Registration.objects.select_related('student', 'exam').filter(student=user)

    def perform_create(self, serializer):
        """Student registers for an exam."""
        serializer.save(student=self.request.user)

    @action(detail=True, methods=['patch'], permission_classes=[IsAdmin])
    def approve(self, request, pk=None):
        registration = self.get_object()
        # In your registration view (pseudo-code)

        
        # 1. Enforce: Only 'pending' can be 'approved'
        if registration.status != 'pending':
            return Response({'error': 'Registration is not pending.'}, status=400)
        
        # 2. Update Status
        registration.status = 'approved'
        registration.save()
        
        # 3. Trigger Hall Ticket Generation (Requirement 3.4) 
        # Check if AdmitCard exists, if not, create it
        AdmitCard.objects.get_or_create(
            registration=registration,
            defaults={'exam_center': registration.exam.venue} 
        )
        
        # 4. Notify Student [cite: 127]
        send_notification(registration.student, "Your registration is approved. Hall ticket generated.")
        
        return Response({'status': 'approved'})

    @action(detail=True, methods=['patch'], permission_classes=[IsAdmin])
    def reject(self, request, pk=None):
        registration = self.get_object()
        if registration.status != 'pending':
            return Response(
                {'error': 'Only pending registrations can be rejected'},
                status=status.HTTP_400_BAD_REQUEST,
            )
        registration.status = 'rejected'
        registration.save()

        send_notification(
            user=registration.student,
            message=f"Your registration for {registration.exam.subject_name} has been rejected.",
            notif_type='rejection',
        )
        return Response(RegistrationSerializer(registration).data)


# ─────────────────────────────────────────────
# HallTicket ViewSet
# ─────────────────────────────────────────────
class HallTicketViewSet(viewsets.ModelViewSet):
    serializer_class = HallTicketSerializer
    http_method_names = ['get', 'post', 'head', 'options']

    def get_permissions(self):
        if self.action == 'create':
            return [IsAdmin()]
        return [permissions.IsAuthenticated()]

    def get_queryset(self):
        user = self.request.user
        if user.role == 'admin':
            return HallTicket.objects.select_related('student', 'exam').all()
        return HallTicket.objects.select_related('student', 'exam').filter(student=user)

    def perform_create(self, serializer):
        """Admin generates a hall ticket for an approved registration."""
        student = serializer.validated_data.get('student')
        exam = serializer.validated_data.get('exam')

        # Verify registration is approved
        try:
            reg = Registration.objects.get(student=student, exam=exam)
        except Registration.DoesNotExist:
            from rest_framework.exceptions import ValidationError
            raise ValidationError('No registration found for this student and exam.')

        if reg.status != 'approved':
            from rest_framework.exceptions import ValidationError
            raise ValidationError('Hall ticket can only be issued for approved registrations.')

        hall_ticket = serializer.save()

        send_notification(
            user=student,
            message=f"Your hall ticket for {exam.subject_name} has been issued. Seat: {hall_ticket.seat_number}, Hall: {hall_ticket.hall_name}.",
            notif_type='hall_ticket',
        )
    def generate_hall_ticket(request, registration_id):
    # 1. Fetch the registration data
        registration = Registration.objects.get(id=registration_id)
        
        # 2. Render HTML template with registration data
        template_path = 'hall_ticket_template.html'
        context = {'reg': registration}
        template = get_template(template_path)
        html = template.render(context)
        
        # 3. Create PDF
        response = HttpResponse(content_type='application/pdf')
        response['Content-Disposition'] = f'filename="hall_ticket_{registration.id}.pdf"'
        
        pisa_status = pisa.CreatePDF(html, dest=response)
        
        if pisa_status.err:
            return HttpResponse('Errors', status=400)
        return response
    @action(detail=True, methods=['get'])
    def download_pdf(self, request, pk=None):
        hall_ticket = self.get_object()
        
        # 1. Render HTML template with data
        template_path = 'hall_ticket_template.html'
        context = {'ticket': hall_ticket}
        template = get_template(template_path)
        html = template.render(context)
        
        # 2. Create PDF response
        response = HttpResponse(content_type='application/pdf')
        response['Content-Disposition'] = f'filename="hall_ticket_{hall_ticket.id}.pdf"'
        
        # 3. Generate PDF
        pisa_status = pisa.CreatePDF(html, dest=response)
        
        if pisa_status.err:
            return HttpResponse('Errors generating PDF', status=400)
        return response
            

# backend/registrations/views.py
from rest_framework import generics
from .models import Registration
from .serializers import RegistrationSerializer
from users.permissions import IsFaculty

class FacultyStudentListView(generics.ListAPIView):
    serializer_class = RegistrationSerializer
    permission_classes = [IsFaculty]

    def get_queryset(self):
        # The SRS says faculty view students for "their subjects"
        # Ensure your Exam model has a 'faculty' or 'subject_teacher' link
        return Registration.objects.filter(exam__faculty=self.request.user)

from rest_framework import generics
from .models import Registration
from .serializers import RegistrationSerializer
from users.permissions import IsFaculty

class FacultyStudentListView(generics.ListAPIView):
    serializer_class = RegistrationSerializer
    permission_classes = [IsFaculty]

    def get_queryset(self):
        # Filters registrations so faculty only see students for their own exams
        return Registration.objects.filter(exam__faculty=self.request.user)
    
from rest_framework.views import APIView
from rest_framework.response import Response
from django.db.models import Count
from .models import Registration

class RegistrationReportView(APIView):
    permission_classes = [IsAdmin] # Ensure only Admins can access

    def get(self, request):
        # SRS Requirement: Subject-wise registration count report
        report = Registration.objects.values('exam__subject_name') \
                             .annotate(count=Count('id'))
        return Response(report)
