import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import '../models/animal.dart';

enum SortOption {
  numberAsc('Nomor terendah (pertama)'),
  numberDesc('Nomor tertinggi (pertama)'),
  nameAsc('Nama A–Z'),
  threatened('Paling terancam (pertama)');

  final String label;
  const SortOption(this.label);
}

class AnimalProvider extends ChangeNotifier {
  List<Animal> _animals = [];
  Map<String, int> _numbers = {};
  bool _isLoading = true;
  String _query = '';
  String _category = 'Semua';
  SortOption _sort = SortOption.numberAsc;

  List<Animal> get animals => _animals;
  bool _hasSearchQuery() => _query.trim().isNotEmpty;
  String get query => _query;
  bool get isLoading => _isLoading;
  String get selectedCategory => _category;
  SortOption get sort => _sort;

  List<String> get categories =>
      ['Semua', ...{..._animals.map((a) => a.category)}];

  /// Nomor Pokédex = urutan hewan di animals.json (mulai dari 1).
  int numberOf(String id) => _numbers[id] ?? 0;

  /// Hewan pilihan hari ini, berganti otomatis setiap hari.
  Animal? get featured {
    if (_animals.isEmpty) return null;
    final now = DateTime.now();
    final dayOfYear = now.difference(DateTime(now.year)).inDays;
    return _animals[dayOfYear % _animals.length];
  }

  static int _threatRank(String status) {
    switch (status) {
      case 'Kritis':
        return 0;
      case 'Terancam Punah':
        return 1;
      case 'Rentan':
        return 2;
      case 'Hampir Terancam':
        return 3;
      default:
        return 4;
    }
  }

  List<Animal> get filtered {
    final q = _query.toLowerCase();
    final result = _animals.where((a) {
      final matchCategory = _category == 'Semua' || a.category == _category;
      final matchQuery = !_hasSearchQuery() ||
          a.name.toLowerCase().contains(q) ||
          a.scientificName.toLowerCase().contains(q);
      return matchCategory && matchQuery;
    }).toList();

    switch (_sort) {
      case SortOption.numberAsc:
        break;
      case SortOption.numberDesc:
        return result.reversed.toList();
      case SortOption.nameAsc:
        result.sort(
                (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
        break;
      case SortOption.threatened:
        result.sort((a, b) {
          final r = _threatRank(a.conservationStatus)
              .compareTo(_threatRank(b.conservationStatus));
          return r != 0 ? r : numberOf(a.id).compareTo(numberOf(b.id));
        });
        break;
    }
    return result;
  }

  Future<void> loadAnimals() async {
    final raw = await rootBundle.loadString('assets/data/animals.json');
    final data = json.decode(raw) as List;
    _animals =
        data.map((e) => Animal.fromJson(e as Map<String, dynamic>)).toList();
    _numbers = {
      for (var i = 0; i < _animals.length; i++) _animals[i].id: i + 1,
    };
    _isLoading = false;
    notifyListeners();
  }

  void setQuery(String value) {
    _query = value;
    notifyListeners();
  }

  void setCategory(String value) {
    _category = value;
    notifyListeners();
  }

  void setSort(SortOption value) {
    _sort = value;
    notifyListeners();
  }
}