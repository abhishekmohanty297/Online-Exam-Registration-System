class ApiConstants {
  // ── Change this to your machine's local IP when testing on a physical device ──
  // Use 10.0.2.2 for Android emulator (maps to localhost on host machine)
  // Use this for running in Chrome
  static const String baseUrl = 'http://127.0.0.1:8000';  

  // Auth
  static const String login    = '$baseUrl/auth/login/';
  static const String register = '$baseUrl/auth/register/';
  static const String profile  = '$baseUrl/auth/profile/';
  static const String refresh  = '$baseUrl/auth/token/refresh/';

  // Resources
  static const String courses       = '$baseUrl/api/courses/';
  static const String exams         = '$baseUrl/api/exams/';
  static const String registrations = '$baseUrl/api/registrations/';
  static const String hallTickets   = '$baseUrl/api/hall-tickets/';
  static const String notifications = '$baseUrl/api/notifications/';

  // Action helpers
  static String approveRegistration(int id) => '$baseUrl/registrations/$id/approve/';
  static String rejectRegistration(int id)  => '$baseUrl/registrations/$id/reject/';
  static String markNotificationRead(int id) => '$baseUrl/notifications/$id/mark_read/';
  static String markAllNotificationsRead()   => '$baseUrl/notifications/mark_all_read/';

  
  
  // Add this line so your ApiService can find the path
  // Change your constant to match the Django path exactly
  // Change your constant to this:
  static const String facultyRegistrations = '/api/faculty/students/';
}
