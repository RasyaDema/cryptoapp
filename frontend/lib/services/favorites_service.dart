import 'package:shared_preferences/shared_preferences.dart';

class FavoritesService {
  static const String _favoritesKey = 'favorites';

  Future<List<String>> getFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_favoritesKey) ?? [];
  }

  Future<void> addFavorite(String cryptoId) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> favorites = await getFavorites();
    
    if (!favorites.contains(cryptoId)) {
      favorites.add(cryptoId);
      await prefs.setStringList(_favoritesKey, favorites);
    }
  }

  Future<void> removeFavorite(String cryptoId) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> favorites = await getFavorites();
    
    favorites.remove(cryptoId);
    await prefs.setStringList(_favoritesKey, favorites);
  }

  Future<bool> isFavorite(String cryptoId) async {
    List<String> favorites = await getFavorites();
    return favorites.contains(cryptoId);
  }
}
