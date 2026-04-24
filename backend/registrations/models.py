from django.db import models
from django.conf import settings
from exams.models import Exam


class Registration(models.Model):
    STATUS_CHOICES = (
        ('pending',  'Pending'),
        ('approved', 'Approved'),
        ('rejected', 'Rejected'),
    )

    id = models.AutoField(primary_key=True)
    student = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.CASCADE,
        related_name='registrations',
        limit_choices_to={'role': 'student'},
    )
    exam = models.ForeignKey(Exam, on_delete=models.CASCADE, related_name='registrations')
    status = models.CharField(max_length=10, choices=STATUS_CHOICES, default='pending')
    registered_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        db_table = 'registrations'
        unique_together = ('student', 'exam')   # prevent duplicate registrations
        ordering = ['-registered_at']

    def __str__(self):
        return f"{self.student.username} → {self.exam.subject_code} [{self.status}]"


class HallTicket(models.Model):
    id = models.AutoField(primary_key=True)
    student = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.CASCADE,
        related_name='hall_tickets',
    )
    exam = models.ForeignKey(Exam, on_delete=models.CASCADE, related_name='hall_tickets')
    seat_number = models.CharField(max_length=20)
    hall_name = models.CharField(max_length=100)
    issued_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = 'hall_tickets'
        unique_together = ('student', 'exam')

    def __str__(self):
        return f"HallTicket | {self.student.username} | {self.exam.subject_code} | Seat {self.seat_number}"
    
class AdmitCard(models.Model):
    registration = models.OneToOneField(Registration, on_delete=models.CASCADE)
    exam_center = models.CharField(max_length=255)
