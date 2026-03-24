import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/venue.dart';

class VenueProvider extends ChangeNotifier {
  static const String baseUrl = 'http://localhost:5000/api/venue'; // Update with your API URL

  List<Venue> _venues = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Venue> get venues => _venues;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Get all venues
  Future<String?> loadVenues() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await http.get(Uri.parse(baseUrl));

      if (response.statusCode == 200) {
        final List<dynamic> jsonData = jsonDecode(response.body);
        _venues = jsonData.map((item) => Venue.fromJson(item)).toList();
        _errorMessage = null;
      } else {
        _errorMessage = 'Failed to load venues: ${response.statusCode}';
      }
    } catch (e) {
      _errorMessage = 'Error loading venues: $e';
    }

    _isLoading = false;
    notifyListeners();
    return _errorMessage;
  }

  // Get single venue by ID
  Future<Venue?> getVenue(String id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await http.get(Uri.parse('$baseUrl/$id'));

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        _errorMessage = null;
        _isLoading = false;
        notifyListeners();
        return Venue.fromJson(jsonData);
      } else {
        _errorMessage = 'Failed to load venue: ${response.statusCode}';
      }
    } catch (e) {
      _errorMessage = 'Error loading venue: $e';
    }

    _isLoading = false;
    notifyListeners();
    return null;
  }

  // Add new venue
  Future<String?> addVenue(Venue venue) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await http.post(
        Uri.parse(baseUrl),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(venue.toJson()),
      );

      if (response.statusCode == 201) {
        final jsonData = jsonDecode(response.body);
        final newVenue = Venue.fromJson(jsonData);
        _venues.add(newVenue);
        _errorMessage = null;
      } else {
        // Try to parse error message from response
        try {
          final errorData = jsonDecode(response.body);
          if (errorData.containsKey('message')) {
            _errorMessage = errorData['message'];
          } else if (errorData.containsKey('errors')) {
            _errorMessage = 'Validation errors: ${errorData['errors'].toString()}';
          } else {
            _errorMessage = 'Failed to create venue: ${response.statusCode}';
          }
        } catch (e) {
          _errorMessage = 'Failed to create venue: ${response.statusCode}';
        }
      }
    } catch (e) {
      _errorMessage = 'Error creating venue: $e';
    }

    _isLoading = false;
    notifyListeners();
    return _errorMessage;
  }

  // Update venue
  Future<String?> updateVenue(String id, Venue venue) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await http.put(
        Uri.parse('$baseUrl/$id'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(venue.toJson()),
      );

      if (response.statusCode == 204 || response.statusCode == 200) {
        final index = _venues.indexWhere((v) => v.id == id);
        if (index != -1) {
          _venues[index] = venue.copyWith(id: id);
        }
        _errorMessage = null;
      } else {
        try {
          final errorData = jsonDecode(response.body);
          if (errorData.containsKey('message')) {
            _errorMessage = errorData['message'];
          } else {
            _errorMessage = 'Failed to update venue: ${response.statusCode}';
          }
        } catch (e) {
          _errorMessage = 'Failed to update venue: ${response.statusCode}';
        }
      }
    } catch (e) {
      _errorMessage = 'Error updating venue: $e';
    }

    _isLoading = false;
    notifyListeners();
    return _errorMessage;
  }

  // Get venue by ID (from local list)
  Venue? getVenueById(String id) {
    try {
      return _venues.firstWhere((v) => v.id == id);
    } catch (e) {
      return null;
    }
  }

  // Delete venue
  Future<String?> deleteVenue(String id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await http.delete(Uri.parse('$baseUrl/$id'));

      if (response.statusCode == 204 || response.statusCode == 200) {
        _venues.removeWhere((v) => v.id == id);
        _errorMessage = null;
      } else {
        _errorMessage = 'Failed to delete venue: ${response.statusCode}';
      }
    } catch (e) {
      _errorMessage = 'Error deleting venue: $e';
    }

    _isLoading = false;
    notifyListeners();
    return _errorMessage;
  }
}

// Extension for copyWith
extension VenueCopyWith on Venue {
  Venue copyWith({
    String? id,
    String? name,
    String? address,
    String? city,
    String? country,
    int? numberOfCourts,
    String? courtSurface,
    bool? isIndoor,
    bool? hasLockerRooms,
    bool? hasParking,
    String? description,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Venue(
      id: id ?? this.id,
      name: name ?? this.name,
      address: address ?? this.address,
      city: city ?? this.city,
      country: country ?? this.country,
      numberOfCourts: numberOfCourts ?? this.numberOfCourts,
      courtSurface: courtSurface ?? this.courtSurface,
      isIndoor: isIndoor ?? this.isIndoor,
      hasLockerRooms: hasLockerRooms ?? this.hasLockerRooms,
      hasParking: hasParking ?? this.hasParking,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
