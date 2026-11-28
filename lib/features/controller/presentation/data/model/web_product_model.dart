class WebProductModel {
  const WebProductModel({
    required this.id,
    required this.productName,
    required this.categoryId,
    required this.imgURl,

    this.details,
    this.size,
    this.thickness,
    this.countPerOne,
    this.imagesList,
  });

  final String id;
  final String productName;
  final String categoryId;
  final String imgURl;

  final List<String>? imagesList;
  final String? details;
  final String? size;
  final String? thickness;
  final String? countPerOne;

  factory WebProductModel.fromJson(Map<String, dynamic> json) {
    return WebProductModel(
      id: (json['id'] ?? '').toString(),
      productName: (json['product_name'] ?? '').toString(),
      categoryId: (json['category_id'] ?? '').toString(),
      imgURl: (json['imgURL'] ?? '').toString(),
      imagesList: (json['imagesList'] as List?)
          ?.map((image) => image.toString())
          .toList(),
      details: json['details']?.toString(),
      size: json['size']?.toString(),
      thickness: json['thickness']?.toString(),
      countPerOne: json['countPerOne']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'product_name': productName,
      'category_id': categoryId,
      'imgURL': imgURl,
      'imagesList': imagesList ?? [],
      'details': details ?? '',
      'size': size ?? '',
      'thickness': thickness ?? '',
      'countPerOne': countPerOne ?? '',
    };
  }

  WebProductModel copyWith({
    String? id,
    String? productName,
    String? categoryId,
    String? imgURl,
    List<String>? imagesList,
    String? details,
    String? size,
    String? thickness,
    String? countPerOne,
  }) {
    return WebProductModel(
      id: id ?? this.id,
      productName: productName ?? this.productName,
      categoryId: categoryId ?? this.categoryId,
      imgURl: imgURl ?? this.imgURl,
      imagesList: imagesList ?? this.imagesList,
      details: details ?? this.details,
      size: size ?? this.size,
      thickness: thickness ?? this.thickness,
      countPerOne: countPerOne ?? this.countPerOne,
    );
  }

  @override
  String toString() {
    return 'WebProductModel(id: $id, productName: $productName)';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WebProductModel &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
