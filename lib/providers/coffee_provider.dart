import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/coffee_log.dart';
import '../services/storage_service.dart';
import 'achievement_provider.dart';

class CoffeeProvider extends ChangeNotifier {
  static const _uuid = Uuid();
  final StorageService _storage;
  List<CoffeeLog> _logs = [];

  AchievementProvider? _achievementProvider;

  /// Set a reference to the AchievementProvider for badge evaluation.
  void setAchievementProvider(AchievementProvider provider) {
    _achievementProvider = provider;
  }

  CoffeeProvider(this._storage) {
    _loadData();
  }

  List<CoffeeLog> get logs => _logs;
  List<String> _customFlavourNotes = [];
  List<String> get customFlavourNotes => _customFlavourNotes;

  void _loadData() {
    _logs = _storage.getAllCoffeeLogs();
    _sortLogs();

    // Load persisted custom notes from storage and any existing logs
    final stored = _storage.getCustomFlavourNotes();
    final combined = <String>{...stored};
    for (final log in _logs) {
      combined.addAll(log.flavourNotes);
    }
    _customFlavourNotes = combined.toList()..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    if (_customFlavourNotes.length != stored.length) {
      _storage.saveCustomFlavourNotes(_customFlavourNotes);
    }

    notifyListeners();
  }

  void _sortLogs() {
    _logs.sort((a, b) {
      final aDate = a.roastDate ?? a.date;
      final bDate = b.roastDate ?? b.date;
      return bDate.compareTo(aDate);
    });
  }

  /// Trigger achievement evaluation with the current coffee logs.
  void _evaluateAchievements() {
    _achievementProvider?.evaluate(
      dayLogs: [],
      sleepLogs: [],
      runLogs: [],
      coffeeLogs: _logs,
    );
  }

  Future<void> addCustomFlavourNote(String note) async {
    final trimmed = note.trim();
    if (trimmed.isEmpty) return;
    final exists = _customFlavourNotes.any(
      (n) => n.toLowerCase() == trimmed.toLowerCase(),
    );
    if (!exists) {
      _customFlavourNotes.add(trimmed);
      _customFlavourNotes.sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
      await _storage.saveCustomFlavourNotes(_customFlavourNotes);
      notifyListeners();
    }
  }

  Future<void> _persistNewFlavourNotes(List<String> notes) async {
    bool updated = false;
    for (final note in notes) {
      final trimmed = note.trim();
      if (trimmed.isEmpty) continue;
      final exists = _customFlavourNotes.any(
        (n) => n.toLowerCase() == trimmed.toLowerCase(),
      );
      if (!exists) {
        _customFlavourNotes.add(trimmed);
        updated = true;
      }
    }
    if (updated) {
      _customFlavourNotes.sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
      await _storage.saveCustomFlavourNotes(_customFlavourNotes);
    }
  }

  Future<void> addLog({
    required String brand,
    String? coffeeType,
    String? origin,
    required String roastLevel,
    List<String> flavourNotes = const [],
    int rating = 3,
    int acidity = 3,
    int body = 3,
    int balance = 3,
    int flavour = 3,
    double? priceInr,
    int? weightGrams,
    String? storeName,
    String? purchaseUrl,
    String? notes,
    DateTime? roastDate,
  }) async {
    final log = CoffeeLog(
      id: _uuid.v4(),
      date: DateTime.now(),
      brand: brand,
      coffeeType: coffeeType,
      origin: origin,
      roastLevel: roastLevel,
      flavourNotes: flavourNotes,
      rating: rating,
      acidity: acidity,
      body: body,
      balance: balance,
      flavour: flavour,
      priceInr: priceInr,
      weightGrams: weightGrams,
      storeName: storeName,
      purchaseUrl: purchaseUrl,
      notes: notes,
      roastDate: roastDate,
    );
    await _storage.saveCoffeeLog(log);
    await _persistNewFlavourNotes(flavourNotes);
    _logs.insert(0, log);
    _sortLogs();
    notifyListeners();
    _evaluateAchievements();
  }

  Future<void> updateLog(CoffeeLog log) async {
    await _storage.saveCoffeeLog(log);
    await _persistNewFlavourNotes(log.flavourNotes);
    final index = _logs.indexWhere((l) => l.id == log.id);
    if (index >= 0) {
      _logs[index] = log;
    }
    _sortLogs();
    notifyListeners();
    _evaluateAchievements();
  }

  Future<void> deleteLog(String id) async {
    await _storage.deleteCoffeeLog(id);
    _logs.removeWhere((l) => l.id == id);
    notifyListeners();
    _evaluateAchievements();
  }

  // --- Stats ---

  int get totalCount => _logs.length;

  double get avgRating {
    if (_logs.isEmpty) return 0;
    return _logs.fold(0, (sum, l) => sum + l.rating) / _logs.length;
  }

  double get avgAcidity {
    if (_logs.isEmpty) return 0;
    return _logs.fold(0, (sum, l) => sum + l.acidity) / _logs.length;
  }

  double get avgBody {
    if (_logs.isEmpty) return 0;
    return _logs.fold(0, (sum, l) => sum + l.body) / _logs.length;
  }

  double get avgBalance {
    if (_logs.isEmpty) return 0;
    return _logs.fold(0, (sum, l) => sum + l.balance) / _logs.length;
  }

  double get avgFlavour {
    if (_logs.isEmpty) return 0;
    return _logs.fold(0, (sum, l) => sum + l.flavour) / _logs.length;
  }

  /// Returns normalised 0–1 values for the radar chart.
  Map<String, double> get tasteRadarData {
    return {
      'Acidity': avgAcidity / 5.0,
      'Body': avgBody / 5.0,
      'Balance': avgBalance / 5.0,
      'Flavour': avgFlavour / 5.0,
    };
  }

  /// Brands sorted by average rating (descending).
  List<({String brand, double avgRating, int count})> get topBrands {
    final brandMap = <String, List<int>>{};
    for (final log in _logs) {
      brandMap.putIfAbsent(log.brand, () => []).add(log.rating);
    }
    final result = brandMap.entries.map((e) {
      final avg = e.value.fold(0, (s, r) => s + r) / e.value.length;
      return (brand: e.key, avgRating: avg, count: e.value.length);
    }).toList();
    result.sort((a, b) => b.avgRating.compareTo(a.avgRating));
    return result;
  }

  /// Most-logged roast level.
  String get favouriteRoastLevel {
    if (_logs.isEmpty) return '—';
    final counts = <String, int>{};
    for (final log in _logs) {
      counts[log.roastLevel] = (counts[log.roastLevel] ?? 0) + 1;
    }
    return counts.entries.reduce((a, b) => a.value >= b.value ? a : b).key;
  }

  /// Frequency map of flavour notes for the chip cloud.
  Map<String, int> get flavourProfile {
    final counts = <String, int>{};
    for (final log in _logs) {
      for (final note in log.flavourNotes) {
        counts[note] = (counts[note] ?? 0) + 1;
      }
    }
    return counts;
  }

  double get totalSpent {
    return _logs.fold(0.0, (sum, l) => sum + (l.priceInr ?? 0));
  }

  /// Count per star rating (index 0 = 1★, index 4 = 5★).
  List<int> get ratingDistribution {
    final dist = List.filled(5, 0);
    for (final log in _logs) {
      if (log.rating >= 1 && log.rating <= 5) {
        dist[log.rating - 1]++;
      }
    }
    return dist;
  }

  /// All unique brands for autocomplete.
  List<String> get allBrands =>
      _logs.map((l) => l.brand).toSet().toList()..sort();

  /// All unique origins for autocomplete.
  List<String> get allOrigins =>
      _logs.where((l) => l.origin != null).map((l) => l.origin!).toSet().toList()
        ..sort();

  /// All unique coffee types/names for autocomplete.
  List<String> get allCoffeeTypes =>
      _logs
          .where((l) => l.coffeeType != null && l.coffeeType!.trim().isNotEmpty)
          .map((l) => l.coffeeType!.trim())
          .toSet()
          .toList()
        ..sort();

  /// All unique custom flavour notes that users have added.
  Set<String> get allCustomFlavourNotes => _customFlavourNotes.toSet();
}
