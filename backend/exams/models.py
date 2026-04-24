from django.db import models
from django.conf import settings
from courses.models import Course

class Exam(models.Model):
    # Core fields
    # Find these lines in models.py and add default="..."
    subject_code = models.CharField(max_length=20, unique=True, default='TEMP_CODE')
    subject_name = models.CharField(max_length=255, default='Unknown')
    venue = models.CharField(max_length=255, default='TBD')
    duration = models.PositiveIntegerField(help_text='Duration in minutes', default=60)
    # Add a default for exam_time as well if needed
    exam_time = models.TimeField(default='10:00:00')
    
    # Relationships
    course = models.ForeignKey(Course, on_delete=models.CASCADE, related_name='exams')
    faculty = models.ForeignKey(
        settings.AUTH_USER_MODEL, 
        on_delete=models.CASCADE, 
        default=1, # Ensure you have a user with ID 1, or handle this appropriately
        limit_choices_to={'role': 'faculty'},
        related_name='taught_exams'
    )
    
    # Details
    exam_date = models.DateField()
    exam_time = models.TimeField()
    duration = models.PositiveIntegerField(help_text='Duration in minutes')
    venue = models.CharField(max_length=255)
    
    # Timestamps
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        db_table = 'exams'
        ordering = ['exam_date', 'exam_time']

    def __str__(self):
        return f"{self.subject_code} - {self.subject_name}"