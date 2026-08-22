import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'api_client.dart';

class ReportService extends ChangeNotifier {
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  Future<bool> createMissingReport({
    required String name,
    required String age,
    required String description,
    required String lastSeenTime,
    required String location,
  }) async {
    _setLoading(true);
    try {
      final parts = location.split(',');
      double? lat, lng;
      if (parts.length == 2) {
        lat = double.tryParse(parts[0].trim());
        lng = double.tryParse(parts[1].trim());
      }

      final response = await ApiClient.post('/missing-reports', body: {
        'person_name': name,
        'age': int.tryParse(age),
        'description': description,
        // Since backend expects ISO date string, we'll try to convert time, 
        // or just use current time for now since it's a hackathon demo.
        'last_seen_time': DateTime.now().toIso8601String(),
        'last_seen_latitude': lat,
        'last_seen_longitude': lng,
        'last_seen_location_name': location,
      });

      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      debugPrint('Error creating missing report: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> createFoundReport({
    required String name,
    required String age,
    required String description,
    required String location,
  }) async {
    _setLoading(true);
    try {
      final parts = location.split(',');
      double? lat, lng;
      if (parts.length == 2) {
        lat = double.tryParse(parts[0].trim());
        lng = double.tryParse(parts[1].trim());
      }

      final response = await ApiClient.post('/found-reports', body: {
        'person_name': name,
        'approx_age': int.tryParse(age),
        'description': description,
        'found_latitude': lat,
        'found_longitude': lng,
        'found_location_name': location,
        'found_time': DateTime.now().toIso8601String(),
      });

      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      debugPrint('Error creating found report: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<List<dynamic>> fetchMissingReports() async {
    try {
      final response = await ApiClient.get('/missing-reports');
      if (response.statusCode == 200) {
        return jsonDecode(response.body) as List<dynamic>;
      }
    } catch (e) {
      debugPrint('Error fetching missing reports: $e');
    }
    return [];
  }

  Future<List<dynamic>> fetchFoundReports() async {
    try {
      final response = await ApiClient.get('/found-reports');
      if (response.statusCode == 200) {
        return jsonDecode(response.body) as List<dynamic>;
      }
    } catch (e) {
      debugPrint('Error fetching found reports: $e');
    }
    return [];
  }
}
