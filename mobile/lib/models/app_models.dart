enum UserRole { individual, family, staff }

class FamilyMember {
  const FamilyMember({
    required this.name,
    this.id,
    this.age,
    this.gender,
    this.relationship,
    this.phone,
    this.detail,
    this.photoUrl,
    this.isMissing = false,
  });

  final String? id;
  final String name;
  final int? age;
  final String? gender;
  final String? relationship;
  final String? phone;
  final String? detail;
  final String? photoUrl;
  final bool isMissing;

  FamilyMember copyWith({
    String? id,
    String? name,
    int? age,
    String? gender,
    String? relationship,
    String? phone,
    String? detail,
    String? photoUrl,
    bool? isMissing,
  }) {
    return FamilyMember(
      id: id ?? this.id,
      name: name ?? this.name,
      age: age ?? this.age,
      gender: gender ?? this.gender,
      relationship: relationship ?? this.relationship,
      phone: phone ?? this.phone,
      detail: detail ?? this.detail,
      photoUrl: photoUrl ?? this.photoUrl,
      isMissing: isMissing ?? this.isMissing,
    );
  }
}

class CaseRecord {
  const CaseRecord({
    required this.id,
    required this.name,
    required this.status,
    required this.detail,
    this.memberId,
  });

  final String id;
  final String name;
  final String status;
  final String detail;
  final String? memberId;
}

class HelpCentre {
  const HelpCentre({
    required this.id,
    required this.name,
    required this.address,
    required this.phone,
    required this.latitude,
    required this.longitude,
  });

  final String id;
  final String name;
  final String address;
  final String phone;
  final double latitude;
  final double longitude;

  static const doonUniversity = HelpCentre(
    id: 'HC-DOON-01',
    name: 'Doon University Lost & Found Centre',
    address: 'Mothrowala Road, Kedarpur, Dehradun, Uttarakhand 248001',
    phone: '+91 135 2533105',
    latitude: 30.2664,
    longitude: 78.0435,
  );

  static const defaultLiveLocation = (
    latitude: 30.2692,
    longitude: 78.0415,
  );
}


