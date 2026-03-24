class Player {
  final String id; // GUID string
  final String firstName;
  final String lastName;
  final DateTime? dateOfBirth;
  final String gender;
  final String? nationality;
  final String email;
  final String? phoneNumber;
  final String? profileImageUrl;
  final String rankingStatus;
  final int wins;
  final int losses;
  final DateTime createdAt;
  final DateTime? updatedAt;

  Player({
    required this.id,
    required this.firstName,
    required this.lastName,
    this.dateOfBirth,
    required this.gender,
    this.nationality,
    required this.email,
    this.phoneNumber,
    this.profileImageUrl,
    this.rankingStatus = 'Unranked',
    this.wins = 0,
    this.losses = 0,
    required this.createdAt,
    this.updatedAt,
  });

  String get fullName => '$firstName $lastName';
  int get age => dateOfBirth != null ? DateTime.now().year - dateOfBirth!.year : 0;

  // Create from JSON response (from API)
  factory Player.fromJson(Map<String, dynamic> json) {
    return Player(
      id: json['playerId'] ?? '',
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      dateOfBirth: json['dateOfBirth'] != null 
          ? DateTime.parse(json['dateOfBirth'] as String)
          : null,
      gender: json['gender'] ?? 'Male',
      nationality: json['nationality'],
      email: json['email'] ?? '',
      phoneNumber: json['phoneNumber'],
      profileImageUrl: json['profileImageUrl'],
      rankingStatus: json['rankingStatus'] ?? 'Unranked',
      wins: json['wins'] ?? 0,
      losses: json['losses'] ?? 0,
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      updatedAt: json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : null,
    );
  }

  // Convert to JSON for POST/PUT requests
  Map<String, dynamic> toJson() {
    return {
      'firstName': firstName,
      'lastName': lastName,
      'dateOfBirth': dateOfBirth?.toIso8601String(),
      'gender': gender,
      'nationality': nationality,
      'email': email,
      'phoneNumber': phoneNumber,
      'profileImageUrl': profileImageUrl,
      'rankingStatus': rankingStatus,
    };
  }
}

// Extension for copyWith
extension PlayerCopyWith on Player {
  Player copyWith({
    String? id,
    String? firstName,
    String? lastName,
    DateTime? dateOfBirth,
    String? gender,
    String? nationality,
    String? email,
    String? phoneNumber,
    String? profileImageUrl,
    String? rankingStatus,
    int? wins,
    int? losses,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Player(
      id: id ?? this.id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      gender: gender ?? this.gender,
      nationality: nationality ?? this.nationality,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      rankingStatus: rankingStatus ?? this.rankingStatus,
      wins: wins ?? this.wins,
      losses: losses ?? this.losses,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
