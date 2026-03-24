class Tournament {
  final String id; // Changed from int to String (GUID)
  final String tournamentName;
  final String venueId;
  final DateTime startDate;
  final DateTime endDate;
  final String? category;
  final String? ageGroup;
  final String? tournamentType;
  final int drawSize;
  final String status;
  final String? description;
  final DateTime createdAt;
  final DateTime? updatedAt;

  Tournament({
    required this.id,
    required this.tournamentName,
    required this.venueId,
    required this.startDate,
    required this.endDate,
    this.category,
    this.ageGroup,
    this.tournamentType,
    this.drawSize = 32,
    this.status = 'Upcoming',
    this.description,
    required this.createdAt,
    this.updatedAt,
  });

  // Create from JSON response
  factory Tournament.fromJson(Map<String, dynamic> json) {
    return Tournament(
      id: json['tournamentId'] ?? '',
      tournamentName: json['tournamentName'] ?? '',
      venueId: json['venueId'] ?? '',
      startDate: DateTime.parse(json['startDate'] ?? DateTime.now().toIso8601String()),
      endDate: DateTime.parse(json['endDate'] ?? DateTime.now().toIso8601String()),
      category: json['category'],
      ageGroup: json['ageGroup'],
      tournamentType: json['tournamentType'],
      drawSize: json['drawSize'] ?? 32,
      status: json['tournamentStatus'] ?? 'Upcoming',
      description: json['description'],
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      updatedAt: json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : null,
    );
  }

  // Convert to JSON for POST/PUT requests
  Map<String, dynamic> toJson() {
    return {
      'tournamentName': tournamentName,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      'venueId': venueId,
      'category': category,
      'ageGroup': ageGroup,
      'tournamentType': tournamentType,
      'drawSize': drawSize,
      'description': description,
    };
  }
}
