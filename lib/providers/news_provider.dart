import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/news.dart';

class NewsProvider extends ChangeNotifier {
  static const String baseUrl = 'http://localhost:5000/api/news'; // Update with your API URL

  List<News> _news = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<News> get news => _news;
  bool get isLoading => _isLoading;
  String? get error => _errorMessage;

  // Load all news
  Future<String?> loadNews({String? category, String? search}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      String url = baseUrl;
      List<String> queryParams = [];

      if (category != null && category.isNotEmpty) {
        queryParams.add('category=$category');
      }
      if (search != null && search.isNotEmpty) {
        queryParams.add('search=$search');
      }

      if (queryParams.isNotEmpty) {
        url += '?${queryParams.join('&')}';
      }

      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final List<dynamic> jsonData = jsonDecode(response.body);
        _news = jsonData.map((item) => News.fromJson(item)).toList();
        _errorMessage = null;
      } else {
        _errorMessage = 'Failed to load news: ${response.statusCode}';
      }
    } catch (e) {
      _errorMessage = 'Error loading news: $e';
    }

    _isLoading = false;
    notifyListeners();
    return _errorMessage;
  }

  // Get single news article by ID
  Future<News?> getNews(int id) async {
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
        return News.fromJson(jsonData);
      } else {
        _errorMessage = 'Failed to load news: ${response.statusCode}';
      }
    } catch (e) {
      _errorMessage = 'Error loading news: $e';
    }

    _isLoading = false;
    notifyListeners();
    return null;
  }

  // Add new news
  Future<String?> addNews(News news) async {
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
        body: jsonEncode(news.toJson()),
      );

      if (response.statusCode == 201) {
        final jsonData = jsonDecode(response.body);
        _news.add(News.fromJson(jsonData));
        _errorMessage = null;
      } else {
        try {
          final errorData = jsonDecode(response.body);
          if (errorData.containsKey('message')) {
            _errorMessage = errorData['message'];
          } else {
            _errorMessage = 'Failed to create news: ${response.statusCode}';
          }
        } catch (e) {
          _errorMessage = 'Failed to create news: ${response.statusCode}';
        }
      }
    } catch (e) {
      _errorMessage = 'Error creating news: $e';
    }

    _isLoading = false;
    notifyListeners();
    return _errorMessage;
  }

  // Delete news
  Future<String?> deleteNews(int id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await http.delete(Uri.parse('$baseUrl/$id'));

      if (response.statusCode == 204 || response.statusCode == 200) {
        _news.removeWhere((n) => n.id == id);
        _errorMessage = null;
      } else {
        _errorMessage = 'Failed to delete news: ${response.statusCode}';
      }
    } catch (e) {
      _errorMessage = 'Error deleting news: $e';
    }

    _isLoading = false;
    notifyListeners();
    return _errorMessage;
  }
}
