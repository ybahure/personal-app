import 'package:hive_ce/hive_ce.dart';

class CoffeeLog extends HiveObject {
  final String id;
  final DateTime date;
  final String brand;
  final String? coffeeType; // e.g. Selection, Signature, Attikan Estate
  final String? origin;
  final String roastLevel; // Light, Medium, Medium-Dark, Dark
  final List<String> flavourNotes;
  final int rating; // 1-5
  final int acidity; // 1-5
  final int body; // 1-5
  final int balance; // 1-5
  final int flavour; // 1-5
  final double? priceInr;
  final int? weightGrams;
  final String? storeName;
  final String? purchaseUrl;
  final String? notes;
  final DateTime? roastDate;

  CoffeeLog({
    required this.id,
    required this.date,
    required this.brand,
    this.coffeeType,
    this.origin,
    required this.roastLevel,
    this.flavourNotes = const [],
    this.rating = 3,
    this.acidity = 3,
    this.body = 3,
    this.balance = 3,
    this.flavour = 3,
    this.priceInr,
    this.weightGrams,
    this.storeName,
    this.purchaseUrl,
    this.notes,
    this.roastDate,
  });

  CoffeeLog copyWith({
    String? id,
    DateTime? date,
    String? brand,
    String? coffeeType,
    String? origin,
    String? roastLevel,
    List<String>? flavourNotes,
    int? rating,
    int? acidity,
    int? body,
    int? balance,
    int? flavour,
    double? priceInr,
    int? weightGrams,
    String? storeName,
    String? purchaseUrl,
    String? notes,
    DateTime? roastDate,
  }) {
    return CoffeeLog(
      id: id ?? this.id,
      date: date ?? this.date,
      brand: brand ?? this.brand,
      coffeeType: coffeeType ?? this.coffeeType,
      origin: origin ?? this.origin,
      roastLevel: roastLevel ?? this.roastLevel,
      flavourNotes: flavourNotes ?? this.flavourNotes,
      rating: rating ?? this.rating,
      acidity: acidity ?? this.acidity,
      body: body ?? this.body,
      balance: balance ?? this.balance,
      flavour: flavour ?? this.flavour,
      priceInr: priceInr ?? this.priceInr,
      weightGrams: weightGrams ?? this.weightGrams,
      storeName: storeName ?? this.storeName,
      purchaseUrl: purchaseUrl ?? this.purchaseUrl,
      notes: notes ?? this.notes,
      roastDate: roastDate ?? this.roastDate,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'date': date.toIso8601String(),
    'brand': brand,
    'coffeeType': coffeeType,
    'origin': origin,
    'roastLevel': roastLevel,
    'flavourNotes': flavourNotes,
    'rating': rating,
    'acidity': acidity,
    'body': body,
    'balance': balance,
    'flavour': flavour,
    'priceInr': priceInr,
    'weightGrams': weightGrams,
    'storeName': storeName,
    'purchaseUrl': purchaseUrl,
    'notes': notes,
    'roastDate': roastDate?.toIso8601String(),
  };

  factory CoffeeLog.fromJson(Map<String, dynamic> json) => CoffeeLog(
    id: json['id'] as String,
    date: DateTime.parse(json['date'] as String),
    brand: json['brand'] as String? ?? '',
    coffeeType: json['coffeeType'] as String?,
    origin: json['origin'] as String?,
    roastLevel: json['roastLevel'] as String? ?? 'Medium',
    flavourNotes: List<String>.from(json['flavourNotes'] ?? []),
    rating: (json['rating'] as num?)?.toInt() ?? 3,
    acidity: (json['acidity'] as num?)?.toInt() ?? 3,
    body: (json['body'] as num?)?.toInt() ?? 3,
    balance: (json['balance'] as num?)?.toInt() ?? 3,
    flavour: (json['flavour'] as num?)?.toInt() ?? 3,
    priceInr: (json['priceInr'] as num?)?.toDouble(),
    weightGrams: (json['weightGrams'] as num?)?.toInt(),
    storeName: json['storeName'] as String?,
    purchaseUrl: json['purchaseUrl'] as String?,
    notes: json['notes'] as String?,
    roastDate: json['roastDate'] != null
        ? DateTime.parse(json['roastDate'] as String)
        : null,
  );
}

class CoffeeLogAdapter extends TypeAdapter<CoffeeLog> {
  @override
  final typeId = 16;

  @override
  CoffeeLog read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return CoffeeLog(
      id: fields[0] as String,
      date: fields[1] as DateTime,
      brand: fields[2] as String,
      origin: fields[3] as String?,
      roastLevel: fields[4] as String? ?? 'Medium',
      flavourNotes: (fields[5] as List?)?.cast<String>() ?? [],
      rating: fields[6] is num ? (fields[6] as num).toInt() : 3,
      acidity: fields[7] is num ? (fields[7] as num).toInt() : 3,
      body: fields[8] is num ? (fields[8] as num).toInt() : 3,
      balance: fields[9] is num ? (fields[9] as num).toInt() : 3,
      flavour: fields[10] is num ? (fields[10] as num).toInt() : 3,
      priceInr: fields[11] is num ? (fields[11] as num).toDouble() : null,
      weightGrams: fields[12] is num ? (fields[12] as num).toInt() : null,
      storeName: fields[13] as String?,
      purchaseUrl: fields[14] as String?,
      notes: fields[15] as String?,
      roastDate: fields[16] as DateTime?,
      coffeeType: fields[17] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, CoffeeLog obj) {
    writer
      ..writeByte(18) // number of fields
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.date)
      ..writeByte(2)
      ..write(obj.brand)
      ..writeByte(3)
      ..write(obj.origin)
      ..writeByte(4)
      ..write(obj.roastLevel)
      ..writeByte(5)
      ..write(obj.flavourNotes)
      ..writeByte(6)
      ..write(obj.rating)
      ..writeByte(7)
      ..write(obj.acidity)
      ..writeByte(8)
      ..write(obj.body)
      ..writeByte(9)
      ..write(obj.balance)
      ..writeByte(10)
      ..write(obj.flavour)
      ..writeByte(11)
      ..write(obj.priceInr)
      ..writeByte(12)
      ..write(obj.weightGrams)
      ..writeByte(13)
      ..write(obj.storeName)
      ..writeByte(14)
      ..write(obj.purchaseUrl)
      ..writeByte(15)
      ..write(obj.notes)
      ..writeByte(16)
      ..write(obj.roastDate)
      ..writeByte(17)
      ..write(obj.coffeeType);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CoffeeLogAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
