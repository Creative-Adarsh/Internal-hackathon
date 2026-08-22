enum UserRole { individual, family, staff }

extension UserRoleCopy on UserRole {
  String get title => switch (this) {
        UserRole.individual => 'Individual',
        UserRole.family => 'Family / Group',
        UserRole.staff => 'Lost & Found Department',
      };

  String get shortTitle => switch (this) {
        UserRole.individual => 'Individual',
        UserRole.family => 'Family',
        UserRole.staff => 'Department',
      };

  String get subtitle => switch (this) {
        UserRole.individual => 'Report or track a missing person',
        UserRole.family => 'Manage family members and report quickly',
        UserRole.staff => 'Authorized staff access',
      };
}

class CaseRecord {
  const CaseRecord({required this.id, required this.name, required this.status, required this.detail});

  final String id;
  final String name;
  final String status;
  final String detail;
}
