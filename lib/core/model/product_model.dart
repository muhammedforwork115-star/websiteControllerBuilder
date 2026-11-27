import 'package:hive/hive.dart';

class Attributes {
  final double? weightperOne;
  final double? fullWeight;
  final int? packageSize;

  int? packageCount;

  Attributes({
    this.weightperOne,
    this.fullWeight,
    this.packageSize,
    this.packageCount,
  });

  Attributes copyWith({
    double? weight,
    double? fullWeight,
    int? packageSize,
    double? weightperOne,
    int? packageCount,
  }) {
    return Attributes(
      weightperOne: weight ?? this.weightperOne,
      fullWeight: fullWeight ?? this.fullWeight,
      packageSize: packageSize ?? this.packageSize,
      packageCount: packageCount ?? this.packageCount,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "fullWeight": fullWeight,
      "weightperOne": weightperOne,
      "packageSize": packageSize,
      "packageCount": packageCount,
    };
  }

  factory Attributes.fromJson(Map data) {
    return Attributes(
      packageCount: data["packageCount"] is int
          ? (data['packageCount'] as num).toInt()
          : null,
      weightperOne: data['weight'] is num
          ? (data['weight'] as num).toDouble()
          : null,
      fullWeight: data['fullWeight'] is num
          ? (data['fullWeight'] as num).toDouble()
          : null,

      packageSize: data['packageSize'] is num
          ? (data['packageSize'] as num).toInt()
          : null,
    );
  }
}
//------------------------ProductModel------------------------//

class ProductModel extends HiveObject {
  ProductModel({
    required this.price,
    required this.name,
    required this.count,
    required this.category,
    required this.categoryId,

    this.imagePath,

    required this.id,

    required this.attributes,
  });

  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final int count;

  @HiveField(3)
  final double price;

  @HiveField(4)
  final String category;

  @HiveField(5)
  final String? imagePath; // خزّن المسار كـ String

  @HiveField(6)
  final Attributes attributes;
  @HiveField(7)
  final String categoryId;

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "name": name,
      "category": category,
      "price": price,
      "count": count,
      "categoryId": categoryId,

      ...attributes.toJson(),
    };
  }

  // ------------------ copy ------------------ \\
  ProductModel copyWith({
    String? name,
    double? price,
    int? count,
    String? imagePath,
    Attributes? attributes,
    String? category,
    String? categoryId,
  }) {
    return ProductModel(
      id: id,
      name: name ?? this.name,
      price: price ?? this.price,
      count: count ?? this.count,
      imagePath: imagePath ?? this.imagePath,
      category: category ?? this.category,
      attributes: attributes ?? this.attributes,
      categoryId: this.categoryId,
    );
  }

  // ------------------ generic map update ------------------
  ProductModel copyWithMap(Map<String, dynamic> changes) {
    return copyWith(
      name: changes["name"] ?? name,
      categoryId: changes["categoryId"] ?? categoryId,
      price: changes["price"] ?? price,
      count: changes["count"] ?? count,
      imagePath: changes["imagePath"] ?? imagePath,
      attributes: attributes.copyWith(
        fullWeight: changes["fullWeight"] ?? attributes.fullWeight,
        weight: changes["weight"] ?? attributes.weightperOne,
      ),
    );
  }

  // ------------------ sell ------------------
  ProductModel copyWithSellMap(Map<String, dynamic> changes) {
    final double soldWeight = (changes["weight"] is num)
        ? (changes["weight"] as num).toDouble()
        : 0.0;

    final int soldCount = (changes["count"] is num)
        ? (changes["count"] as num).toInt()
        : 0;

    final double currentFullWeight = attributes.fullWeight ?? 0.0;
    final int currentCount = count;

    final double newFullWeight = (currentFullWeight - soldWeight).clamp(
      0.0,
      currentFullWeight,
    );

    final int newCount = (currentCount - soldCount) < 0
        ? 0
        : currentCount - soldCount;

    return copyWith(
      count: newCount,
      attributes: attributes.copyWith(fullWeight: newFullWeight),
    );
  }

  // ------------------ upload ------------------
  ProductModel copyWithUploadMap(Map<String, dynamic> changes) {
    int newCount = count;
    Attributes newAttributes = attributes;

    // 🟡 count update (add to old)
    if (changes.containsKey("count")) {
      final added = int.tryParse(changes["count"]?.toString() ?? "0") ?? 0;
      newCount += added;
    }

    // 🟤 fullWeight update (add to old)
    if (changes.containsKey("fullWeight")) {
      final addedWeight =
          double.tryParse(changes["fullWeight"]?.toString() ?? "0") ?? 0;

      newAttributes = attributes.copyWith(
        fullWeight: (attributes.fullWeight ?? 0) + addedWeight,
      );
    }

    return copyWith(count: newCount, attributes: newAttributes);
  }
}

// ------------------ Hive Adapters ------------------
class AttributesAdapter extends TypeAdapter<Attributes> {
  @override
  final int typeId = 0;

  @override
  Attributes read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Attributes(
      weightperOne: fields[1] as double?,
      fullWeight: fields[2] as double?,
      packageCount: fields[3] as int?,
      packageSize: fields[4] as int?,
    );
  }

  @override
  void write(BinaryWriter writer, Attributes obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(null)
      ..writeByte(1)
      ..write(obj.weightperOne)
      ..writeByte(2)
      ..write(obj.fullWeight)
      ..writeByte(3)
      ..write(obj.packageCount)
      ..writeByte(4)
      ..write(obj.packageSize);
  }
}

class ProductModelAdapter extends TypeAdapter<ProductModel> {
  @override
  final int typeId = 1;

  @override
  ProductModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ProductModel(
      id: fields[0] as String,
      name: fields[1] as String,
      count: fields[2] as int,
      price: fields[3] as double,
      category: fields[4] as String,
      imagePath: fields[5] as String?,
      attributes: (fields[6] as Attributes?) ?? Attributes(),
      categoryId: fields[7] as String,
    );
  }

  @override
  void write(BinaryWriter writer, ProductModel obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.count)
      ..writeByte(3)
      ..write(obj.price)
      ..writeByte(4)
      ..write(obj.category)
      ..writeByte(5)
      ..write(obj.imagePath)
      ..writeByte(6)
      ..write(obj.attributes)
      ..writeByte(7)
      ..write(obj.categoryId);
  }
}
