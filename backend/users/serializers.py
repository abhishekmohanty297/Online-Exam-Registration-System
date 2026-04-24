# backend/users/serializers.py
from rest_framework import serializers
from django.contrib.auth import get_user_model

User = get_user_model()

# 1. The Security-Fixed RegisterSerializer
class RegisterSerializer(serializers.ModelSerializer):
    password = serializers.CharField(write_only=True, min_length=6)

    class Meta:
        model = User
        # 1. Add 'role' to fields so Django accepts the input
        fields = ('id', 'username', 'email', 'password', 'role')

    def create(self, validated_data):
        # 2. Extract the role from the data (default to 'student' if missing)
        role = validated_data.pop('role', 'student')
        
        # Security: Strictly forbid admin registration via API
        if role == 'admin':
            raise serializers.ValidationError({"role": "Registration as admin is not allowed."})
            
        # 3. Create the user
        user = User.objects.create_user(**validated_data)
        
        # 4. Use the extracted role instead of overwriting it to 'student'
        user.role = role 
        user.save()
        
        return user

# 2. Ensure this class exists for UserSerializer
class UserSerializer(serializers.ModelSerializer):
    class Meta:
        model = User
        fields = ('id', 'username', 'email', 'role')