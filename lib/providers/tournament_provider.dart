import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/tournament.dart';
import '../models/match.dart';

class TournamentProvider extends ChangeNotifier {
  static const String baseUrl = 'http://localhost:5000/api/tournament'; // Update with your API URL

  List<Tournament> _tournaments = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Tournament> get tournaments => _tournaments;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Get all tournaments
  Future<String?> loadTournaments({
    String? status,
    DateTime? fromDate,
    DateTime? toDate,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      String url = baseUrl;
      List<String> queryParams = [];

      if (status != null) {
        queryParams.add('status=$status');
      }
      if (fromDate != null) {
        queryParams.add('fromDate=${fromDate.toIso8601String()}');
      }
      if (toDate != null) {
        queryParams.add('toDate=${toDate.toIso8601String()}');
      }

      if (queryParams.isNotEmpty) {
        url += '?${queryParams.join('&')}';
      }

      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final List<dynamic> jsonData = jsonDecode(response.body);
        _tournaments = jsonData.map((item) => Tournament.fromJson(item)).toList();
        _errorMessage = null;
      } else {
        _errorMessage = 'Failed to load tournaments: ${response.statusCode}';
      }
    } catch (e) {
      _errorMessage = 'Error loading tournaments: $e';
    }

    _isLoading = false;
    notifyListeners();
    return _errorMessage;
  }

  // Get single tournament by ID
  Future<Tournament?> getTournament(String id) async {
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
        return Tournament.fromJson(jsonData);
      } else {
        _errorMessage = 'Failed to load tournament: ${response.statusCode}';
      }
    } catch (e) {
      _errorMessage = 'Error loading tournament: $e';
    }

    _isLoading = false;
    notifyListeners();
    return null;
  }

  // Add new tournament
  Future<String?> addTournament(Tournament tournament) async {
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
        body: jsonEncode(tournament.toJson()),
      );

      if (response.statusCode == 201) {
        final jsonData = jsonDecode(response.body);
        final newTournament = Tournament.fromJson(jsonData);
        _tournaments.add(newTournament);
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
            _errorMessage = 'Failed to create tournament: ${response.statusCode}';
          }
        } catch (e) {
          _errorMessage = 'Failed to create tournament: ${response.statusCode}';
        }
      }
    } catch (e) {
      _errorMessage = 'Error creating tournament: $e';
    }

    _isLoading = false;
    notifyListeners();
    return _errorMessage;
  }

  // Update tournament
  Future<String?> updateTournament(String id, Tournament tournament) async {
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
        body: jsonEncode(tournament.toJson()),
      );

      if (response.statusCode == 204 || response.statusCode == 200) {
        final index = _tournaments.indexWhere((t) => t.id == id);
        if (index != -1) {
          _tournaments[index] = tournament.copyWith(id: id);
        }
        _errorMessage = null;
      } else {
        try {
          final errorData = jsonDecode(response.body);
          if (errorData.containsKey('message')) {
            _errorMessage = errorData['message'];
          } else {
            _errorMessage = 'Failed to update tournament: ${response.statusCode}';
          }
        } catch (e) {
          _errorMessage = 'Failed to update tournament: ${response.statusCode}';
        }
      }
    } catch (e) {
      _errorMessage = 'Error updating tournament: $e';
    }

    _isLoading = false;
    notifyListeners();
    return _errorMessage;
  }

  // Delete tournament
  Future<String?> deleteTournament(String id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await http.delete(Uri.parse('$baseUrl/$id'));

      if (response.statusCode == 204 || response.statusCode == 200) {
        _tournaments.removeWhere((t) => t.id == id);
        _errorMessage = null;
      } else {
        _errorMessage = 'Failed to delete tournament: ${response.statusCode}';
      }
    } catch (e) {
      _errorMessage = 'Error deleting tournament: $e';
    }

    _isLoading = false;
    notifyListeners();
    return _errorMessage;
  }

  // Get single tournament by ID (from local list)
  Tournament? getTournamentById(String id) {
    try {
      return _tournaments.firstWhere((t) => t.id == id);
    } catch (e) {
      return null;
    }
  }

  // Get upcoming matches from MatchProvider
  List<Match> getUpcomingMatches(List<Match> allMatches) {
    return allMatches.where((m) => m.status == 'Scheduled').toList();
  }
}

// Extension for copyWith
extension TournamentCopyWith on Tournament {
  Tournament copyWith({
    String? id,
    String? tournamentName,
    String? venueId,
    DateTime? startDate,
    DateTime? endDate,
    String? category,
    String? ageGroup,
    String? tournamentType,
    int? drawSize,
    String? status,
    String? description,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Tournament(
      id: id ?? this.id,
      tournamentName: tournamentName ?? this.tournamentName,
      venueId: venueId ?? this.venueId,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      category: category ?? this.category,
      ageGroup: ageGroup ?? this.ageGroup,
      tournamentType: tournamentType ?? this.tournamentType,
      drawSize: drawSize ?? this.drawSize,
      status: status ?? this.status,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
