import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:website_controller/core/cubits/products_cubit/products_states.dart';
import 'package:website_controller/core/model/product_model.dart';
import 'package:website_controller/core/services/products_services.dart';

class ProductCubit extends Cubit<ProductState> {
  final ProductServices productServices = ProductServices();

  ProductCubit() : super(InitialState()) {
    if (productServices.getProducts().isNotEmpty) {
      emit(
        ProductFilledState(productsModelList: productServices.getProducts()),
      );
    } else {
      emit(InitialState());
    }
  }

  void refresh() {
    emit(ProductFilledState(productsModelList: productServices.getProducts()));
  }

  void createProduct(ProductModel product) {
    productServices.createProduct(product);
    refresh();
  }

  void editProduct({
    required int index,
    required Map<String, dynamic> changes,
  }) {
    productServices.editProduct(index: index, changes: changes);
    refresh();
  }

  void sellProduct({
    required int index,
    required Map<String, dynamic> changes,
  }) {
    productServices.sellProductByCount(index: index, changes: changes);
    refresh();
  }

  void updateProduct({
    required int index,
    required Map<String, dynamic> changes,
  }) {
    productServices.importProduct(index: index, changes: changes);
    refresh();
  }

  void deleteProduct(int index) {
    productServices.deleteProduct(index);
    refresh();
  }

  void deleteCategoryProducts(String categoryId) {
    productServices.deleteCategoryProducts(categoryId);
    refresh();
  }
}
