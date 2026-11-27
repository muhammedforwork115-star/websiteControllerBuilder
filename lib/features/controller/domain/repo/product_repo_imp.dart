import 'package:flutter/foundation.dart';

import 'package:dartz/dartz.dart';
import 'package:website_controller/features/controller/presentation/data/model/web_category_model.dart';
import 'package:website_controller/features/controller/presentation/data/model/web_product_model.dart';
import 'package:website_controller/features/controller/presentation/data/services/image_compress.dart';
import 'package:website_controller/features/controller/presentation/data/services/img_picker.dart';
import 'package:website_controller/features/controller/presentation/data/services/supabase_services.dart';
import 'package:website_controller/core/failure/failure.dart';
import 'package:website_controller/features/controller/domain/repo/product_repo.dart';
import 'package:image_picker/image_picker.dart';

class ProductRepoImp implements WebProductRepository {
  const ProductRepoImp({
    required this._supabaseServices,
    required this._imagePickerServices,
    required this._imageCompressionService,
  });

  final SupabaseServices _supabaseServices;
  final ImagePickerServices _imagePickerServices;
  final ImageCompressionService _imageCompressionService;

  // ============================================================
  // COMPRESS ONE IMAGE
  // ============================================================

  Future<XFile?> _compressImage(XFile image) async {
    final Uint8List originalBytes = await image.readAsBytes();

    if (originalBytes.isEmpty) {
      debugPrint(
        '[Compress] ERROR: original bytes are empty for ${image.name}',
      );
      return null;
    }

    final originalKB = originalBytes.length / 1024;

    debugPrint(
      '[Compress] Original: ${originalKB.toStringAsFixed(1)} KB  name=${image.name}  mimeType=${image.mimeType}',
    );

    final Uint8List? compressedBytes = await _imageCompressionService
        .compressToTargetSize(originalBytes);

    if (compressedBytes == null || compressedBytes.isEmpty) {
      debugPrint(
        '[Compress] ERROR: compression returned null/empty — uploading original',
      );
      // Fall back to original rather than dropping the image entirely.
      return XFile.fromData(
        originalBytes,
        name: '${DateTime.now().microsecondsSinceEpoch}.webp',
        mimeType: 'image/webp',
      );
    }

    final compressedKB = compressedBytes.length / 1024;
    final reduction = ((1 - compressedKB / originalKB) * 100);

    debugPrint(
      '[Compress] ${originalKB.toStringAsFixed(1)} KB'
      ' → ${compressedKB.toStringAsFixed(1)} KB'
      ' (${reduction.toStringAsFixed(0)}% reduction)',
    );

    return XFile.fromData(
      compressedBytes,
      name: '${DateTime.now().microsecondsSinceEpoch}.webp',
      mimeType: 'image/webp',
    );
  }

  // ============================================================
  // COMPRESS MULTIPLE IMAGES
  // ============================================================

  Future<List<XFile>> _compressImages(List<XFile> images) async {
    final List<XFile> compressedImages = [];

    for (final image in images) {
      final XFile? compressed = await _compressImage(image);

      if (compressed != null) {
        compressedImages.add(compressed);
      }
    }

    return compressedImages;
  }

  // ============================================================
  // CREATE PRODUCT BUCKET + UPLOAD IMAGES
  // ============================================================

  Future<Either<Failure, List<String>>> createBucketAndUploadImages(
    String productName,
    String productId,
  ) async {
    final List<XFile> images = await _imagePickerServices.pickImages();

    if (images.isEmpty) {
      return Left(Failure(errMessage: 'No images selected'));
    }

    final List<XFile> compressedImages = await _compressImages(images);

    if (compressedImages.isEmpty) {
      return Left(Failure(errMessage: 'Failed to compress images'));
    }

    return _supabaseServices.uploadProductImages(
      compressedImages,
      productName,
      productId,
    );
  }

  // ============================================================
  // INSERT CATEGORY
  // ============================================================

  @override
  Future<Either<Failure, void>> insertCategory({
    required WebCategoryModel product,
  }) {
    return _supabaseServices.insertCategory(product.toJson());
  }

  // ============================================================
  // INSERT PRODUCT
  // ============================================================

  @override
  Future<Either<Failure, void>> insertProduct({
    required WebProductModel product,
  }) {
    return _supabaseServices.insertProduct(product.toJson());
  }

  // ============================================================
  // CATEGORIES STREAM
  // ============================================================

  @override
  Stream<Either<Failure, List<WebCategoryModel>>> fetchCategories() {
    return _supabaseServices.getCategories();
  }

  // ============================================================
  // PRODUCTS STREAM
  // ============================================================

  @override
  Stream<Either<Failure, List<WebProductModel>>> getProductsByCategory(
    String categoryId,
  ) {
    return _supabaseServices.getProductsByCategory(categoryId);
  }

  // ============================================================
  // UPLOAD CATEGORY IMAGE
  // ============================================================

  @override
  Future<Either<Failure, String>> uploadCategoryImage() async {
    final XFile? image = await _imagePickerServices.pickImage();

    if (image == null) {
      return Left(Failure(errMessage: 'No image selected'));
    }

    final XFile? compressedImage = await _compressImage(image);

    if (compressedImage == null) {
      return Left(Failure(errMessage: 'Failed to compress image'));
    }

    return _supabaseServices.uploadCategoryImage(compressedImage);
  }

  // ============================================================
  // UPLOAD ONE PRODUCT IMAGE
  // ============================================================

  @override
  Future<Either<Failure, String>> uploadProductImage(
    String productId,
    String productName,
  ) async {
    final XFile? image = await _imagePickerServices.pickImage();

    if (image == null) {
      return Left(Failure(errMessage: 'No image selected'));
    }

    final XFile? compressedImage = await _compressImage(image);

    if (compressedImage == null) {
      return Left(Failure(errMessage: 'Failed to compress image'));
    }

    return _supabaseServices.uploadProductImage(
      compressedImage,
      productName,
      productId,
    );
  }

  // ============================================================
  // UPLOAD MULTIPLE PRODUCT IMAGES
  // ============================================================

  @override
  Future<Either<Failure, List<String>>> uploadProductImages(
    String productId,
    String productName,
  ) async {
    final List<XFile> images = await _imagePickerServices.pickImages();

    if (images.isEmpty) {
      return Left(Failure(errMessage: 'No images selected'));
    }

    final List<XFile> compressedImages = await _compressImages(images);

    if (compressedImages.isEmpty) {
      return Left(Failure(errMessage: 'Failed to compress images'));
    }

    return _supabaseServices.uploadProductImages(
      compressedImages,
      productName,
      productId,
    );
  }

  // ============================================================
  // ADD MORE PRODUCT IMAGES
  // ============================================================

  @override
  Future<Either<Failure, List<String>>> addProductImages(
    String productId,
    String productName,
  ) async {
    final List<XFile> images = await _imagePickerServices.pickImages();

    if (images.isEmpty) {
      return Left(Failure(errMessage: 'No images selected'));
    }

    final List<XFile> compressedImages = await _compressImages(images);

    if (compressedImages.isEmpty) {
      return Left(Failure(errMessage: 'Failed to compress images'));
    }

    return _supabaseServices.addProductImages(
      productId,
      productName,
      compressedImages,
    );
  }

  // ============================================================
  // DELETE CATEGORY
  // ============================================================

  @override
  Future<Either<Failure, List<WebCategoryModel>>> deleteCategoryAndProducts(
    String categoryId,
  ) {
    return _supabaseServices.deleteCategoryAndProducts(categoryId);
  }

  // ============================================================
  // DELETE PRODUCT IMAGES
  // ============================================================

  @override
  Future<Either<Failure, List<String>>> deleteImages({
    required List<String> imageUrls,
    required String productId,
    required String productName,
  }) {
    return _supabaseServices.deleteImages(imageUrls, productId, productName);
  }

  // ============================================================
  // SET MAIN PRODUCT IMAGE
  // ============================================================

  @override
  Future<Either<Failure, WebProductModel>> updateProductImageUrl({
    required String productId,
    required String imageUrl,
  }) {
    return _supabaseServices.updateProductImageUrl(
      productId: productId,
      imageUrl: imageUrl,
    );
  }

  // ============================================================
  // DELETE PRODUCT
  // ============================================================

  Future<Either<Failure, WebProductModel>> deleteProduct(String productId) {
    return _supabaseServices.deleteProduct(productId);
  }

  // ============================================================
  // MIGRATE ALL PRODUCT IMAGES
  // ============================================================

  Future<Either<Failure, int>> migrateAllProductImages() {
    return _supabaseServices.migrateAllProductImages();
  }

  // ============================================================
  // MIGRATE ONE PRODUCT
  // ============================================================

  Future<Either<Failure, List<String>>> migrateProductImages(String productId) {
    return _supabaseServices.migrateProductImages(productId);
  }

  @override
  Future<Either<Failure, WebProductModel>> updateProduct(
    WebProductModel product,
  ) {
    return _supabaseServices.updateProduct(product);
  }
}
