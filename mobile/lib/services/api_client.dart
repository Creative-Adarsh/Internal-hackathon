import 'dart:convert';
import 'dart:io' show File, Platform;
import 'package:flutter/foundation.dart' show debugPrint, kIsWeb;
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiClient {
  static const String _envBaseUrl = String.fromEnvironment('API_BASE_URL', defaultValue: '');

  static String get baseUrl {
    if (_envBaseUrl.isNotEmpty) return _envBaseUrl;
    if (kIsWeb) return 'http://localhost:3000';
    try {
      if (Platform.isAndroid || Platform.isIOS) {
        // USB-connected phone: `adb reverse tcp:3000 tcp:3000` tunnels the
        // device's localhost:3000 to the PC's backend over the cable, so this
        // works regardless of Wi-Fi/LAN IP/firewall.
        return 'http://localhost:3000';
      }
    } catch (_) {}
    return 'http://localhost:3000';
  }

  static String resolveUrl(String? path) {
    if (path == null || path.isEmpty) return '';
    if (path.startsWith('http://') || path.startsWith('https://')) return path;
    final cleanPath = path.startsWith('/') ? path : '/$path';
    return '$baseUrl$cleanPath';
  }

  static Future<String?> getToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString('auth_token');
    } catch (e) {
      debugPrint('Error getting auth token: $e');
      return null;
    }
  }

  static Future<void> setToken(String token) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_token', token);
    } catch (e) {
      debugPrint('Error saving auth token: $e');
    }
  }

  static Future<void> clearToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('auth_token');
    } catch (e) {
      debugPrint('Error clearing auth token: $e');
    }
  }

  static Future<Map<String, String>> _getHeaders() async {
    final token = await getToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  static Future<http.Response> get(String endpoint) async {
    final headers = await _getHeaders();
    return await http
        .get(Uri.parse('$baseUrl$endpoint'), headers: headers)
        .timeout(const Duration(seconds: 10));
  }

  static Future<http.Response> post(String endpoint, {dynamic body}) async {
    final headers = await _getHeaders();
    return await http
        .post(
          Uri.parse('$baseUrl$endpoint'),
          headers: headers,
          body: body != null ? jsonEncode(body) : null,
        )
        .timeout(const Duration(seconds: 15));
  }

  static Future<http.Response> patch(String endpoint, {dynamic body}) async {
    final headers = await _getHeaders();
    return await http
        .patch(
          Uri.parse('$baseUrl$endpoint'),
          headers: headers,
          body: body != null ? jsonEncode(body) : null,
        )
        .timeout(const Duration(seconds: 15));
  }

  static Future<http.Response> delete(String endpoint) async {
    final headers = await _getHeaders();
    return await http
        .delete(Uri.parse('$baseUrl$endpoint'), headers: headers)
        .timeout(const Duration(seconds: 10));
  }

  static Future<String?> uploadPhoto(String filePath) async {
    try {
      final file = File(filePath);
      if (!file.existsSync()) {
        debugPrint('Upload error: File does not exist at $filePath');
        return null;
      }

      final token = await getToken();
      final uri = Uri.parse('$baseUrl/upload/photo');
      final request = http.MultipartRequest('POST', uri);
      if (token != null) request.headers['Authorization'] = 'Bearer $token';
      request.files.add(await http.MultipartFile.fromPath('file', filePath));

      final streamedResponse = await request.send().timeout(const Duration(seconds: 20));
      final response = await http.Response.fromStream(streamedResponse);
      if (response.statusCode == 200 || response.statusCode == 201) {
        final body = jsonDecode(response.body);
        return body['url']?.toString();
      }
      debugPrint('Upload failed with status ${response.statusCode}: ${response.body}');
      return null;
    } catch (e) {
      debugPrint('UploadPhoto network error: $e');
      return null;
    }
  }
}
