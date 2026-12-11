import 'package:flutter/foundation.dart';

/// Menyimpan tab yang sedang aktif di bottom navigation,
/// supaya halaman lain (mis. Profil) bisa memindahkan tab.
class NavProvider extends ChangeNotifier {
  int _index = 0;
  int get index => _index;

  void go(int index) {
    if (index == _index) return;
    _index = index;
    notifyListeners();
  }
}