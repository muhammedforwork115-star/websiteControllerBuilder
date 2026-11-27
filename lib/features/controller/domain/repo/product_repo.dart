import 'package:dartz/dartz.dart';
import 'package:website_controller/features/controller/presentation/data/model/web_category_model.dart';
import 'package:website_controller/features/controller/presentation/data/model/web_product_model.dart';
import 'package:website_controller/core/failure/failure.dart';

abstract class WebProductRepository {
  Future<Either<Failure, void>> insertCategory({
    required WebCategoryModel product,
  });

  Future<Either<Failure, void>> insertProduct({
    required WebProductModel product,
  });

  Stream<Either<Failure, List<WebCategoryModel>>> fetchCategories();

  Stream<Either<Failure, List<WebProductModel>>> getProductsByCategory(
    String categoryId,
  );

  Future<Either<Failure, String>> uploadCategoryImage();

  Future<Either<Failure, String>> uploadProductImage(
    String productId,
    String productName,
  );

  Future<Either<Failure, List<String>>> uploadProductImages(
    String productId,
    String productName,
  );

  Future<Either<Failure, List<String>>> addProductImages(
    String productId,
    String productName,
  );

  Future<Either<Failure, List<WebCategoryModel>>> deleteCategoryAndProducts(
    String categoryId,
  );

  Future<Either<Failure, List<String>>> deleteImages({
    required List<String> imageUrls,
    required String productId,
    required String productName,
  });

  Future<Either<Failure, WebProductModel>> updateProductImageUrl({
    required String productId,
    required String imageUrl,
  });
  Future<Either<Failure, WebProductModel>> updateProduct(
    WebProductModel product,
  );
}
