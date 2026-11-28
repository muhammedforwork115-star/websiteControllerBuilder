import 'package:website_controller/core/model/product_model.dart';
import 'package:website_controller/core/services/hive_services.dart';

class ProductServices {
  final List<ProductModel> _productList = [];
  final HiveServices hiveServices = HiveServices();

  List<ProductModel> get productList => List.unmodifiable(_productList);

  ProductServices() {
    _loadFromHive();
  }

  // ---------------- INIT LOAD ----------------
  void _loadFromHive() {
    final loaded = hiveServices.getProducts();
    _productList
      ..clear()
      ..addAll(loaded);
  }

  // ---------------- CREATE ----------------
  void createProduct(ProductModel product) {
    _productList.add(product);
    hiveServices.addProduct(product);
  }

  // ---------------- READ ----------------
  List<ProductModel> getProducts() {
    final loaded = hiveServices.getProducts();
    _productList
      ..clear()
      ..addAll(loaded);
    return loaded;
  }

  // ---------------- UPDATE GENERAL ----------------
  void editProduct({
    required int index,
    required Map<String, dynamic> changes,
  }) {
    if (!_isValidIndex(index)) return;

    final current = _productList[index];
    final updated = current.copyWithMap(changes);

    _productList[index] = updated;
    hiveServices.updateProduct(updated);
  }

  // ---------------- SELL (FIXED COUNT LOGIC) ----------------
  void sellProductByCount({
    required int index,
    required Map<String, dynamic> changes,
  }) {
    if (!_isValidIndex(index)) return;

    final current = _productList[index];

    final soldCount = (changes["count"] as int?) ?? 0;
    final soldWeight = (changes["fullWeight"] as num?)?.toDouble() ?? 0;

    final updated = current.copyWith(
      count: (current.count - soldCount).clamp(0, current.count),
      attributes: current.attributes.copyWith(
        fullWeight: ((current.attributes.fullWeight ?? 0) - soldWeight).clamp(
          0.0,
          current.attributes.fullWeight ?? 0,
        ),
      ),
    );

    _productList[index] = updated;
    hiveServices.updateProduct(updated);
  }

  // ---------------- IMPORT (ADD STOCK) ----------------
  void importProduct({
    required int index,
    required Map<String, dynamic> changes,
  }) {
    if (!_isValidIndex(index)) return;

    final current = _productList[index];

    final addedCount = (changes["count"] as int?) ?? 0;
    final addedWeight = (changes["fullWeight"] as num?)?.toDouble() ?? 0;

    final updated = current.copyWith(
      count: current.count + addedCount,
      attributes: current.attributes.copyWith(
        fullWeight: (current.attributes.fullWeight ?? 0) + addedWeight,
      ),
    );

    _productList[index] = updated;
    hiveServices.updateProduct(updated);
  }

  // ---------------- DELETE ----------------
  void deleteProduct(int index) {
    if (!_isValidIndex(index)) return;

    final removed = _productList.removeAt(index);
    hiveServices.deleteProduct(removed.id);
  }

  void deleteCategoryProducts(String categoryId) {
    final removed = _productList
        .where((e) => e.categoryId == categoryId)
        .toList();

    final removedId = removed.map((e) => e.id).toList();
    _productList.removeWhere((e) => e.categoryId == categoryId);

    hiveServices.deleteCategoryProduct(removedId);
  }

  // ---------------- VALIDATION ----------------
  bool _isValidIndex(int index) {
    return index >= 0 && index < _productList.length;
  }
}
