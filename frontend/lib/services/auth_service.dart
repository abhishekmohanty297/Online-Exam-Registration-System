import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'api_constants.dart';

class AuthService {
  static const _accessKey = 'access_token';
  static const _refreshKey = 'refresh_token';
  static const _roleKey = 'user_role';
  static const _userKey = 'user_data';

  static Future<Map<String, dynamic>?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userString = prefs.getString('user_data');
    
    if (userString != null) {
      return jsonDecode(userString) as Map<String, dynamic>;
    }
    return null;
  }

  // ── Token helpers ──────────────────────────────────────────────────────────

  // Example of how you should be saving it during login:
  // Keep this version and ensure keys match your backend response

  //static Future<String?> getToken() async {
   // final prefs = await SharedPreferences.getInstance();
   // return prefs.getString(
   //     'auth_token'); // 'auth_token' must match the key you used to save it
  //}
  // Inside your AuthService class
  static Future<void> logout() async {
    // Clear the stored token (using shared_preferences or flutter_secure_storage)
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token'); 
  }

  static Future<String?> getAccessToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_accessKey); // This uses the correct 'access_token' key
  }

  static Future<String?> getRole() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_roleKey);
  }

  static Future<Map<String, dynamic>?> getCachedUser() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_userKey);
    if (raw == null) return null;
    return jsonDecode(raw) as Map<String, dynamic>;
  }

  static Future<void> _saveSession(Map<String, dynamic> data) async {
    final prefs = await SharedPreferences.getInstance();
    
    // Check if tokens exist inside a 'tokens' key or are top level
    final tokens = data.containsKey('tokens') ? data['tokens'] : data;
    final accessToken = tokens['access']?.toString();
    final refreshToken = tokens['refresh']?.toString();

    // Get user info
    final user = data.containsKey('user') ? data['user'] : data;
    final role = user['role']?.toString() ?? 'student';

    if (accessToken != null) await prefs.setString(_accessKey, accessToken);
    if (refreshToken != null) await prefs.setString(_refreshKey, refreshToken);

    await prefs.setString(_roleKey, role);
    await prefs.setString(_userKey, jsonEncode(user));
  }

  

  

  // ── Auth header ────────────────────────────────────────────────────────────

  static Future<Map<String, String>> authHeaders() async {
    final token = await getAccessToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // ── Register ───────────────────────────────────────────────────────────────

  static Future<Map<String, dynamic>> register({
    required String username,
    required String email,
    required String password,
    required String role, // Changed to required to ensure UI sends it
}) async {
  try {
    final res = await http.post(
      Uri.parse(ApiConstants.register),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'username': username,
        'email': email,
        'password': password,
        'role': role, // This now matches your updated Django Serializer
      }),
    );

    // Decode the response
    final body = jsonDecode(res.body) as Map<String, dynamic>;

    if (res.statusCode == 201 || res.statusCode == 200) {
      // Save session (tokens, etc.)
      await _saveSession(body);
      
      // Return success along with the full user data (which now includes 'role')
      return {'success': true, 'data': body};
    } else {
      // Return the error so RegisterScreen can show it in the SnackBar
      return {'success': false, 'error': body};
    }
  } catch (e) {
    // Handle network exceptions
    return {'success': false, 'error': e.toString()};
  }
}

  // ── Login ──────────────────────────────────────────────────────────────────

  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      final res = await http.post(
        Uri.parse(ApiConstants.login),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );

      // 1. ALWAYS print the raw response to debug what the server is actually sending
      print("DEBUG: Server response: ${res.body}");

      if (res.statusCode == 200) {
        final body = jsonDecode(res.body) as Map<String, dynamic>;

        // 2. Validate that the success response actually contains the keys we need
        if (body.containsKey('tokens') && body.containsKey('user')) {
          await _saveSession(body);
          return {'success': true, 'data': body};
        } else {
          return {
            'success': false,
            'error': 'Server response missing user/token data.'
          };
        }
      } else {
        // 3. Handle errors (400, 401, etc.) gracefully
        final body = jsonDecode(res.body);
        String errorMsg = 'Login failed.';
        if (body is Map && body.containsKey('detail')) {
          errorMsg = body['detail'].toString();
        } else if (body is Map && body.containsKey('error')) {
          errorMsg = body['error'].toString();
        }
        return {'success': false, 'error': errorMsg};
      }
    } catch (e) {
      return {'success': false, 'error': 'Connection error: $e'};
    }
  }
  // ── Check logged in ────────────────────────────────────────────────────────

  static Future<bool> isLoggedIn() async {
    final token = await getAccessToken();
    return token != null;
  }
}
