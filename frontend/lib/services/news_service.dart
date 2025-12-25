import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/news_model.dart';

class NewsService {
  static const String _baseUrl = 'https://min-api.cryptocompare.com/data/v2';
  static const String _apiKey = 'YOUR_API_KEY'; // Optional, bisa kosong untuk rate limit standard

  Future<List<NewsModel>> fetchCryptoNews() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/news/?lang=EN&sortOrder=latest'),
        headers: _apiKey.isNotEmpty ? {'authorization': 'Apikey $_apiKey'} : {},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List newsData = data['Data'] ?? [];
        
        return newsData.map((json) => NewsModel.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load news: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Error fetching crypto news: $e');
      return [];
    }
  }

  Future<List<NewsModel>> fetchNewsByCategory(String category) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/news/?lang=EN&categories=$category&sortOrder=latest'),
        headers: _apiKey.isNotEmpty ? {'authorization': 'Apikey $_apiKey'} : {},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List newsData = data['Data'] ?? [];
        
        return newsData.map((json) => NewsModel.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load news by category: ${response.statusCode}');   
      }
    } catch (e) {
      debugPrint('Error fetching news by category: $e');
      return [];
    }
  }

  Future<List<NewsModel>> fetchNewsByCrypto(String cryptoSymbol) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/news/?lang=EN&sortOrder=latest'),
        headers: _apiKey.isNotEmpty ? {'authorization': 'Apikey $_apiKey'} : {},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List newsData = data['Data'] ?? [];
        
        final allNews = newsData.map((json) => NewsModel.fromJson(json)).toList();
        
        final filteredNews = allNews.where((news) {
          final titleLower = news.title.toLowerCase();
          final descLower = news.description.toLowerCase();
          final symbol = cryptoSymbol.toLowerCase();
          
          return titleLower.contains(symbol) || 
                 descLower.contains(symbol) ||
                 titleLower.contains(symbol.replaceAll('usd', '').replaceAll('usdt', ''));
        }).toList();
        
        return filteredNews.take(10).toList();
      } else {
        throw Exception('Failed to load news for $cryptoSymbol: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Error fetching news for $cryptoSymbol: $e');
      return [];
    }
  }
}
