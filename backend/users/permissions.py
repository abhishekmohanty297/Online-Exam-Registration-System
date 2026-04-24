# backend/users/permissions.py
from rest_framework import permissions

class IsFaculty(permissions.BasePermission):
    """
    Custom permission to only allow access to users with the 'faculty' role.
    """
    def has_permission(self, request, view):
        # 1. Check if user is logged in
        # 2. Check if the user's 'role' attribute is set to 'faculty'
        return bool(
            request.user and 
            request.user.is_authenticated and 
            getattr(request.user, 'role', None) == 'faculty'
        )