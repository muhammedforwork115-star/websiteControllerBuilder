import 'package:hive/hive.dart';

class SoldProductModel {
  final String productId;
  final int soldCount;
  final double? soldWeight;

  SoldProductModel({
    required this.productId,
    required this.soldCount,
    this.soldWeight,
  });
  Map<String, dynamic> toJson() {
    return {
      "productId": productId,
      "soldCount": soldCount,
      "soldWeight": soldWeight,
    };
  }
}

class SoldProductModelAdapter extends TypeAdapter<SoldProductModel> {
  @override
  final int typeId = 2;

  @override
  SoldProductModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return SoldProductModel(
      productId: fields[0] as String,
      soldCount: fields[1] as int,
    );
  }

  @override
  void write(BinaryWriter writer, SoldProductModel obj) {
    writer
      ..writeByte(2)
      ..writeByte(0)
      ..write(obj.productId)
      ..writeByte(1)
      ..write(obj.soldCount);
  }
}
