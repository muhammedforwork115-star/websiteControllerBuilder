part of 'website_product_cubit.dart';

sealed class WebsiteProductState {}

// ============================================================
// INITIAL
// ============================================================

final class WebsiteProductInitial extends WebsiteProductState {}

// ============================================================
// LOADING
// ============================================================

final class WebsiteProductLoading extends WebsiteProductState {}

// ============================================================
// FAILURE
// ============================================================

final class WebsiteProductFailure extends WebsiteProductState {
  final Failure failure;

  WebsiteProductFailure({required this.failure});
}
// ============================================================
// PRODUCT UPDATED
// ============================================================

final class WebsiteProductUpdated extends WebsiteProductState {
  final WebProductModel product;

  WebsiteProductUpdated(this.product);
}
// ============================================================
// PRODUCT DELETED
// ============================================================

final class WebsiteProductDeleted extends WebsiteProductState {
  final WebProductModel product;

  WebsiteProductDeleted(this.product);
}
// ============================================================
// PRODUCTS LOADED
// ============================================================

final class WebsiteProductLoadState extends WebsiteProductState {
  final List<WebProductModel> products;

  WebsiteProductLoadState({required this.products});
}

// ============================================================
// PRODUCT INSERTED
// ============================================================

final class WebsiteProductInserted extends WebsiteProductState {}

// ============================================================
// MAIN IMAGE UPDATED
// ============================================================

final class WebsiteProductImageUpdated extends WebsiteProductState {
  final WebProductModel product;

  WebsiteProductImageUpdated(this.product);
}

// ============================================================
// SINGLE IMAGE UPLOADED
// ============================================================

final class WebsiteProductImageUploaded extends WebsiteProductState {
  final String imagePath;

  WebsiteProductImageUploaded(this.imagePath);
}

// ============================================================
// MULTIPLE IMAGES UPLOADED
// ============================================================

final class WebsiteProductImagesUploaded extends WebsiteProductState {
  final List<String> imagePaths;

  WebsiteProductImagesUploaded(this.imagePaths);
}

// ============================================================
// IMAGES ADDED
// ============================================================

final class WebsiteProductImagesAdded extends WebsiteProductState {
  final List<String> imagePaths;

  WebsiteProductImagesAdded(this.imagePaths);
}

// ============================================================
// IMAGES DELETED
// ============================================================

final class WebsiteProductImagesDeleted extends WebsiteProductState {
  // Remaining image URLs after deletion
  final List<String> imagePaths;

  WebsiteProductImagesDeleted(this.imagePaths);
}

// ============================================================
// MIGRATION
// ============================================================

final class WebsiteProductMigrationCompleted extends WebsiteProductState {
  final int count;

  WebsiteProductMigrationCompleted(this.count);
}

final class WebsiteProductMigrationProductCompleted
    extends WebsiteProductState {
  final List<String> images;

  WebsiteProductMigrationProductCompleted(this.images);
}
