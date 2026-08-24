import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'api_client.dart';

class AuthService extends ChangeNotifier {
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _currentUserRole;
  String? get currentUserRole => _currentUserRole;

  String? _currentUserUniqueCode;
  String? get currentUserUniqueCode => _currentUserUniqueCode;

  String? _currentUserEmail;
  String? get currentUserEmail => _currentUserEmail;

  String? _currentUserPhone;
  String? get currentUserPhone => _currentUserPhone;

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  Future<bool> checkAuthStatus() async {
    final token = await ApiClient.getToken();
    if (token == null) return false;
    
    try {
      final response = await ApiClient.get('/auth/me');
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        _currentUserRole = data['role'];
        _currentUserUniqueCode = data['unique_code'];
        _currentUserEmail = data['email'];
        _currentUserPhone = data['phone'];
        notifyListeners();
        return true;
      } else {
        await logout();
        return false;
      }
    } catch (e) {
      debugPrint('Check auth error: $e');
      return false;
    }
  }

  Future<String> login(String email, String password) async {
    _setLoading(true);
    try {
      final response = await ApiClient.post('/auth/login', body: {
        'email': email,
        'password': password,
      });

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        if (data['requires_verification'] == true) {
          return 'verify';
        }
        await ApiClient.setToken(data['access_token']);
        _currentUserRole = data['user']['role'];
        _currentUserUniqueCode = data['user']['unique_code'];
        _currentUserEmail = data['user']['email'];
        _currentUserPhone = data['user']['phone'];
        notifyListeners();
        return 'success';
      } else {
        final body = jsonDecode(response.body);
        return body['message']?.toString() ?? 'error';
      }
    } catch (e) {
      debugPrint('Login error: $e');
      return e.toString();
    } finally {
      _setLoading(false);
    }
  }

  Future<String> register({
    required String fullName,
    required String email,
    required String phone,
    required String password,
    required String role,
  }) async {
    _setLoading(true);
    try {
      final response = await ApiClient.post('/auth/register', body: {
        'full_name': fullName,
        'email': email,
        'phone': phone,
        'password': password,
        'role': role,
      });

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        if (data['requires_verification'] == true) {
          return 'verify';
        }
        await ApiClient.setToken(data['access_token']);
        _currentUserRole = data['user']['role'];
        _currentUserUniqueCode = data['user']['unique_code'];
        _currentUserEmail = data['user']['email'];
        _currentUserPhone = data['user']['phone'];
        notifyListeners();
        return 'success';
      } else {
        final body = jsonDecode(response.body);
        return body['message'] is List 
            ? (body['message'] as List).first.toString() 
            : (body['message']?.toString() ?? 'error');
      }
    } catch (e) {
      debugPrint('Register error: $e');
      return e.toString();
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> verifyOtp(String email, String code) async {
    _setLoading(true);
    try {
      final response = await ApiClient.post('/auth/verify-otp', body: {
        'email': email,
        'code': code,
      });

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        await ApiClient.setToken(data['access_token']);
        _currentUserRole = data['user']['role'];
        _currentUserUniqueCode = data['user']['unique_code'];
        _currentUserEmail = data['user']['email'];
        _currentUserPhone = data['user']['phone'];
        notifyListeners();
        return true;
      } else {
        return false;
      }
    } catch (e) {
      debugPrint('Verify error: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> requestOtp(String email) async {
    _setLoading(true);
    try {
      final response = await ApiClient.post('/auth/request-otp', body: {
        'email': email,
      });
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      debugPrint('Request OTP error: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> verifyOtpOnly(String email, String code) async {
    _setLoading(true);
    try {
      final response = await ApiClient.post('/auth/verify-otp', body: {
        'email': email,
        'code': code,
        'verify_only': true,
      });
      
      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        return data['verified'] == true;
      }
      return false;
    } catch (e) {
      debugPrint('Verify OTP Only error: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> logout() async {
    await ApiClient.clearToken();
    _currentUserRole = null;
    _currentUserUniqueCode = null;
    _currentUserEmail = null;
    _currentUserPhone = null;
    notifyListeners();
  }
}
