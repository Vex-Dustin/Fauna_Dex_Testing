import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppUser {
  final String id;
  final String name;
  final String email;
  final String bio;
  final String avatarEmoji;

  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.bio,
    required this.avatarEmoji,
  });

  factory AppUser.fromMap(Map<String, dynamic> map) {
    return AppUser(
      id: map['id'] as String,
      name: map['name'] as String,
      email: map['email'] as String,
      bio: (map['bio'] as String?) ?? '',
      avatarEmoji: (map['avatarEmoji'] as String?) ?? '🦅',
    );
  }
}

/// Akun disimpan LOKAL di perangkat (shared_preferences). Kata sandi tidak
/// disimpan polos, hanya hash SHA-256 + salt acak. Cocok untuk tugas/demo,
/// bukan untuk produksi (untuk produksi pakai Firebase Auth atau backend).
class AuthProvider extends ChangeNotifier {
  static const _usersKey = 'auth_users';
  static const _sessionKey = 'auth_session';

  List<Map<String, dynamic>> _users = [];
  AppUser? _user;
  bool _ready = false;

  AppUser? get user => _user;
  bool get isLoggedIn => _user != null;

  /// false selama data akun masih dibaca dari penyimpanan.
  bool get ready => _ready;

  AuthProvider() {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();

    final raw = prefs.getString(_usersKey);
    if (raw != null) {
      _users = (jsonDecode(raw) as List)
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
    }

    final sessionId = prefs.getString(_sessionKey);
    if (sessionId != null) {
      final found = _users.where((u) => u['id'] == sessionId);
      if (found.isNotEmpty) _user = AppUser.fromMap(found.first);
    }

    _ready = true;
    notifyListeners();
  }

  String _newSalt() {
    final random = Random.secure();
    return base64UrlEncode(List<int>.generate(16, (_) => random.nextInt(256)));
  }

  String _hash(String password, String salt) =>
      sha256.convert(utf8.encode('$salt:$password')).toString();

  Future<void> _saveUsers() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_usersKey, jsonEncode(_users));
  }

  Future<void> _startSession(Map<String, dynamic> data) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_sessionKey, data['id'] as String);
    _user = AppUser.fromMap(data);
    notifyListeners();
  }

  /// Mengembalikan pesan error, atau null kalau berhasil.
  Future<String?> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    final mail = email.trim().toLowerCase();
    if (_users.any((u) => u['email'] == mail)) {
      return 'Email ini sudah terdaftar. Silakan masuk.';
    }

    final salt = _newSalt();
    final data = <String, dynamic>{
      'id': DateTime.now().microsecondsSinceEpoch.toString(),
      'name': name.trim(),
      'email': mail,
      'bio': 'Pecinta satwa liar dan kelestarian alam Indonesia.',
      'avatarEmoji': '🦅',
      'salt': salt,
      'hash': _hash(password, salt),
    };
    _users.add(data);
    await _saveUsers();
    await _startSession(data);
    return null;
  }

  /// Mengembalikan pesan error, atau null kalau berhasil.
  Future<String?> login({
    required String email,
    required String password,
  }) async {
    final mail = email.trim().toLowerCase();
    final found = _users.where((u) => u['email'] == mail);
    const wrong = 'Email atau kata sandi salah.';
    if (found.isEmpty) return wrong;

    final data = found.first;
    if (_hash(password, data['salt'] as String) != data['hash']) return wrong;

    await _startSession(data);
    return null;
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sessionKey);
    _user = null;
    notifyListeners();
  }

  Future<void> updateProfile({
    required String name,
    required String bio,
    required String avatarEmoji,
  }) async {
    final current = _user;
    if (current == null) return;
    final index = _users.indexWhere((u) => u['id'] == current.id);
    if (index == -1) return;

    _users[index]['name'] = name;
    _users[index]['bio'] = bio;
    _users[index]['avatarEmoji'] = avatarEmoji;
    _user = AppUser.fromMap(_users[index]);
    notifyListeners();
    await _saveUsers();
  }
}