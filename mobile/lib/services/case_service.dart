import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/app_models.dart';

class CaseService {
  CaseService._internal() {
    _init();
  }

  static final CaseService instance = CaseService._internal();
  factory CaseService() => instance;

  static const String _storageKey = 'kumbh_cases_data_v1';

  final ValueNotifier<List<CaseRecord>> casesNotifier =
      ValueNotifier<List<CaseRecord>>(_seedCases);

  List<CaseRecord> get allCases => List.unmodifiable(casesNotifier.value);

  List<CaseRecord> get myReports => List.unmodifiable(
        casesNotifier.value.where((c) => c.isMyReport).toList(),
      );

  static final List<CaseRecord> _seedCases = [
    CaseRecord(
      id: 'MISS-1042',
      name: 'Rohan Verma',
      status: 'missing',
      age: '8',
      gender: 'Male',
      relationship: 'Son',
      lastSeenTime: '08:30 AM Today',
      location: '30.2664, 78.0435',
      latitude: 30.2664,
      longitude: 78.0435,
      description: 'Wearing yellow t-shirt and blue jeans, carrying small red water bottle.',
      emergencyContact: '+91 98765 43210',
      reporterName: 'Sunita Verma',
      isMyReport: true,
      createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      detail: 'Mothrowala Road, Kedarpur • 08:30 AM • Wearing yellow t-shirt',
    ),
    CaseRecord(
      id: 'FND-2091',
      name: 'Shanti Devi',
      status: 'found',
      age: '68',
      gender: 'Female',
      lastSeenTime: '09:15 AM Today',
      location: '30.2678, 78.0420',
      latitude: 30.2678,
      longitude: 78.0420,
      description: 'Wearing green traditional saree, speaks Hindi, currently safe at Help Desk #1.',
      emergencyContact: '+91 135 2533105',
      reporterName: 'Doon Centre Volunteer',
      isMyReport: false,
      createdAt: DateTime.now().subtract(const Duration(hours: 1)),
      detail: 'Near Doon University Gate 1 • 09:15 AM • Safe at Help Desk',
    ),
    CaseRecord(
      id: 'MISS-3088',
      name: 'Vikram Joshi',
      status: 'reunited',
      age: '12',
      gender: 'Male',
      relationship: 'Brother',
      lastSeenTime: 'Yesterday 04:00 PM',
      location: '30.2650, 78.0440',
      latitude: 30.2650,
      longitude: 78.0440,
      description: 'Reunited successfully with family at Lost & Found Help Centre.',
      emergencyContact: '+91 94120 12345',
      reporterName: 'Akshit Joshi',
      isMyReport: true,
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
      detail: 'Reunited at Lost & Found Centre • Case Resolved',
    ),
  ];

  Future<void> _init() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final data = prefs.getString(_storageKey);
      if (data != null && data.isNotEmpty) {
        final List<dynamic> decoded = jsonDecode(data) as List<dynamic>;
        final loaded = decoded
            .map((item) => CaseRecord.fromJson(item as Map<String, dynamic>))
            .toList();
        if (loaded.isNotEmpty) {
          casesNotifier.value = loaded;
        }
      }
    } catch (e) {
      debugPrint('Error loading saved cases: $e');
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
