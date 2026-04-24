from rest_framework import serializers
from .models import Exam
from courses.serializers import CourseSerializer


class ExamSerializer(serializers.ModelSerializer):
    course_detail = CourseSerializer(source='course', read_only=True)

    class Meta:
        model = Exam
        fields = (
            'id', 'course', 'course_detail',
            'subject_code', 'subject_name',
            'exam_date', 'exam_time', 'duration', 'venue',
            'created_at', 'updated_at','faculty',
        )
        read_only_fields = ('id', 'created_at', 'updated_at')
