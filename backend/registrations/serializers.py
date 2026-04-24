from rest_framework import serializers
from .models import Registration, HallTicket
from exams.serializers import ExamSerializer
from users.serializers import UserSerializer


class RegistrationSerializer(serializers.ModelSerializer):
    exam_detail = ExamSerializer(source='exam', read_only=True)
    student_detail = UserSerializer(source='student', read_only=True)

    class Meta:
        model = Registration
        fields = (
            'id', 'student', 'student_detail',
            'exam', 'exam_detail',
            'status', 'registered_at', 'updated_at',
        )
        read_only_fields = ('id', 'student', 'status', 'registered_at', 'updated_at')


class RegistrationStatusSerializer(serializers.ModelSerializer):
    """Used by admin to approve / reject."""
    class Meta:
        model = Registration
        fields = ('id', 'status')


class HallTicketSerializer(serializers.ModelSerializer):
    exam_detail = ExamSerializer(source='exam', read_only=True)
    student_detail = UserSerializer(source='student', read_only=True)

    class Meta:
        model = HallTicket
        fields = (
            'id', 'student', 'student_detail',
            'exam', 'exam_detail',
            'seat_number', 'hall_name', 'issued_at',
        )
        read_only_fields = ('id', 'student', 'issued_at')
