
import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = 'https://YOUR_VPS_DOMAIN_OR_IP/api';

  static Future<Map<String, dynamic>> post(String path, Map<String, dynamic> body) async {
    final response = await http.post(
      Uri.parse('$baseUrl/$path'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return jsonDecode(response.body);
    }
    throw Exception('API error: ${response.statusCode} ${response.body}');
  }

  static Future<List<dynamic>> getAdminRequests(String token) async {
    final response = await http.get(
      Uri.parse('$baseUrl/admin/requests'),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return jsonDecode(response.body);
    }
    throw Exception('API error: ${response.statusCode} ${response.body}');
  }

  static Future<Map<String, dynamic>> adminLogin(String username, String password) {
    return post('auth/login', {'username': username, 'password': password});
  }

  static Future<void> updateStatus(String token, int id, String status) async {
    final response = await http.patch(
      Uri.parse('$baseUrl/admin/requests/$id/status'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({'status': status}),
    );
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('API error: ${response.statusCode} ${response.body}');
    }
  }
}
