class Match {
  final String id; // GUID string
  final String tournamentId;
  final String? venueId;
  final int? categoryId;
  final String round;
  final String player1Id;
  final String? player2Id;
  final String? player1PartnerId;
  final String? player2PartnerId;
  final DateTime scheduledDate;
  final String? courtNumber;
  String status; // Can be "Scheduled", "Live", "Completed"
  final String? winnerId;
  final String? notes;
  final DateTime createdAt;
  final DateTime? updatedAt;

  Match({
    required this.id,
    required this.tournamentId,
    this.venueId,
    this.categoryId,
    required this.round,
    required this.player1Id,
    this.player2Id,
    this.player1PartnerId,
    this.player2PartnerId,
    required this.scheduledDate,
    this.courtNumber,
    this.status = 'Scheduled',
    this.winnerId,
    this.notes,
    required this.createdAt,
    this.updatedAt,
  });

  bool get isLive => status == 'Live';
  bool get isCompleted => status == 'Completed';

  // Create from JSON response (from API)
  factory Match.fromJson(Map<String, dynamic> json) {
    return Match(
      id: json['matchId'] ?? '',
      tournamentId: json['tournamentId'] ?? '',
      venueId: json['venueId'],
      categoryId: json['categoryId'],
      round: json['round'] ?? '',
      player1Id: json['player1Id'] ?? '',
      player2Id: json['player2Id'],
      player1PartnerId: json['player1PartnerId'],
      player2PartnerId: json['player2PartnerId'],
      scheduledDate: DateTime.parse(
        json['scheduledDate'] ?? DateTime.now().toIso8601String(),
      ),
      courtNumber: json['courtNumber'],
      status: json['status'] ?? 'Scheduled',
      winnerId: json['winnerId'],
      notes: json['notes'],
      createdAt: DateTime.parse(
        json['createdAt'] ?? DateTime.now().toIso8601String(),
      ),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'])
          : null,
    );
  }

  // Convert to JSON for requests
  Map<String, dynamic> toJson() {
    return {
      'tournamentId': tournamentId,
      'venueId': venueId,
      'categoryId': categoryId,
      'round': round,
      'player1Id': player1Id,
      'player2Id': player2Id,
      'player1PartnerId': player1PartnerId,
      'player2PartnerId': player2PartnerId,
      'scheduledDate': scheduledDate.toIso8601String(),
      'courtNumber': courtNumber,
      'status': status,
      'winnerId': winnerId,
      'notes': notes,
    };
  }
}
