from rest_framework import viewsets, permissions
from .models import Exam
from .serializers import ExamSerializer


class IsAdminOrReadOnly(permissions.BasePermission):
    def has_permission(self, request, view):
        if request.method in permissions.SAFE_METHODS:
            return request.user.is_authenticated
        return request.user.is_authenticated and request.user.role == 'admin'


class ExamViewSet(viewsets.ModelViewSet):
    queryset = Exam.objects.select_related('faculty').all()
    serializer_class = ExamSerializer
    permission_classes = [IsAdminOrReadOnly]

    def get_queryset(self):
        qs = super().get_queryset()
        course_id = self.request.query_params.get('course')
        if course_id:
            qs = qs.filter(course_id=course_id)
        return qs
        if self.request.user.role == 'faculty':
            return Exam.objects.filter(faculty=self.request.user)
        # Otherwise, show all exams (or add other filters as needed)
        return Exam.objects.all()

# backend/exams/views.py (or whichever app handles faculty data)
from rest_framework.views import APIView
from rest_framework.response import Response
from users.permissions import IsFaculty # Import the new permission

class FacultyDashboardView(APIView):
    # Apply the permission here:
    permission_classes = [IsFaculty]

    def get(self, request):
        return Response({"message": "Welcome, Faculty Member!"})
    
from rest_framework.permissions import IsAuthenticated

class ExamListView(APIView):
    permission_classes = [IsAuthenticated] # <--- Ensure this line exists!
