enum UserRole { individual, family, staff }

class CaseRecord {
  const CaseRecord({
    required this.id,
    required this.name,
    required this.status,
    required this.detail,
  });

  final String id;
  final String name;
  final String status;
  final String detail;
}
