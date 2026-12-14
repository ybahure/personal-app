import 'package:flutter_test/flutter_test.dart';
import 'package:fitprint/models/coffee_log.dart';
import 'package:fitprint/providers/coffee_provider.dart';
import 'package:fitprint/services/storage_service.dart';

// Manual Mock
class MockStorageService extends Fake implements StorageService {
  List<CoffeeLog> _logs = [];

  @override
  List<CoffeeLog> getAllCoffeeLogs() => List.from(_logs);

  @override
  Future<void> saveCoffeeLog(CoffeeLog log) async {
    final index = _logs.indexWhere((l) => l.id == log.id);
    if (index >= 0) {
      _logs[index] = log;
    } else {
      _logs.add(log);
    }
  }

  @override
  Future<void> deleteCoffeeLog(String id) async {
    _logs.removeWhere((l) => l.id == id);
  }

  List<String> _customNotes = [];

  @override
  List<String> getCustomFlavourNotes() => List.from(_customNotes);

  @override
  Future<void> saveCustomFlavourNotes(List<String> notes) async {
    _customNotes = List.from(notes);
  }
}

class Fake implements StorageService {
  @override
  dynamic noSuchMethod(Invocation invocation) {
    throw UnimplementedError(invocation.memberName.toString());
  }
}

void main() {
  late MockStorageService mockStorage;
  late CoffeeProvider provider;

  setUp(() {
    mockStorage = MockStorageService();
    provider = CoffeeProvider(mockStorage);
  });

  test('Initial state is empty', () {
    expect(provider.logs, isEmpty);
    expect(provider.totalCount, 0);
    expect(provider.avgRating, 0);
    expect(provider.avgAcidity, 0);
    expect(provider.avgBody, 0);
    expect(provider.avgBalance, 0);
    expect(provider.avgFlavour, 0);
    expect(provider.totalSpent, 0.0);
    expect(provider.flavourProfile, isEmpty);
    expect(provider.ratingDistribution, [0, 0, 0, 0, 0]);
  });

  test('Adding a log updates count and stats', () async {
    await provider.addLog(
      brand: 'Blue Tokai',
      origin: 'Ethiopia Sidamo',
      roastLevel: 'Light',
      flavourNotes: ['Fruity', 'Floral'],
      rating: 5,
      acidity: 4,
      body: 3,
      balance: 4,
      flavour: 5,
      priceInr: 650,
      weightGrams: 250,
    );

    expect(provider.totalCount, 1);
    expect(provider.avgRating, 5.0);
    expect(provider.avgAcidity, 4.0);
    expect(provider.avgBody, 3.0);
    expect(provider.avgBalance, 4.0);
    expect(provider.avgFlavour, 5.0);
    expect(provider.totalSpent, 650.0);
    expect(provider.favouriteRoastLevel, 'Light');
    expect(provider.flavourProfile, {'Fruity': 1, 'Floral': 1});
    expect(provider.ratingDistribution, [0, 0, 0, 0, 1]);
  });

  test('Stats with multiple logs', () {
    final log1 = CoffeeLog(
      id: '1',
      date: DateTime(2024, 1, 1),
      brand: 'Blue Tokai',
      roastLevel: 'Light',
      flavourNotes: ['Fruity', 'Chocolate'],
      rating: 5,
      acidity: 5,
      body: 2,
      balance: 4,
      flavour: 5,
      priceInr: 650,
    );
    final log2 = CoffeeLog(
      id: '2',
      date: DateTime(2024, 1, 10),
      brand: 'Sleepy Owl',
      roastLevel: 'Dark',
      flavourNotes: ['Chocolate', 'Smoky'],
      rating: 3,
      acidity: 2,
      body: 5,
      balance: 3,
      flavour: 3,
      priceInr: 400,
    );
    final log3 = CoffeeLog(
      id: '3',
      date: DateTime(2024, 1, 20),
      brand: 'Blue Tokai',
      roastLevel: 'Light',
      flavourNotes: ['Fruity'],
      rating: 4,
      acidity: 4,
      body: 3,
      balance: 4,
      flavour: 4,
    );

    mockStorage._logs = [log1, log2, log3];
    provider = CoffeeProvider(mockStorage);

    expect(provider.totalCount, 3);

    // Avg rating: (5+3+4)/3 = 4.0
    expect(provider.avgRating, 4.0);

    // Avg acidity: (5+2+4)/3 ≈ 3.67
    expect(provider.avgAcidity, closeTo(3.67, 0.01));

    // Avg body: (2+5+3)/3 ≈ 3.33
    expect(provider.avgBody, closeTo(3.33, 0.01));

    // Total spent: 650+400+0 = 1050
    expect(provider.totalSpent, 1050.0);

    // Favourite roast: Light (2 vs 1)
    expect(provider.favouriteRoastLevel, 'Light');

    // Flavour profile
    expect(provider.flavourProfile['Fruity'], 2);
    expect(provider.flavourProfile['Chocolate'], 2);
    expect(provider.flavourProfile['Smoky'], 1);

    // Top brands: Blue Tokai avg (5+4)/2=4.5 > Sleepy Owl 3.0
    final brands = provider.topBrands;
    expect(brands.first.brand, 'Blue Tokai');
    expect(brands.first.avgRating, 4.5);
    expect(brands.first.count, 2);
    expect(brands.last.brand, 'Sleepy Owl');

    // Radar data — normalised
    final radar = provider.tasteRadarData;
    expect(radar['Acidity'], closeTo(3.67 / 5.0, 0.01));
    expect(radar['Body'], closeTo(3.33 / 5.0, 0.01));

    // Rating distribution: 0×1★, 0×2★, 1×3★, 1×4★, 1×5★
    expect(provider.ratingDistribution, [0, 0, 1, 1, 1]);
  });

  test('Delete removes log and updates stats', () async {
    await provider.addLog(
      brand: 'Brand A',
      roastLevel: 'Medium',
      rating: 4,
      acidity: 3,
      body: 3,
      balance: 3,
      flavour: 3,
    );
    expect(provider.totalCount, 1);

    final logId = provider.logs.first.id;
    await provider.deleteLog(logId);

    expect(provider.totalCount, 0);
    expect(provider.avgRating, 0);
  });

  test('Update modifies existing log', () async {
    await provider.addLog(
      brand: 'Brand A',
      roastLevel: 'Medium',
      rating: 3,
      acidity: 3,
      body: 3,
      balance: 3,
      flavour: 3,
    );

    final original = provider.logs.first;
    final updated = original.copyWith(rating: 5, brand: 'Brand B');
    await provider.updateLog(updated);

    expect(provider.logs.first.rating, 5);
    expect(provider.logs.first.brand, 'Brand B');
    expect(provider.avgRating, 5.0);
  });

  test('allBrands and allOrigins return unique sorted values', () async {
    await provider.addLog(brand: 'Zeta', roastLevel: 'Dark', origin: 'Brazil');
    await provider.addLog(brand: 'Alpha', roastLevel: 'Light', origin: 'Ethiopia');
    await provider.addLog(brand: 'Zeta', roastLevel: 'Medium', origin: 'Brazil');

    expect(provider.allBrands, ['Alpha', 'Zeta']);
    expect(provider.allOrigins, ['Brazil', 'Ethiopia']);
  });

  test('sorts logs by roastDate (newest first), falling back to date', () async {
    final now = DateTime.now();
    await provider.addLog(
      brand: 'Old Roast',
      roastLevel: 'Medium',
      roastDate: now.subtract(const Duration(days: 10)),
    );
    await provider.addLog(
      brand: 'Fresh Roast',
      roastLevel: 'Light',
      roastDate: now.subtract(const Duration(days: 1)),
    );
    await provider.addLog(
      brand: 'Medium Roast Date',
      roastLevel: 'Dark',
      roastDate: now.subtract(const Duration(days: 5)),
    );

    expect(provider.logs[0].brand, 'Fresh Roast');
    expect(provider.logs[1].brand, 'Medium Roast Date');
    expect(provider.logs[2].brand, 'Old Roast');
  });

  test('custom flavour notes are persisted and avoid duplicates', () async {
    await provider.addCustomFlavourNote('Jasmine');
    await provider.addCustomFlavourNote('jasmine'); // case-insensitive duplicate
    await provider.addCustomFlavourNote('Bergamot');

    expect(provider.customFlavourNotes.length, 2);
    expect(provider.customFlavourNotes, ['Bergamot', 'Jasmine']);
    expect(mockStorage.getCustomFlavourNotes(), ['Bergamot', 'Jasmine']);

    // Log with flavour notes automatically adds to custom notes
    await provider.addLog(
      brand: 'Specialty',
      roastLevel: 'Light',
      flavourNotes: ['Lavender', 'Jasmine'],
    );
    expect(provider.customFlavourNotes.contains('Lavender'), isTrue);
  });

  test('coffeeType is stored and allCoffeeTypes returns sorted unique types', () async {
    await provider.addLog(
      brand: 'Araku Coffee',
      coffeeType: 'Selection',
      roastLevel: 'Medium',
    );
    await provider.addLog(
      brand: 'Araku Coffee',
      coffeeType: 'Signature',
      roastLevel: 'Dark',
    );
    await provider.addLog(
      brand: 'Blue Tokai',
      coffeeType: 'Attikan Estate',
      roastLevel: 'Medium-Dark',
    );
    await provider.addLog(
      brand: 'Blue Tokai',
      coffeeType: 'Attikan Estate', // duplicate type
      roastLevel: 'Medium',
    );

    expect(provider.logs.firstWhere((l) => l.coffeeType == 'Selection').brand, 'Araku Coffee');
    expect(provider.allCoffeeTypes, ['Attikan Estate', 'Selection', 'Signature']);
  });
}
