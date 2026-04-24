from rest_framework import viewsets, permissions
from rest_framework.response import Response
from rest_framework import status

from .models import Course
from .serializers import CourseSerializer
from rest_framework.permissions import AllowAny


class IsAdminUser(permissions.BasePermission):
    """Only admin role users can modify."""
    def has_permission(self, request, view):
        if request.method in permissions.SAFE_METHODS:
            return request.user.is_authenticated
        return request.user.is_authenticated and request.user.role == 'admin'


class CourseViewSet(viewsets.ModelViewSet):
    queryset = Course.objects.all()
    serializer_class = CourseSerializer
    permission_classes = [AllowAny]
    authentication_classes = []

def get_permissions(self):
        # Admin only for write actions, everyone can read
        if self.action in ['create', 'update', 'destroy']:
            return [permissions.IsAdminUser()]
        return [permissions.IsAuthenticated()]

from rest_framework import generics
from .models import Course
from .serializers import CourseSerializer

class CourseListCreateView(generics.ListCreateAPIView):
    queryset = Course.objects.all()
    serializer_class = CourseSerializer
    permission_classes = [AllowAny]
