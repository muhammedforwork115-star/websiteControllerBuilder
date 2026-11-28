class WebCategoryModel {
  WebCategoryModel({
    required this.categoryId,
    required this.categoryName,
    required this.imgURl,
  });

  final String imgURl;
  final String categoryId;
  final String categoryName;

  factory WebCategoryModel.fromJson(Map<String, dynamic> data) {
    return WebCategoryModel(
      imgURl: _fixImgUrl((data["imgURL"] ?? "").toString()),
      categoryId: (data["category_id"] ?? "").toString(),
      categoryName: (data["category_name"] ?? "").toString(),
    );
  }

  /// Supabase public URLs sometimes get doubled bucket name in path.
  /// e.g. .../products_imgs/products_imgs/file.jpg -> .../products_imgs/file.jpg
  static String _fixImgUrl(String url) {
    return url.replaceAll('products_imgs/products_imgs/', 'products_imgs/');
  }

  Map<String, dynamic> toJson() {
    return {
      "category_id": categoryId,
      "category_name": categoryName,
      "imgURL": imgURl,
    };
  }
}
