class Venue {
  final String id; // GUID string
  final String name;
  final String address;
  final String city;
  final String country;
  final int numberOfCourts;
  final String courtSurface;
  final bool isIndoor;
  final bool hasLockerRooms;
  final bool hasParking;
  final String? description;
  final DateTime createdAt;
  final DateTime? updatedAt;

  Venue({
    required this.id,
    required this.name,
    required this.address,
    required this.city,
    required this.country,
    required this.numberOfCourts,
    required this.courtSurface,
    required this.isIndoor,
    required this.hasLockerRooms,
    required this.hasParking,
    this.description,
    required this.createdAt,
    this.updatedAt,
  });

  // Create from JSON response (from API)
  factory Venue.fromJson(Map<String, dynamic> json) {
    return Venue(
      id: json['venueId'] ?? '',
      name: json['venueName'] ?? '',
      address: json['location'] ?? '',
      city: json['city'] ?? '',
      country: json['country'] ?? '',
      numberOfCourts: json['courtCount'] ?? 1,
      courtSurface: json['surfaceType'] ?? 'Hard',
      isIndoor: json['isIndoor'] ?? false,
      hasLockerRooms: json['hasLockerRooms'] ?? false,
      hasParking: json['hasParking'] ?? false,
      description: json['description'],
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      updatedAt: json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : null,
    );
  }

  // Convert to JSON for POST/PUT requests (matches CreateVenueDto)
  Map<String, dynamic> toJson() {
    return {
      'venueName': name,
      'location': address,
      'city': city,
      'country': country,
      'courtCount': numberOfCourts,
      'surfaceType': courtSurface,
      'isIndoor': isIndoor,
      'hasLockerRooms': hasLockerRooms,
      'hasParking': hasParking,
      'description': description,
    };
  }
}
