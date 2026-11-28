import 'package:dartz/dartz.dart';
import 'package:website_controller/core/failure/failure.dart';
import 'package:website_controller/features/controller/domain/repo/product_repo_imp.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:website_controller/features/controller/presentation/data/model/web_product_model.dart';
import 'package:website_controller/features/controller/presentation/view_model/website_product_cubit/website_product_cubit.dart';

class WebsiteProductCubit extends Cubit<WebsiteProductState> {
  WebsiteProductCubit(this._productRepoImp) : super(WebsiteProductInitial());

  final ProductRepoImp _productRepoImp;

  String? _selectedCategoryId;
  int _fetchGeneration = 0;

  Future<void> _refreshProducts() async {
    final categoryId = _selectedCategoryId;
    if (categoryId != null) {
      await fetchProducts(categoryId);
    }
  }

  Future<void> _emitResultAndRefresh<T>(
    Either<Failure, T> result,
    void Function(T value) onSuccess,
  ) async {
    await result.fold<Future<void>>(
      (failure) async {
        if (!isClosed) {
          emit(WebsiteProductFailure(failure: failure));
        }
      },
      (value) async {
        if (isClosed) return;
        onSuccess(value);
        await _refreshProducts();
      },
    );
  }

  // ============================================================
  // INSERT PRODUCT
  // ============================================================

  Future<void> insert(WebProductModel product) async {
    emit(WebsiteProductLoading());

    final result = await _productRepoImp.insertProduct(product: product);

    await _emitResultAndRefresh(result, (_) => emit(WebsiteProductInserted()));
  }

  // ============================================================
  // CREATE BUCKET + UPLOAD PRODUCT IMAGES
  // ============================================================

  Future<void> createBucketAndUploadImages({
    required String productName,
    required String productId,
  }) async {
    emit(WebsiteProductLoading());

    final result = await _productRepoImp.createBucketAndUploadImages(
      productName,
      productId,
    );

    result.fold(
      (failure) {
        emit(WebsiteProductFailure(failure: failure));
      },
      (imageUrls) {
        emit(WebsiteProductImagesUploaded(imageUrls));
      },
    );
  }

  // ============================================================
  // FETCH PRODUCTS
  // ============================================================

  Future<void> fetchProducts(String categoryId) async {
    _selectedCategoryId = categoryId;
    final generation = ++_fetchGeneration;
    emit(WebsiteProductLoading());

    final result = await _productRepoImp.getProductsByCategory(categoryId);
    if (isClosed || generation != _fetchGeneration) return;

    result.fold(
      (failure) => emit(WebsiteProductFailure(failure: failure)),
      (products) => emit(WebsiteProductLoadState(products: products)),
    );
  }

  // ============================================================
  // UPLOAD ONE PRODUCT IMAGE
  // ============================================================

  Future<void> uploadProductImage({
    required String productId,
    required String productName,
  }) async {
    emit(WebsiteProductLoading());

    final result = await _productRepoImp.uploadProductImage(
      productId,
      productName,
    );

    result.fold(
      (failure) {
        emit(WebsiteProductFailure(failure: failure));
      },
      (imageUrl) {
        emit(WebsiteProductImageUploaded(imageUrl));
      },
    );
  }

  // ============================================================
  // UPLOAD MULTIPLE PRODUCT IMAGES
  // ============================================================

  Future<void> uploadProductImages({
    required String productId,
    required String productName,
  }) async {
    emit(WebsiteProductLoading());

    final result = await _productRepoImp.uploadProductImages(
      productId,
      productName,
    );

    result.fold(
      (failure) {
        emit(WebsiteProductFailure(failure: failure));
      },
      (imageUrls) {
        emit(WebsiteProductImagesUploaded(imageUrls));
      },
    );
  }

  // ============================================================
  // ADD MORE PRODUCT IMAGES
  // ============================================================

  Future<void> addProductImages(String productId, String productName) async {
    emit(WebsiteProductLoading());

    final result = await _productRepoImp.addProductImages(
      productId,
      productName,
    );

    await _emitResultAndRefresh(
      result,
      (imageUrls) => emit(WebsiteProductImagesAdded(imageUrls)),
    );
  }

  // ============================================================
  // DELETE SELECTED IMAGES
  // ============================================================

  Future<void> deleteImages(
    List<String> imageUrls,
    String productId,
    String productName,
  ) async {
    if (imageUrls.isEmpty) {
      return;
    }

    emit(WebsiteProductLoading());

    final result = await _productRepoImp.deleteImages(
      imageUrls: imageUrls,
      productId: productId,
      productName: productName,
    );

    await _emitResultAndRefresh(
      result,
      (remainingImages) => emit(WebsiteProductImagesDeleted(remainingImages)),
    );
  }

  // ============================================================
  // UPDATE MAIN PRODUCT IMAGE
  // ============================================================

  Future<void> updateProductImageUrl({
    required String productId,
    required String imageUrl,
  }) async {
    emit(WebsiteProductLoading());

    final result = await _productRepoImp.updateProductImageUrl(
      productId: productId,
      imageUrl: imageUrl,
    );

    await _emitResultAndRefresh(
      result,
      (product) => emit(WebsiteProductImageUpdated(product)),
    );
  }

  // ============================================================
  // MIGRATE ALL PRODUCT IMAGES
  // ============================================================

  Future<void> migrateAllProductImages() async {
    emit(WebsiteProductLoading());

    final result = await _productRepoImp.migrateAllProductImages();

    await _emitResultAndRefresh(
      result,
      (count) => emit(WebsiteProductMigrationCompleted(count)),
    );
  }

  // ============================================================
  // MIGRATE ONE PRODUCT
  // ============================================================

  Future<void> migrateProductImages(String productId) async {
    emit(WebsiteProductLoading());

    final result = await _productRepoImp.migrateProductImages(productId);

    await _emitResultAndRefresh(
      result,
      (images) => emit(WebsiteProductMigrationProductCompleted(images)),
    );
  }
  // ============================================================
  // UPDATE PRODUCT
  // ============================================================

  Future<void> updateProduct(WebProductModel product) async {
    emit(WebsiteProductLoading());

    final result = await _productRepoImp.updateProduct(product);

    await _emitResultAndRefresh(
      result,
      (updatedProduct) => emit(WebsiteProductUpdated(updatedProduct)),
    );
  }
  // ============================================================
  // DELETE PRODUCT
  // ============================================================

  Future<void> deleteProduct(String productId) async {
    emit(WebsiteProductLoading());

    final result = await _productRepoImp.deleteProduct(productId);

    await _emitResultAndRefresh(
      result,
      (product) => emit(WebsiteProductDeleted(product)),
    );
  }
}
