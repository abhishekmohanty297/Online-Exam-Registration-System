from django.urls import path, include
from rest_framework.routers import DefaultRouter
from .views import RegistrationViewSet, HallTicketViewSet
from .views import FacultyStudentListView

router = DefaultRouter()
router.register(r'registrations', RegistrationViewSet, basename='registration')
router.register(r'hall-tickets', HallTicketViewSet, basename='hall-ticket')

urlpatterns = [
    path('', include(router.urls)),
    path('faculty/students/', FacultyStudentListView.as_view(), name='faculty-students'),
]

