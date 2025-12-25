import 'package:flutter/material.dart';
import '../models/crypto_model.dart';
import '../models/news_model.dart';
import '../services/api_service.dart';
import '../services/favorites_service.dart';
import '../services/news_service.dart';

class CryptoProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  final FavoritesService _favoritesService = FavoritesService();
  final NewsService _newsService = NewsService();

  List<CryptoModel> _cryptoList = [];
  List<CryptoModel> _filteredList = [];
  List<String> _favorites = [];
  List<NewsModel> _newsList = [];
  bool _isLoading = false;
  bool _isLoadingNews = false;
  String? _errorMessage;
  String? _newsErrorMessage;

  List<CryptoModel> get cryptoList => _cryptoList;
  List<CryptoModel> get filteredList => _filteredList;
  List<String> get favorites => _favorites;
  List<NewsModel> get newsList => _newsList;
  bool get isLoading => _isLoading;
  bool get isLoadingNews => _isLoadingNews;
  String? get errorMessage => _errorMessage;
  String? get newsErrorMessage => _newsErrorMessage;

  List<CryptoModel> get favoriteCryptos {
    return _cryptoList.where((crypto) => _favorites.contains(crypto.id)).toList();
  }

  Future<void> loadCryptoList() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _cryptoList = await _apiService.getCryptoList();
      _filteredList = _cryptoList;
      await loadFavorites();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadFavorites() async {
    _favorites = await _favoritesService.getFavorites();
    notifyListeners();
  }

  Future<void> toggleFavorite(String cryptoId) async {
    if (_favorites.contains(cryptoId)) {
      await _favoritesService.removeFavorite(cryptoId);
      _favorites.remove(cryptoId);
    } else {
      await _favoritesService.addFavorite(cryptoId);
      _favorites.add(cryptoId);
    }
    notifyListeners();
  }

  bool isFavorite(String cryptoId) {
    return _favorites.contains(cryptoId);
  }

  void searchCrypto(String query) {
    if (query.isEmpty) {
      _filteredList = _cryptoList;
    } else {
      _filteredList = _cryptoList.where((crypto) =>
        crypto.name.toLowerCase().contains(query.toLowerCase()) ||
        crypto.symbol.toLowerCase().contains(query.toLowerCase())
      ).toList();
    }
    notifyListeners();
  }

  Future<void> refreshCryptoList() async {
    await loadCryptoList();
  }

  Future<void> loadNews() async {
    _isLoadingNews = true;
    _newsErrorMessage = null;
    notifyListeners();

    try {
      _newsList = await _newsService.fetchCryptoNews();
      _isLoadingNews = false;
      notifyListeners();
    } catch (e) {
      _newsErrorMessage = e.toString();
      _isLoadingNews = false;
      notifyListeners();
    }
  }

  Future<void> refreshNews() async {
    await loadNews();
  }
}
