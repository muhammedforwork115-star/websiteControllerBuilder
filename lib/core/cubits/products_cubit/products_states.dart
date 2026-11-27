import 'package:website_controller/core/model/product_model.dart';

class ProductState {}

class ProductFilledState extends ProductState {
  List<ProductModel> productsModelList;

  ProductFilledState({required this.productsModelList});
}

class InitialState extends ProductState {}
