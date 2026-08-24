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
    this.age,
    this.gender,
    this.relationship,
    this.location,
    this.latitude,
    this.longitude,
    this.lastSeenTime,
    this.emergencyContact,
    this.description,
    this.reporterName,
    this.photoUrl,
    this.isMyReport = false,
    this.createdAt,
  });

  final String id;
  final String name;
  final String status; // 'missing', 'found', 'reunited', 'under_review'
  final String detail;
  final String? memberId;
  final String? age;
  final String? gender;
  final String? relationship;
  final String? location;
  final double? latitude;
  final double? longitude;
  final String? lastSeenTime;
  final String? emergencyContact;
  final String? description;
  final String? reporterName;
  final String? photoUrl;
  final bool isMyReport;
  final DateTime? createdAt;

  CaseRecord copyWith({
    String? id,
    String? name,
    String? status,
    String? detail,
    String? memberId,
    String? age,
    String? gender,
    String? relationship,
    String? location,
    double? latitude,
    double? longitude,
    String? lastSeenTime,
    String? emergencyContact,
    String? description,
    String? reporterName,
    String? photoUrl,
    bool? isMyReport,
    DateTime? createdAt,
  }) {
    return CaseRecord(
      id: id ?? this.id,
      name: name ?? this.name,
      status: status ?? this.status,
      detail: detail ?? this.detail,
      memberId: memberId ?? this.memberId,
      age: age ?? this.age,
      gender: gender ?? this.gender,
      relationship: relationship ?? this.relationship,
      location: location ?? this.location,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      lastSeenTime: lastSeenTime ?? this.lastSeenTime,
      emergencyContact: emergencyContact ?? this.emergencyContact,
      description: description ?? this.description,
      reporterName: reporterName ?? this.reporterName,
      photoUrl: photoUrl ?? this.photoUrl,
      isMyReport: isMyReport ?? this.isMyReport,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'status': status,
    'detail': detail,
    'memberId': memberId,
    'age': age,
    'gender': gender,
    'relationship': relationship,
    'location': location,
    'latitude': latitude,
    'longitude': longitude,
    'lastSeenTime': lastSeenTime,
    'emergencyContact': emergencyContact,
    'description': description,
    'reporterName': reporterName,
    'photoUrl': photoUrl,
    'isMyReport': isMyReport,
    'createdAt': createdAt?.toIso8601String(),
  };

  factory CaseRecord.fromJson(Map<String, dynamic> json) => CaseRecord(
    id: json['id'] as String? ?? '',
    name: json['name'] as String? ?? '',
    status: json['status'] as String? ?? 'missing',
    detail: json['detail'] as String? ?? '',
    memberId: json['memberId'] as String?,
    age: json['age'] as String?,
    gender: json['gender'] as String?,
    relationship: json['relationship'] as String?,
    location: json['location'] as String?,
    latitude: (json['latitude'] as num?)?.toDouble(),
    longitude: (json['longitude'] as num?)?.toDouble(),
    lastSeenTime: json['lastSeenTime'] as String?,
    emergencyContact: json['emergencyContact'] as String?,
    description: json['description'] as String?,
    reporterName: json['reporterName'] as String?,
    photoUrl: json['photoUrl'] as String?,
    isMyReport: json['isMyReport'] as bool? ?? false,
    createdAt: json['createdAt'] != null
        ? DateTime.tryParse(json['createdAt'] as String)
        : null,
  );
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


