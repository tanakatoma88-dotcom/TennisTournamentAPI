import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  // Match the Flutter providers' base URLs (HTTP, localhost:5000)
  static const String _baseUrl = 'http://localhost:5000/api';
  static String? _token;

  static Future<void> _loadToken() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('token');
  }

  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', token);
    _token = token;
  }

  static Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    _token = null;
  }

  static Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    if (_token != null) 'Authorization': 'Bearer $_token',
  };

  // --- Auth endpoints ---

  static Future<Map<String, dynamic>> login(String email, String password) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );

    if (response.statusCode == 200) {
      if (response.body.isEmpty) throw ApiException(message: 'Server returned empty response');
      try {
        final dynamic data = jsonDecode(response.body);
        if (data is Map<String, dynamic>) {
          return data; // contains token, userId, email, fullName, role
        } else {
          throw ApiException(message: 'Invalid response format: expected JSON object');
        }
      } catch (e) {
        throw ApiException(message: 'Failed to parse response: $e');
      }
    } else {
      String message = 'Login failed (status ${response.statusCode})';
      try {
        final errorData = jsonDecode(response.body);
        if (errorData is Map && errorData.containsKey('message')) {
          message = errorData['message'];
        } else if (errorData is Map && errorData.containsKey('error')) {
          message = errorData['error'];
        }
      } catch (_) {
        if (response.reasonPhrase != null) {
          message = response.reasonPhrase!;
        }
      }
      throw ApiException(message: message);
    }
  }

  static Future<Map<String, dynamic>> register(Map<String, dynamic> data) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/auth/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(data),
    );

    if (response.statusCode == 200) {
      if (response.body.isEmpty) throw ApiException(message: 'Server returned empty response');
      try {
        final dynamic result = jsonDecode(response.body);
        if (result is Map<String, dynamic>) {
          return result; // contains token, userId, email, fullName, role, message
        } else {
          throw ApiException(message: 'Invalid response format: expected JSON object');
        }
      } catch (e) {
        throw ApiException(message: 'Failed to parse response: $e');
      }
    } else {
      String message = 'Registration failed (status ${response.statusCode})';
      try {
        final errorData = jsonDecode(response.body);
        if (errorData is Map && errorData.containsKey('message')) {
          message = errorData['message'];
        } else if (errorData is Map && errorData.containsKey('error')) {
          message = errorData['error'];
        }
      } catch (_) {
        if (response.reasonPhrase != null) {
          message = response.reasonPhrase!;
        }
      }
      throw ApiException(message: message);
    }
  }

  // --- Match endpoints (singular: /match) ---

  static Future<List<dynamic>> getMatches({String? tournamentId, String? status, String? playerId}) async {
    await _loadToken();
    final queryParams = <String, String>{};
    if (tournamentId != null) queryParams['tournamentId'] = tournamentId;
    if (status != null) queryParams['status'] = status;
    if (playerId != null) queryParams['playerId'] = playerId;
    final uri = Uri.parse('$_baseUrl/match').replace(queryParameters: queryParams);
    final response = await http.get(uri, headers: _headers);
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw ApiException(message: 'Failed to load matches');
    }
  }

  static Future<Map<String, dynamic>> getMatch(String id) async {
    await _loadToken();
    final response = await http.get(
      Uri.parse('$_baseUrl/match/$id'),
      headers: _headers,
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw ApiException(message: 'Failed to load match');
    }
  }

  static Future<Map<String, dynamic>> createMatch(Map<String, dynamic> data) async {
    await _loadToken();
    final response = await http.post(
      Uri.parse('$_baseUrl/match'),
      headers: _headers,
      body: jsonEncode(data),
    );
    if (response.statusCode == 201) {
      return jsonDecode(response.body);
    } else {
      throw ApiException(message: 'Failed to create match');
    }
  }

  static Future<Map<String, dynamic>> updateMatch(String id, Map<String, dynamic> data) async {
    await _loadToken();
    final response = await http.put(
      Uri.parse('$_baseUrl/match/$id'),
      headers: _headers,
      body: jsonEncode(data),
    );
    if (response.statusCode == 200 || response.statusCode == 204) {
      return response.statusCode == 204 ? {} : jsonDecode(response.body);
    } else {
      throw ApiException(message: 'Failed to update match');
    }
  }

  static Future<void> deleteMatch(String id) async {
    await _loadToken();
    final response = await http.delete(
      Uri.parse('$_baseUrl/match/$id'),
      headers: _headers,
    );
    if (response.statusCode != 204) {
      throw ApiException(message: 'Failed to delete match');
    }
  }

  static Future<void> startMatch(String id) async {
    await _loadToken();
    final response = await http.put(
      Uri.parse('$_baseUrl/match/$id/start'),
      headers: _headers,
    );
    if (response.statusCode != 200 && response.statusCode != 204) {
      throw ApiException(message: 'Failed to start match');
    }
  }

  static Future<void> updateMatchSets(String id, List<Map<String, dynamic>> sets) async {
    await _loadToken();
    final response = await http.put(
      Uri.parse('$_baseUrl/match/$id/sets'),
      headers: _headers,
      body: jsonEncode(sets),
    );
    if (response.statusCode != 200 && response.statusCode != 204) {
      throw ApiException(message: 'Failed to update sets');
    }
  }

  static Future<void> setMatchWinner(String id, String winnerId) async {
    await _loadToken();
    final response = await http.put(
      Uri.parse('$_baseUrl/match/$id/winner/$winnerId'),
      headers: _headers,
    );
    if (response.statusCode != 200 && response.statusCode != 204) {
      throw ApiException(message: 'Failed to set winner');
    }
  }

  static Future<void> generateDraw(Map<String, dynamic> data) async {
    await _loadToken();
    final response = await http.post(
      Uri.parse('$_baseUrl/match/generate-draw'),
      headers: _headers,
      body: jsonEncode(data),
    );
    if (response.statusCode != 200 && response.statusCode != 201) {
      throw ApiException(message: 'Failed to generate draw');
    }
  }

  // --- News endpoints (singular: /news) ---

  static Future<List<dynamic>> getNews({String? category, String? search}) async {
    await _loadToken();
    final queryParams = <String, String>{};
    if (category != null) queryParams['category'] = category;
    if (search != null) queryParams['search'] = search;
    final uri = Uri.parse('$_baseUrl/news').replace(queryParameters: queryParams);
    final response = await http.get(uri, headers: _headers);
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw ApiException(message: 'Failed to load news');
    }
  }

  static Future<Map<String, dynamic>> createNews(Map<String, dynamic> data) async {
    await _loadToken();
    final response = await http.post(
      Uri.parse('$_baseUrl/news'),
      headers: _headers,
      body: jsonEncode(data),
    );
    if (response.statusCode == 201) {
      return jsonDecode(response.body);
    } else {
      throw ApiException(message: 'Failed to create news');
    }
  }

  static Future<Map<String, dynamic>> updateNews(String id, Map<String, dynamic> data) async {
    await _loadToken();
    final response = await http.put(
      Uri.parse('$_baseUrl/news/$id'),
      headers: _headers,
      body: jsonEncode(data),
    );
    if (response.statusCode == 200 || response.statusCode == 204) {
      return response.statusCode == 204 ? {} : jsonDecode(response.body);
    } else {
      throw ApiException(message: 'Failed to update news');
    }
  }

  static Future<void> deleteNews(String id) async {
    await _loadToken();
    final response = await http.delete(
      Uri.parse('$_baseUrl/news/$id'),
      headers: _headers,
    );
    if (response.statusCode != 204) {
      throw ApiException(message: 'Failed to delete news');
    }
  }

  // --- Player endpoints (singular: /player) ---

  static Future<List<dynamic>> getPlayers({String? search, String? gender}) async {
    await _loadToken();
    final queryParams = <String, String>{};
    if (search != null) queryParams['search'] = search;
    if (gender != null) queryParams['gender'] = gender;
    final uri = Uri.parse('$_baseUrl/player').replace(queryParameters: queryParams);
    final response = await http.get(uri, headers: _headers);
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw ApiException(message: 'Failed to load players');
    }
  }

  static Future<Map<String, dynamic>> createPlayer(Map<String, dynamic> data) async {
    await _loadToken();
    final response = await http.post(
      Uri.parse('$_baseUrl/player'),
      headers: _headers,
      body: jsonEncode(data),
    );
    if (response.statusCode == 201) {
      return jsonDecode(response.body);
    } else {
      throw ApiException(message: 'Failed to create player');
    }
  }

  static Future<Map<String, dynamic>> updatePlayer(String id, Map<String, dynamic> data) async {
    await _loadToken();
    final response = await http.put(
      Uri.parse('$_baseUrl/player/$id'),
      headers: _headers,
      body: jsonEncode(data),
    );
    if (response.statusCode == 200 || response.statusCode == 204) {
      return response.statusCode == 204 ? {} : jsonDecode(response.body);
    } else {
      throw ApiException(message: 'Failed to update player');
    }
  }

  static Future<void> deletePlayer(String id) async {
    await _loadToken();
    final response = await http.delete(
      Uri.parse('$_baseUrl/player/$id'),
      headers: _headers,
    );
    if (response.statusCode != 204) {
      throw ApiException(message: 'Failed to delete player');
    }
  }

  // --- Tournament endpoints (singular: /tournament) ---

  static Future<List<dynamic>> getTournaments({String? status, String? category}) async {
    await _loadToken();
    final queryParams = <String, String>{};
    if (status != null) queryParams['status'] = status;
    if (category != null) queryParams['category'] = category;
    final uri = Uri.parse('$_baseUrl/tournament').replace(queryParameters: queryParams);
    final response = await http.get(uri, headers: _headers);
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw ApiException(message: 'Failed to load tournaments');
    }
  }

  static Future<Map<String, dynamic>> createTournament(Map<String, dynamic> data) async {
    await _loadToken();
    final response = await http.post(
      Uri.parse('$_baseUrl/tournament'),
      headers: _headers,
      body: jsonEncode(data),
    );
    if (response.statusCode == 201) {
      return jsonDecode(response.body);
    } else {
      throw ApiException(message: 'Failed to create tournament');
    }
  }

  static Future<Map<String, dynamic>> updateTournament(String id, Map<String, dynamic> data) async {
    await _loadToken();
    final response = await http.put(
      Uri.parse('$_baseUrl/tournament/$id'),
      headers: _headers,
      body: jsonEncode(data),
    );
    if (response.statusCode == 200 || response.statusCode == 204) {
      return response.statusCode == 204 ? {} : jsonDecode(response.body);
    } else {
      throw ApiException(message: 'Failed to update tournament');
    }
  }

  static Future<void> deleteTournament(String id) async {
    await _loadToken();
    final response = await http.delete(
      Uri.parse('$_baseUrl/tournament/$id'),
      headers: _headers,
    );
    if (response.statusCode != 204) {
      throw ApiException(message: 'Failed to delete tournament');
    }
  }

  // --- Venue endpoints (singular: /venue) ---

  static Future<List<dynamic>> getVenues({String? search}) async {
    await _loadToken();
    final queryParams = <String, String>{};
    if (search != null) queryParams['search'] = search;
    final uri = Uri.parse('$_baseUrl/venue').replace(queryParameters: queryParams);
    final response = await http.get(uri, headers: _headers);
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw ApiException(message: 'Failed to load venues');
    }
  }

  static Future<Map<String, dynamic>> createVenue(Map<String, dynamic> data) async {
    await _loadToken();
    // Remove 'id' field for creation – server generates new GUID
    final creationData = Map<String, dynamic>.from(data)..remove('id');
    final response = await http.post(
      Uri.parse('$_baseUrl/venue'),
      headers: _headers,
      body: jsonEncode(creationData),
    );
    if (response.statusCode == 201) {
      return jsonDecode(response.body);
    } else {
      String message = 'Failed to create venue';
      try {
        final error = jsonDecode(response.body);
        if (error is Map) {
          if (error.containsKey('title')) {
            message = error['title'];
          } else if (error.containsKey('message')) {
            message = error['message'];
          } else if (error.containsKey('errors')) {
            // Flatten validation errors
            final errors = error['errors'] as Map;
            message = errors.values
                .expand((e) => e is List ? e : [e])
                .map((e) => e.toString())
                .join('\n');
          }
        }
      } catch (_) {}
      throw ApiException(message: message);
    }
  }

  static Future<Map<String, dynamic>> updateVenue(String id, Map<String, dynamic> data) async {
    await _loadToken();
    final updateData = Map<String, dynamic>.from(data);
    final response = await http.put(
      Uri.parse('$_baseUrl/venue/$id'),
      headers: _headers,
      body: jsonEncode(updateData),
    );
    if (response.statusCode == 200 || response.statusCode == 204) {
      return response.statusCode == 204 ? {} : jsonDecode(response.body);
    } else {
      String message = 'Failed to update venue';
      try {
        final error = jsonDecode(response.body);
        if (error is Map && error.containsKey('message')) {
          message = error['message'];
        }
      } catch (_) {}
      throw ApiException(message: message);
    }
  }

  static Future<void> deleteVenue(String id) async {
    await _loadToken();
    final response = await http.delete(
      Uri.parse('$_baseUrl/venue/$id'),
      headers: _headers,
    );
    if (response.statusCode != 204) {
      throw ApiException(message: 'Failed to delete venue');
    }
  }
}

/// Exception class for API errors – with toString() override to display message.
class ApiException implements Exception {
  final String message;
  ApiException({required this.message});

  @override
  String toString() => message;
}
