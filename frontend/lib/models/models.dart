// ─────────────────────────────────────────────
// User
// ─────────────────────────────────────────────
class UserModel {
  final int id;
  final String username;
  final String email;
  final String role;

  UserModel({
    required this.id,
    required this.username,
    required this.email,
    required this.role,
  });

  factory UserModel.fromJson(Map<String, dynamic> j) => UserModel(
        id:       j['id'],
        username: j['username'],
        email:    j['email'],
        role:     j['role'],
      );
}

// ─────────────────────────────────────────────
// Course
// ─────────────────────────────────────────────
class CourseModel {
  final int id;
  final String title;
  final String description;

  CourseModel({required this.id, required this.title, required this.description});

  factory CourseModel.fromJson(Map<String, dynamic> j) => CourseModel(
        id:          j['id'],
        title:       j['title'],
        description: j['description'] ?? '',
      );
}

// ─────────────────────────────────────────────
// Exam
// ─────────────────────────────────────────────
class ExamModel {
  final int id;
  final int courseId;
  final String courseTitle;
  final String subjectCode;
  final String subjectName;
  final String examDate;
  final String examTime;
  final int duration;
  final String venue;

  ExamModel({
    required this.id,
    required this.courseId,
    required this.courseTitle,
    required this.subjectCode,
    required this.subjectName,
    required this.examDate,
    required this.examTime,
    required this.duration,
    required this.venue,
  });

  factory ExamModel.fromJson(Map<String, dynamic> j) {
    final course = j['course_detail'] as Map<String, dynamic>?;
    return ExamModel(
      id:          j['id'],
      courseId:    j['course'],
      courseTitle: course?['title'] ?? '',
      subjectCode: j['subject_code'],
      subjectName: j['subject_name'],
      examDate:    j['exam_date'],
      examTime:    j['exam_time'],
      duration:    j['duration'],
      venue:       j['venue'],
    );
  }
}

// ─────────────────────────────────────────────
// Registration
// ─────────────────────────────────────────────
class RegistrationModel {
  final int id;
  final String status;
  final ExamModel? exam;
  final UserModel? student;
  final String registeredAt;

  RegistrationModel({
    required this.id,
    required this.status,
    this.exam,
    this.student,
    required this.registeredAt,
  });

  factory RegistrationModel.fromJson(Map<String, dynamic> j) => RegistrationModel(
        id:           j['id'],
        status:       j['status'],
        registeredAt: j['registered_at'] ?? '',
        exam: j['exam_detail'] != null
            ? ExamModel.fromJson(j['exam_detail'])
            : null,
        student: j['student_detail'] != null
            ? UserModel.fromJson(j['student_detail'])
            : null,
      );
}

// ─────────────────────────────────────────────
// HallTicket
// ─────────────────────────────────────────────
class HallTicketModel {
  final int id;
  final String seatNumber;
  final String hallName;
  final ExamModel? exam;
  final UserModel? student;
  final String issuedAt;

  HallTicketModel({
    required this.id,
    required this.seatNumber,
    required this.hallName,
    this.exam,
    this.student,
    required this.issuedAt,
  });

  factory HallTicketModel.fromJson(Map<String, dynamic> j) => HallTicketModel(
        id:         j['id'],
        seatNumber: j['seat_number'],
        hallName:   j['hall_name'],
        issuedAt:   j['issued_at'] ?? '',
        exam: j['exam_detail'] != null
            ? ExamModel.fromJson(j['exam_detail'])
            : null,
        student: j['student_detail'] != null
            ? UserModel.fromJson(j['student_detail'])
            : null,
      );
}

// ─────────────────────────────────────────────
// Notification
// ─────────────────────────────────────────────
class NotificationModel {
  final int id;
  final String message;
  final String type;
  final bool isRead;
  final String createdAt;

  NotificationModel({
    required this.id,
    required this.message,
    required this.type,
    required this.isRead,
    required this.createdAt,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> j) => NotificationModel(
        id:        j['id'],
        message:   j['message'],
        type:      j['type'],
        isRead:    j['is_read'],
        createdAt: j['created_at'] ?? '',
      );
}
