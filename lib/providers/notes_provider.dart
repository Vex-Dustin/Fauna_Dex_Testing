import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Catatan kesan pengguna untuk tiap satwa, disimpan PER AKUN.
/// Bentuk data: { 'komodo': 'Ketemu di Pulau Rinca...', ... }
class NotesProvider extends ChangeNotifier {
  String? _userId;
  Map<String, String> _notes = {};

  String noteOf(String animalId) => _notes[animalId] ?? '';
  int get count => _notes.length;

  String _keyFor(String userId) => 'animal_notes_$userId';

  Future<void> bindUser(String? userId) async {
    if (userId == _userId) return;
    _userId = userId;

    final prefs = await SharedPreferences.getInstance();
    if (_userId != userId) return;

    if (userId == null) {
      _notes = {};
    } else {
      final raw = prefs.getString(_keyFor(userId));
      _notes = raw == null
          ? {}
          : (jsonDecode(raw) as Map<String, dynamic>)
          .map((key, value) => MapEntry(key, value as String));
    }
    notifyListeners();
  }

  /// Teks kosong = hapus catatan.
  Future<void> setNote(String animalId, String text) async {
    final userId = _userId;
    if (userId == null) return;

    final trimmed = text.trim();
    if (trimmed.isEmpty) {
      _notes.remove(animalId);
    } else {
      _notes[animalId] = trimmed;
    }
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyFor(userId), jsonEncode(_notes));
  }
}