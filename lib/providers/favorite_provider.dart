import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Favorit disimpan PER AKUN. Provider ini dihubungkan ke AuthProvider lewat
/// ChangeNotifierProxyProvider di main.dart, yang memanggil bindUser().
class FavoriteProvider extends ChangeNotifier {
  String? _userId;
  List<String> _favoriteIds = [];

  List<String> get favoriteIds => _favoriteIds;
  int get count => _favoriteIds.length;

  bool isFavorite(String id) => _favoriteIds.contains(id);

  String _keyFor(String userId) => 'favorite_animal_ids_$userId';

  Future<void> bindUser(String? userId) async {
    if (userId == _userId) return;
    _userId = userId;

    final prefs = await SharedPreferences.getInstance();
    if (_userId != userId) return; // akun berganti lagi saat menunggu

    _favoriteIds = userId == null
        ? []
        : List<String>.from(prefs.getStringList(_keyFor(userId)) ?? []);
    notifyListeners();
  }

  Future<void> toggleFavorite(String id) async {
    final userId = _userId;
    if (userId == null) return;

    if (_favoriteIds.contains(id)) {
      _favoriteIds.remove(id);
    } else {
      _favoriteIds.add(id);
    }
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_keyFor(userId), _favoriteIds);
  }
}