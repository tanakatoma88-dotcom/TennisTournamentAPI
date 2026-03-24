import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/match.dart';

class MatchProvider extends ChangeNotifier {
  static const String baseUrl = 'http://localhost:5000/api/match'; // Update with your API URL

  List<Match> _matches = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Match> get matches => _matches;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Load all matches
  Future<String?> loadMatches() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await http.get(Uri.parse(baseUrl));

      if (response.statusCode == 200) {
        final List<dynamic> jsonData = jsonDecode(response.body);
        _matches = jsonData.map((item) => Match.fromJson(item)).toList();
        _errorMessage = null;
      } else {
        _errorMessage = 'Failed to load matches: ${response.statusCode}';
      }
    } catch (e) {
      _errorMessage = 'Error loading matches: $e';
    }

    _isLoading = false;
    notifyListeners();
    return _errorMessage;
  }

  // Get single match by ID
  Future<Match?> getMatch(String id) async {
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
        return Match.fromJson(jsonData);
      } else {
        _errorMessage = 'Failed to load match: ${response.statusCode}';
      }
    } catch (e) {
      _errorMessage = 'Error loading match: $e';
    }

    _isLoading = false;
    notifyListeners();
    return null;
  }

  // Find match in local list
  Match? getMatchById(String id) {
    try {
      return _matches.firstWhere((m) => m.id == id);
    } catch (e) {
      return null;
    }
  }

  // Generate draw for a tournament
  Future<String?> generateDraw({
    required String tournamentId,
    required List<String> playerIds,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final payload = {
        'tournamentId': tournamentId,
        'playerIds': playerIds,
      };

      final response = await http.post(
        Uri.parse('$baseUrl/generate-draw'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(payload),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        _errorMessage = null;
        // Reload matches after generating draw
        await loadMatches();
      } else {
        try {
          final errorData = jsonDecode(response.body);
          if (errorData.containsKey('message')) {
            _errorMessage = errorData['message'];
          } else {
            _errorMessage = 'Failed to generate draw: ${response.statusCode}';
          }
        } catch (e) {
          _errorMessage = 'Failed to generate draw: ${response.statusCode}';
        }
      }
    } catch (e) {
      _errorMessage = 'Error generating draw: $e';
    }

    _isLoading = false;
    notifyListeners();
    return _errorMessage;
  }

  // Start a match
  Future<String?> startMatch(String matchId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await http.put(
        Uri.parse('$baseUrl/$matchId/start'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 204 || response.statusCode == 200) {
        // Update local match status
        final match = getMatchById(matchId);
        if (match != null) {
          match.status = 'Live';
        }
        _errorMessage = null;
        notifyListeners();
      } else {
        _errorMessage = 'Failed to start match: ${response.statusCode}';
      }
    } catch (e) {
      _errorMessage = 'Error starting match: $e';
    }

    _isLoading = false;
    notifyListeners();
    return _errorMessage;
  }

  // Set match winner
  Future<String?> setMatchWinner(String matchId, String winnerId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await http.put(
        Uri.parse('$baseUrl/$matchId/winner/$winnerId'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 204 || response.statusCode == 200) {
        // Update local match
        final match = getMatchById(matchId);
        if (match != null) {
          match.status = 'Completed';
        }
        _errorMessage = null;
        notifyListeners();
      } else {
        try {
          final errorData = jsonDecode(response.body);
          if (errorData.containsKey('message')) {
            _errorMessage = errorData['message'];
          } else {
            _errorMessage = 'Failed to set winner: ${response.statusCode}';
          }
        } catch (e) {
          _errorMessage = 'Failed to set winner: ${response.statusCode}';
        }
      }
    } catch (e) {
      _errorMessage = 'Error setting winner: $e';
    }

    _isLoading = false;
    notifyListeners();
    return _errorMessage;
  }

  // Update match sets
  Future<String?> updateMatchSets(
    String matchId,
    List<Map<String, dynamic>> sets,
  ) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await http.put(
        Uri.parse('$baseUrl/$matchId/sets'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(sets),
      );

      if (response.statusCode == 204 || response.statusCode == 200) {
        _errorMessage = null;
      } else {
        _errorMessage = 'Failed to update match sets: ${response.statusCode}';
      }
    } catch (e) {
      _errorMessage = 'Error updating match sets: $e';
    }

    _isLoading = false;
    notifyListeners();
    return _errorMessage;
  }
}
