import 'package:hive/hive.dart';
import 'package:website_controller/core/model/sold_product_model.dart';

class CustomersModel {
  CustomersModel({
    required this.id,
    required this.customerName,
    required this.soldProducts,
    required this.dateTime,
    this.phoneNumber,
  });

  final String id;
  final String customerName;
  final List<SoldProductModel> soldProducts;
  final DateTime dateTime;

  final int? phoneNumber;

  CustomersModel copyWithMap(Map<String, dynamic> changes) {
    return CustomersModel(
      id: changes["id"] ?? id,
      customerName: changes["customerName"] ?? customerName,
      soldProducts: changes["products"] ?? soldProducts,
      dateTime: changes["dateTime"] ?? dateTime,
      phoneNumber: changes["phoneNumber"] ?? phoneNumber,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "customerName": customerName,
      "dateTime":
          "${dateTime.day}/${dateTime.month}/${dateTime.year}  ${dateTime.hour}:${dateTime.minute}",
      "soldProducts": soldProducts.map((e) => e.toJson()).toList().toString(),

      "phoneNumber": phoneNumber,
    };
  }
}

class CustomersModelAdapter extends TypeAdapter<CustomersModel> {
  @override
  final int typeId = 3;

  @override
  CustomersModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };

    return CustomersModel(
      id: fields[0] as String,
      customerName: fields[1] as String,
      soldProducts: (fields[2] as List).cast<SoldProductModel>(),
      dateTime: fields[3] as DateTime,
      phoneNumber: fields[4] as int?,
    );
  }

  @override
  void write(BinaryWriter writer, CustomersModel obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.customerName)
      ..writeByte(2)
      ..write(obj.soldProducts)
      ..writeByte(3)
      ..write(obj.dateTime)
      ..writeByte(4)
      ..write(obj.phoneNumber);
  }
}
