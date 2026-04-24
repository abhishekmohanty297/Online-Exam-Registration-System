from django.contrib import admin
from django.urls import path, include
from rest_framework.routers import DefaultRouter
from courses.views import CourseViewSet
# 1. Import the view directly here
from rest_framework_simplejwt.views import TokenRefreshView 

router = DefaultRouter()
router.register(r'courses', CourseViewSet)

urlpatterns = [
    path('admin/', admin.site.urls),

    # Auth routes (Users app)
    path('api/auth/', include('users.urls')),
    
    # 2. Use the view directly, do NOT use include()
    path('api/auth/token/refresh/', TokenRefreshView.as_view(), name='token_refresh'),

    # App routes
    path('api/', include('courses.urls')),
    path('api/', include('exams.urls')),
    path('api/', include('registrations.urls')),
    path('api/', include('notifications.urls')),
    path('', include(router.urls)),
    path('auth/', include('users.urls')),
    
]




