import 'dart:convert';
import 'package:http/http.dart' as http;
import 'auth_service.dart';
import 'api_constants.dart';

class ApiService {
  // Add this to your ApiService class
  static Future<Map<String, dynamic>> register(Map<String, dynamic> userData) async {
    final url = Uri.parse('${ApiConstants.baseUrl}/auth/register/');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(userData),
    );

    if (response.statusCode == 201) {
      return jsonDecode(response.body); // Returns the user data including the role
    } else {
      throw Exception('Registration failed');
    }
  }
  
  // ── Generic GET ────────────────────────────────────────────────────────────
  static Future<List<dynamic>> get(String endpoint) async {
    // USE CENTRALIZED HEADERS
    final headers = await AuthService.authHeaders();
    
    String fullUrl = endpoint.startsWith('http') ? endpoint : '${ApiConstants.baseUrl}$endpoint';
    
    print("DEBUG: Calling GET: $fullUrl");
    print("DEBUG: Headers: $headers");

    final response = await http.get(Uri.parse(fullUrl), headers: headers);

    if (response.statusCode == 200) {
      return jsonDecode(response.body) as List<dynamic>;
    } else {
      print("DEBUG: Server error ${response.statusCode}: ${response.body}");
      throw ApiException(statusCode: response.statusCode, message: 'Failed: ${response.statusCode}');
    }
  }

  // ── Faculty Specific ───────────────────────────────────────────────────────
  // ── Faculty Specific ───────────────────────────────────────────────────────
  static Future<List<dynamic>> getFacultyRegistrations() async {
    // We use the generic 'get' method which handles the URL, Headers, and Logging automatically
    try {
      return await get(ApiConstants.facultyRegistrations) as List<dynamic>;
    } catch (e) {
      print("DEBUG: Error fetching faculty registrations: $e");
      // Re-throw or return an empty list depending on your preference
      throw Exception("Could not load faculty registrations");
    }
  }

  // ── Generic POST ───────────────────────────────────────────────────────────
  static Future<dynamic> post(String url, Map<String, dynamic> body) async {
    final headers = await AuthService.authHeaders();
    final res = await http.post(
      Uri.parse(url),
      headers: headers,
      body: jsonEncode(body),
    );
    return _handle(res);
  }

  // ── Generic PATCH ────────────────────────────────────────────────────────
  static Future<dynamic> patch(String url, [Map<String, dynamic>? body]) async {
    final headers = await AuthService.authHeaders();
    final res = await http.patch(
      Uri.parse(url),
      headers: headers,
      body: body != null ? jsonEncode(body) : null,
    );
    return _handle(res);
  }

  // ── Generic DELETE ───────────────────────────────────────────────────────
  static Future<dynamic> delete(String url) async {
    final headers = await AuthService.authHeaders();
    final res = await http.delete(Uri.parse(url), headers: headers);
    if (res.statusCode == 204) return {'success': true};
    return _handle(res);
  }

  // ── Response handler ─────────────────────────────────────────────────────
  static dynamic _handle(http.Response res) {
    if (res.body.isEmpty) return null;
    final decoded = jsonDecode(res.body);
    if (res.statusCode >= 200 && res.statusCode < 300) return decoded;
    throw ApiException(
      statusCode: res.statusCode,
      message: _extractMessage(decoded),
    );
  }

  static String _extractMessage(dynamic body) {
    if (body is Map) {
      if (body.containsKey('error'))   return body['error'].toString();
      if (body.containsKey('detail'))  return body['detail'].toString();
      return body.values.expand((v) => v is List ? v : [v]).join(', ');
    }
    return body.toString();
  }

  // ── Resource-specific helpers ────────────────────────────────────────────
  static Future<List<dynamic>> getCourses() async =>
      await get(ApiConstants.courses) as List;

  static Future<List<dynamic>> getExams({int? courseId}) async {
    String endpoint = ApiConstants.exams;
    if (courseId != null) {
      endpoint += endpoint.contains('?') ? '&' : '?';
      endpoint += 'course_id=$courseId';
    }
    return await get(endpoint);
  }

  static Future<dynamic> registerForExam(int examId) async =>
      await post(ApiConstants.registrations, {'exam': examId});

  static Future<List<dynamic>> getMyRegistrations() async =>
      await get(ApiConstants.registrations) as List;

  static Future<List<dynamic>> getMyHallTickets() async =>
      await get(ApiConstants.hallTickets) as List;

  static Future<List<dynamic>> getNotifications() async =>
      await get(ApiConstants.notifications) as List;

  static Future<void> markNotificationRead(int id) async =>
      await patch(ApiConstants.markNotificationRead(id));

  static Future<void> markAllNotificationsRead() async =>
      await patch(ApiConstants.markAllNotificationsRead());

  static Future<dynamic> approveRegistration(int id) async =>
      await patch(ApiConstants.approveRegistration(id));

  static Future<dynamic> rejectRegistration(int id) async =>
      await patch(ApiConstants.rejectRegistration(id));
}

class ApiException implements Exception {
  final int statusCode;
  final String message;
  ApiException({required this.statusCode, required this.message});

  @override
  String toString() => 'ApiException($statusCode): $message';
}