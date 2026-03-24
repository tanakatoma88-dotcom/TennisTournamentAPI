import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/player.dart';

class PlayerProvider extends ChangeNotifier {
  static const String baseUrl = 'http://localhost:5000/api/player'; // Update with your API URL

  List<Player> _players = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Player> get players => _players;
  List<Player> get malePlayers => _players.where((p) => p.gender == 'Male').toList();
  List<Player> get femalePlayers => _players.where((p) => p.gender == 'Female').toList();
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Load all players
  Future<String?> loadPlayers() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await http.get(Uri.parse(baseUrl));

      if (response.statusCode == 200) {
        final List<dynamic> jsonData = jsonDecode(response.body);
        _players = jsonData.map((item) => Player.fromJson(item)).toList();
        _errorMessage = null;
      } else {
        _errorMessage = 'Failed to load players: ${response.statusCode}';
      }
    } catch (e) {
      _errorMessage = 'Error loading players: $e';
    }

    _isLoading = false;
    notifyListeners();
    return _errorMessage;
  }

  // Get single player by ID
  Future<Player?> getPlayer(String id) async {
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
        return Player.fromJson(jsonData);
      } else {
        _errorMessage = 'Failed to load player: ${response.statusCode}';
      }
    } catch (e) {
      _errorMessage = 'Error loading player: $e';
    }

    _isLoading = false;
    notifyListeners();
    return null;
  }

  // Search players by name
  List<Player> searchPlayers(String query) {
    if (query.isEmpty) return _players;
    return _players
        .where((p) => p.fullName.toLowerCase().contains(query.toLowerCase()))
        .toList();
  }

  // Add new player
  Future<String?> addPlayer(Player player) async {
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
        body: jsonEncode(player.toJson()),
      );

      if (response.statusCode == 201) {
        final jsonData = jsonDecode(response.body);
        final newPlayer = Player.fromJson(jsonData);
        _players.add(newPlayer);
        _errorMessage = null;
      } else {
        try {
          final errorData = jsonDecode(response.body);
          if (errorData.containsKey('message')) {
            _errorMessage = errorData['message'];
          } else {
            _errorMessage = 'Failed to create player: ${response.statusCode}';
          }
        } catch (e) {
          _errorMessage = 'Failed to create player: ${response.statusCode}';
        }
      }
    } catch (e) {
      _errorMessage = 'Error creating player: $e';
    }

    _isLoading = false;
    notifyListeners();
    return _errorMessage;
  }

  // Update player
  Future<String?> updatePlayer(String id, Player player) async {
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
        body: jsonEncode(player.toJson()),
      );

      if (response.statusCode == 204 || response.statusCode == 200) {
        final index = _players.indexWhere((p) => p.id == id);
        if (index != -1) {
          _players[index] = player.copyWith(id: id);
        }
        _errorMessage = null;
      } else {
        try {
          final errorData = jsonDecode(response.body);
          if (errorData.containsKey('message')) {
            _errorMessage = errorData['message'];
          } else {
            _errorMessage = 'Failed to update player: ${response.statusCode}';
          }
        } catch (e) {
          _errorMessage = 'Failed to update player: ${response.statusCode}';
        }
      }
    } catch (e) {
      _errorMessage = 'Error updating player: $e';
    }

    _isLoading = false;
    notifyListeners();
    return _errorMessage;
  }

  // Delete player
  Future<String?> deletePlayer(String id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await http.delete(Uri.parse('$baseUrl/$id'));

      if (response.statusCode == 204 || response.statusCode == 200) {
        _players.removeWhere((p) => p.id == id);
        _errorMessage = null;
      } else {
        _errorMessage = 'Failed to delete player: ${response.statusCode}';
      }
    } catch (e) {
      _errorMessage = 'Error deleting player: $e';
    }

    _isLoading = false;
    notifyListeners();
    return _errorMessage;
  }
}
