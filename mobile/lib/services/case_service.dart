import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/app_models.dart';
import 'api_client.dart';

class CaseService {
  CaseService._internal() {
    _init();
  }

  static final CaseService instance = CaseService._internal();
  factory CaseService() => instance;

  static const String _storageKey = 'kumbh_cases_data_v1';

  final ValueNotifier<List<CaseRecord>> casesNotifier =
      ValueNotifier<List<CaseRecord>>([]);

  List<CaseRecord> get allCases => List.unmodifiable(casesNotifier.value);

  List<CaseRecord> get myReports => List.unmodifiable(
        casesNotifier.value.where((c) => c.isMyReport).toList(),
      );

  Future<void> _init() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final data = prefs.getString(_storageKey);
      if (data != null && data.isNotEmpty) {
        final List<dynamic> decoded = jsonDecode(data) as List<dynamic>;
        final loaded = decoded
            .map((item) => CaseRecord.fromJson(item as Map<String, dynamic>))
            .toList();
        casesNotifier.value = loaded;
      }
    } catch (e) {
      debugPrint('Error loading saved cases: $e');
    }
    syncFromBackend();
  }

  Future<void> syncFromBackend() async {
    try {
      final response = await ApiClient.get('/missing-reports');
      if (response.statusCode == 200) {
        final list = jsonDecode(response.body) as List<dynamic>;
        final current = List<CaseRecord>.from(casesNotifier.value);
        for (final item in list) {
          final caseCode = item['case_code']?.toString() ?? item['id']?.toString() ?? '';
          final exists = current.any((c) => c.id == caseCode || c.id == item['id']);
          if (!exists) {
            current.add(CaseRecord(
              id: caseCode,
              name: item['person_name']?.toString() ?? 'Unknown',
              status: item['status']?.toString() ?? 'missing',
              detail: '${item['last_seen_location_name'] ?? ''} • ${item['description'] ?? ''}',
              age: item['age']?.toString(),
              gender: item['gender']?.toString(),
              location: item['last_seen_location_name']?.toString(),
              latitude: (item['last_seen_latitude'] as num?)?.toDouble(),
              longitude: (item['last_seen_longitude'] as num?)?.toDouble(),
              lastSeenTime: item['last_seen_time']?.toString(),
              description: item['description']?.toString(),
              emergencyContact: item['reporter_contact']?.toString(),
              photoUrl: item['photo_url']?.toString(),
              isMyReport: false,
              createdAt: item['created_at'] != null ? DateTime.tryParse(item['created_at']) : null,
            ));
          }
        }
        casesNotifier.value = current;
        await _saveToStorage();
      }
    } catch (e) {
      debugPrint('Sync cases error: $e');
    }
  }

  Future<void> addCase(CaseRecord record) async {
    final current = List<CaseRecord>.from(casesNotifier.value);
    // Remove if already exists with same ID, then insert at top
    current.removeWhere((c) => c.id == record.id);
    current.insert(0, record);
    casesNotifier.value = current;
    await _saveToStorage();
  }

  Future<void> updateCaseStatus(String caseId, String newStatus) async {
    final current = List<CaseRecord>.from(casesNotifier.value);
    final index = current.indexWhere((c) => c.id == caseId);
    if (index != -1) {
      current[index] = current[index].copyWith(status: newStatus);
      casesNotifier.value = current;
      await _saveToStorage();
    }
  }

  CaseRecord? getCaseById(String id) {
    try {
      return casesNotifier.value.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<void> _saveToStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = jsonEncode(
        casesNotifier.value.map((c) => c.toJson()).toList(),
      );
      await prefs.setString(_storageKey, encoded);
    } catch (e) {
      debugPrint('Error saving cases: $e');
    }
  }
}
