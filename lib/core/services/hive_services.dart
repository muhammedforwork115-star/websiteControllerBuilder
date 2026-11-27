import 'package:hive_flutter/hive_flutter.dart';
import 'package:website_controller/core/model/customer_model.dart';
import 'package:website_controller/core/model/product_model.dart';

class HiveServices {
  static const String productBoxName = 'products';
  static const String customerBoxName = 'customers';
  static const String categoryBoxName = 'categories';
  static const int _operationsBeforeCompact = 100;
  static final Map<String, int> _boxOperationCounts = <String, int>{};

  Box<ProductModel> get _productBox => Hive.box<ProductModel>(productBoxName);
  Box<CustomersModel> get _customerBox =>
      Hive.box<CustomersModel>(customerBoxName);
  Box<dynamic> get _categoryBox => Hive.box(categoryBoxName);

  List<ProductModel> getProducts() => _productBox.values.toList();

  static Future<void> hiveInitial() async {
    await Hive.initFlutter();

    Hive.registerAdapter(AttributesAdapter());
    Hive.registerAdapter(ProductModelAdapter());

    await Hive.openBox('settings');
    await Hive.openBox('lang');
  }

  Future<void> addProduct(ProductModel product) async {
    await _productBox.add(product);
    await _compactIfNeeded(_productBox, productBoxName);
  }

  Future<void> updateProduct(ProductModel product) async {
    final key = _findProductKey(product.id);
    if (key != null) {
      await _productBox.put(key, product);
      await _compactIfNeeded(_productBox, productBoxName);
    }
  }

  Future<void> deleteProduct(String id) async {
    final key = _findProductKey(id);
    if (key != null) {
      await _productBox.delete(key);
      await _compactIfNeeded(_productBox, productBoxName);
    }
  }

  Future<void> deleteCategoryProduct(List<Object?> idList) async {
    for (final id in idList) {
      final key = _findProductKey(id.toString());
      if (key != null) {
        await _productBox.delete(key);
      }
    }
    await _compactIfNeeded(_productBox, productBoxName);
  }

  List<CustomersModel> getCustomers() => _customerBox.values.toList();

  Future<void> addCustomer(CustomersModel customer) async {
    await _customerBox.add(customer);
    await _compactIfNeeded(_customerBox, customerBoxName);
  }

  Future<void> updateCustomer(CustomersModel customer) async {
    final key = _findCustomerKey(customer.id);
    if (key != null) {
      await _customerBox.put(key, customer);
      await _compactIfNeeded(_customerBox, customerBoxName);
    }
  }

  Future<void> deleteCustomer(String id) async {
    final key = _findCustomerKey(id);
    if (key != null) {
      await _customerBox.delete(key);
      await _compactIfNeeded(_customerBox, customerBoxName);
    }
  }

  List<dynamic> getCategories() => _categoryBox.values.toList();

  Future<void> addCategory(dynamic category) async {
    await _categoryBox.add(category);
    await _compactIfNeeded(_categoryBox, categoryBoxName);
  }

  Future<void> updateCategory(dynamic category) async {
    final key = _findCategoryKey(category.id);
    if (key != null) {
      await _categoryBox.put(key, category);
      await _compactIfNeeded(_categoryBox, categoryBoxName);
    }
  }

  Future<void> deleteCategory(String id) async {
    final key = _findCategoryKey(id);
    if (key != null) {
      await _categoryBox.delete(key);
      await _compactIfNeeded(_categoryBox, categoryBoxName);
    }
  }

  dynamic _findCategoryKey(String id) {
    for (final key in _categoryBox.keys) {
      final item = _categoryBox.get(key);
      if (item is Map && item['id'] == id) {
        return key;
      }
      if (item?.id == id) {
        return key;
      }
    }
    return null;
  }

  dynamic _findProductKey(String id) {
    for (final key in _productBox.keys) {
      final item = _productBox.get(key);
      if (item?.id == id) {
        return key;
      }
    }
    return null;
  }

  dynamic _findCustomerKey(String id) {
    for (final key in _customerBox.keys) {
      final item = _customerBox.get(key);
      if (item?.id == id) {
        return key;
      }
    }
    return null;
  }

  Future<void> _compactIfNeeded(Box<dynamic> box, String boxName) async {
    final currentCount = (_boxOperationCounts[boxName] ?? 0) + 1;
    _boxOperationCounts[boxName] = currentCount;

    if (currentCount >= _operationsBeforeCompact) {
      await box.compact();
      _boxOperationCounts[boxName] = 0;
    }
  }
}
