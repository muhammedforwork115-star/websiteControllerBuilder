import 'package:flutter/foundation.dart';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:website_controller/core/helper_constants.dart';
import 'package:website_controller/features/controller/presentation/data/model/web_category_model.dart';
import 'package:website_controller/features/controller/presentation/data/model/web_product_model.dart';
import 'package:website_controller/core/failure/failure.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

class SupabaseServices {
  SupabaseClient get _supabase => Supabase.instance.client;

  final Dio _dio = Dio();
  static Future<void> supabaseIntial() async {
    await Supabase.initialize(
      url: HelperConstants.supabaseUrl,
      publishableKey: HelperConstants.supabaseKey,
    );
  }
  // ============================================================
  // INSERT
  // ============================================================

  Future<Either<Failure, void>> insertProduct(Map<String, dynamic> json) async {
    try {
      await _supabase.from('products').insert(json);

      return const Right(null);
    } on PostgrestException catch (e) {
      return Left(SupabaseFailure.fromPostgrest(e));
    } catch (e) {
      return Left(Failure(errMessage: e.toString()));
    }
  }

  Future<Either<Failure, void>> insertCategory(
    Map<String, dynamic> json,
  ) async {
    try {
      await _supabase.from('categories').insert(json);

      return const Right(null);
    } on PostgrestException catch (e) {
      return Left(SupabaseFailure.fromPostgrest(e));
    } catch (e) {
      return Left(Failure(errMessage: e.toString()));
    }
  }

  // ============================================================
  // CATEGORIES STREAM
  // ============================================================

  Stream<Either<Failure, List<WebCategoryModel>>> getCategories() async* {
    try {
      await for (final rows
          in _supabase.from('categories').stream(primaryKey: ['category_id'])) {
        yield Right(rows.map((e) => WebCategoryModel.fromJson(e)).toList());
      }
    } catch (e) {
      yield Left(Failure(errMessage: e.toString()));
    }
  }

  // ============================================================
  // PRODUCTS STREAM
  // ============================================================

  Stream<Either<Failure, List<WebProductModel>>> getProductsByCategory(
    String categoryId,
  ) async* {
    try {
      await for (final rows
          in _supabase
              .from('products')
              .stream(primaryKey: ['id'])
              .eq('category_id', categoryId)) {
        yield Right(rows.map((e) => WebProductModel.fromJson(e)).toList());
      }
    } catch (e) {
      yield Left(Failure(errMessage: e.toString()));
    }
  }

  // ============================================================
  // CATEGORY IMAGE
  // ============================================================

  Future<Either<Failure, String>> uploadCategoryImage(XFile image) async {
    final fileName = '${const Uuid().v4()}.webp';

    try {
      final bytes = await image.readAsBytes();

      if (bytes.isEmpty) {
        return Left(Failure(errMessage: 'Image is empty'));
      }

      await _supabase.storage
          .from('category_images')
          .uploadBinary(
            fileName,
            bytes,
            fileOptions: const FileOptions(
              contentType: 'image/webp',
              upsert: false,
            ),
          );

      final publicUrl = _supabase.storage
          .from('category_images')
          .getPublicUrl(fileName);

      return Right(publicUrl);
    } on StorageException catch (e) {
      return Left(Failure(errMessage: e.message));
    } catch (e) {
      return Left(Failure(errMessage: e.toString()));
    }
  }

  // ============================================================
  // CREATE / GET PRODUCT BUCKET
  // ============================================================

  Future<Either<Failure, String>> _createProductBucket(
    String productName,
    String productId,
  ) async {
    final bucketName = 'product-$productId';

    try {
      await _supabase.storage.createBucket(
        bucketName,
        const BucketOptions(public: true),
      );
    } on StorageException catch (e) {
      final message = e.message.toLowerCase();

      if (message.contains('already exists') ||
          message.contains('duplicate') ||
          message.contains('already_created')) {
      } else {
        return Left(Failure(errMessage: e.message));
      }
    }

    return Right(bucketName);
  }

  // ============================================================
  // UPLOAD ONE PRODUCT IMAGE
  // ============================================================

  Future<Either<Failure, String>> uploadProductImage(
    XFile image,
    String productName,
    String productId,
  ) async {
    try {
      final bucketResult = await _createProductBucket(productName, productId);

      final bucket = bucketResult.fold(
        (failure) => throw Exception(failure.errMessage),
        (value) => value,
      );

      final bytes = await image.readAsBytes();

      if (bytes.isEmpty) {
        return Left(Failure(errMessage: 'Image is empty'));
      }

      final slug = _slugify(productName);

      final safeSlug = slug.isEmpty ? 'product-$productId' : slug;

      final fileName = '$safeSlug-${const Uuid().v4()}.webp';

      await _supabase.storage
          .from(bucket)
          .uploadBinary(
            fileName,
            bytes,
            fileOptions: const FileOptions(
              contentType: 'image/webp',
              upsert: false,
            ),
          );

      final publicUrl = _supabase.storage.from(bucket).getPublicUrl(fileName);

      return Right(publicUrl);
    } on StorageException catch (e) {
      return Left(Failure(errMessage: e.message));
    } catch (e) {
      return Left(Failure(errMessage: e.toString()));
    }
  }

  // ============================================================
  // UPLOAD MULTIPLE PRODUCT IMAGES
  // ============================================================

  Future<Either<Failure, List<String>>> uploadProductImages(
    List<XFile> images,
    String productName,
    String productId,
  ) async {
    try {
      if (images.isEmpty) {
        return const Right([]);
      }

      final bucketResult = await _createProductBucket(productName, productId);

      final bucketName = bucketResult.fold(
        (failure) => throw Exception(failure.errMessage),
        (bucket) => bucket,
      );

      final slug = _slugify(productName);

      final safeSlug = slug.isEmpty ? 'product-$productId' : slug;

      final List<String> publicUrls = [];

      for (int i = 0; i < images.length; i++) {
        final image = images[i];

        final bytes = await image.readAsBytes();

        if (bytes.isEmpty) {
          return Left(Failure(errMessage: 'Image ${i + 1} is empty'));
        }

        final fileName = '$safeSlug-${const Uuid().v4()}.webp';

        await _supabase.storage
            .from(bucketName)
            .uploadBinary(
              fileName,
              bytes,
              fileOptions: const FileOptions(
                contentType: 'image/webp',
                upsert: false,
              ),
            );

        final publicUrl = _supabase.storage
            .from(bucketName)
            .getPublicUrl(fileName);

        publicUrls.add(publicUrl);
      }

      return Right(publicUrls);
    } on StorageException catch (e) {
      return Left(Failure(errMessage: 'Storage error: ${e.message}'));
    } catch (e) {
      return Left(Failure(errMessage: e.toString()));
    }
  }

  // ============================================================
  // ADD PRODUCT IMAGES
  // ============================================================

  Future<Either<Failure, List<String>>> addProductImages(
    String productId,
    String productName,
    List<XFile> images,
  ) async {
    try {
      if (images.isEmpty) {
        return const Right([]);
      }

      final product = await _supabase
          .from('products')
          .select('imgURL, imagesList')
          .eq('id', productId)
          .single();

      final List<String> existingImages =
          (product['imagesList'] as List?)
              ?.map((image) => image.toString())
              .toList() ??
          [];

      // Backward compatibility
      if (existingImages.isEmpty) {
        final oldImage = product['imgURL']?.toString() ?? '';

        if (oldImage.isNotEmpty) {
          existingImages.add(oldImage);
        }
      }

      final bucketResult = await _createProductBucket(productName, productId);

      final bucketName = bucketResult.fold(
        (failure) => throw Exception(failure.errMessage),
        (bucket) => bucket,
      );

      final slug = _slugify(productName);

      final safeSlug = slug.isEmpty ? 'product-$productId' : slug;

      final List<String> newImages = [];

      for (int i = 0; i < images.length; i++) {
        final image = images[i];

        final bytes = await image.readAsBytes();

        if (bytes.isEmpty) {
          return Left(Failure(errMessage: 'Image ${i + 1} is empty'));
        }

        final fileName = '$safeSlug-${const Uuid().v4()}.webp';

        await _supabase.storage
            .from(bucketName)
            .uploadBinary(
              fileName,
              bytes,
              fileOptions: const FileOptions(
                contentType: 'image/webp',
                upsert: false,
              ),
            );

        final publicUrl = _supabase.storage
            .from(bucketName)
            .getPublicUrl(fileName);

        newImages.add(publicUrl);
      }

      final updatedImages = [...existingImages, ...newImages];

      final updatedRows = await _supabase
          .from('products')
          .update({'imagesList': updatedImages})
          .eq('id', productId)
          .select('id, imagesList');

      if (updatedRows.isEmpty) {
        throw Exception(
          'Product was not updated. '
          'No row matched id: $productId',
        );
      }

      return Right(updatedImages);
    } on StorageException catch (e) {
      return Left(Failure(errMessage: 'Storage error: ${e.message}'));
    } on PostgrestException catch (e) {
      return Left(SupabaseFailure.fromPostgrest(e));
    } catch (e) {
      return Left(Failure(errMessage: e.toString()));
    }
  }
  // ============================================================
  // UPDATE PRODUCT
  // ============================================================

  Future<Either<Failure, WebProductModel>> updateProduct(
    WebProductModel product,
  ) async {
    try {
      final updatedRows = await _supabase
          .from('products')
          .update({
            'product_name': product.productName,
            'category_id': product.categoryId,
            'details': product.details ?? '',
            'size': product.size ?? '',
            'thickness': product.thickness ?? '',
            'countPerOne': product.countPerOne ?? '',
          })
          .eq('id', product.id)
          .select()
          .single();

      return Right(WebProductModel.fromJson(updatedRows));
    } on PostgrestException catch (e) {
      return Left(SupabaseFailure.fromPostgrest(e));
    } catch (e) {
      return Left(Failure(errMessage: e.toString()));
    }
  }
  // ============================================================
  // UPDATE MAIN IMAGE
  // ============================================================

  Future<Either<Failure, WebProductModel>> updateProductImageUrl({
    required String productId,
    required String imageUrl,
  }) async {
    try {
      final data = await _supabase
          .from('products')
          .update({'imgURL': imageUrl})
          .eq('id', productId)
          .select()
          .single();

      return Right(WebProductModel.fromJson(data));
    } on PostgrestException catch (e) {
      return Left(SupabaseFailure.fromPostgrest(e));
    } catch (e) {
      return Left(Failure(errMessage: e.toString()));
    }
  }

  // ============================================================
  // MIGRATE ALL PRODUCTS
  // ============================================================

  Future<Either<Failure, int>> migrateAllProductImages() async {
    try {
      final products = await _supabase
          .from('products')
          .select('id, product_name, imgURL, imagesList');

      int migratedProducts = 0;

      for (final product in products) {
        final productId = product['id']?.toString() ?? '';

        final productName = product['product_name']?.toString() ?? '';

        if (productId.isEmpty || productName.isEmpty) {
          continue;
        }

        debugPrint('');
        debugPrint('========================================');
        debugPrint('PRODUCT: $productName');
        debugPrint('ID: $productId');
        debugPrint('========================================');

        // ======================================================
        // BUILD COMPLETE IMAGE LIST
        // ======================================================

        final List<String> imageUrls = [];

        final imagesList = product['imagesList'];

        if (imagesList is List) {
          for (final image in imagesList) {
            final url = image.toString();

            if (url.isNotEmpty && !imageUrls.contains(url)) {
              imageUrls.add(url);
            }
          }
        }

        final mainImage = product['imgURL']?.toString() ?? '';

        if (mainImage.isNotEmpty && !imageUrls.contains(mainImage)) {
          imageUrls.insert(0, mainImage);
        }

        if (imageUrls.isEmpty) {
          debugPrint('No images.');
          continue;
        }

        // ======================================================
        // CREATE / GET BUCKET
        // ======================================================

        final bucketResult = await _createProductBucket(productName, productId);

        final bucketName = bucketResult.fold(
          (failure) => throw Exception(failure.errMessage),
          (bucket) => bucket,
        );

        // ======================================================
        // MIGRATE
        // ======================================================

        final Map<String, String> migratedMap = {};

        for (int i = 0; i < imageUrls.length; i++) {
          final oldUrl = imageUrls[i];

          if (!_isOldProductImageUrl(oldUrl)) {
            continue;
          }

          try {
            debugPrint('');
            debugPrint('Migrating image $i...');
            debugPrint(oldUrl);

            final newUrl = await _migrateSingleImage(
              oldUrl: oldUrl,
              bucketName: bucketName,
              productName: productName,
              imageIndex: i,
            );

            migratedMap[oldUrl] = newUrl;

            debugPrint('SUCCESS');
            debugPrint(newUrl);
          } catch (e) {
            debugPrint('');
            debugPrint('FAILED');
            debugPrint(oldUrl);
            debugPrint('ERROR: $e');
          }
        }

        if (migratedMap.isEmpty) {
          debugPrint('No images were migrated.');
          continue;
        }

        // ======================================================
        // BUILD FINAL IMAGE LIST
        // ======================================================

        final List<String> finalImages = [];

        for (final url in imageUrls) {
          if (_isOldProductImageUrl(url)) {
            final migratedUrl = migratedMap[url];

            if (migratedUrl != null) {
              finalImages.add(migratedUrl);
            } else {
              // Keep old URL if migration failed.
              finalImages.add(url);
            }
          } else {
            finalImages.add(url);
          }
        }

        // ======================================================
        // NEW MAIN IMAGE
        // ======================================================

        String newMainImage = mainImage;

        if (_isOldProductImageUrl(mainImage)) {
          newMainImage = migratedMap[mainImage] ?? mainImage;
        }

        // ======================================================
        // UPDATE DATABASE
        // ======================================================

        debugPrint('');
        debugPrint('Updating database...');
        debugPrint('New main image: $newMainImage');
        debugPrint('Images count: ${finalImages.length}');

        final updatedRows = await _supabase
            .from('products')
            .update({'imgURL': newMainImage, 'imagesList': finalImages})
            .eq('id', productId)
            .select('id, imgURL, imagesList');

        // ======================================================
        // VERIFY UPDATE
        // ======================================================

        if (updatedRows.isEmpty) {
          throw Exception(
            'DATABASE UPDATE FAILED: '
            'No product matched id $productId',
          );
        }

        debugPrint('');
        debugPrint('DATABASE UPDATED SUCCESSFULLY');
        debugPrint(updatedRows.toString());

        migratedProducts++;

        debugPrint('');
        debugPrint(
          '✅ Migrated product: '
          '$productName ($productId)',
        );
      }

      return Right(migratedProducts);
    } on PostgrestException catch (e) {
      return Left(SupabaseFailure.fromPostgrest(e));
    } catch (e) {
      return Left(Failure(errMessage: e.toString()));
    }
  }

  // ============================================================
  // MIGRATE SINGLE IMAGE
  // ============================================================

  Future<String> _migrateSingleImage({
    required String oldUrl,
    required String bucketName,
    required String productName,
    required int imageIndex,
  }) async {
    // ============================================================
    // DOWNLOAD
    // ============================================================

    final response = await _dio.get<List<int>>(
      oldUrl,
      options: Options(
        responseType: ResponseType.bytes,
        followRedirects: true,
        receiveTimeout: const Duration(seconds: 60),
        sendTimeout: const Duration(seconds: 60),
      ),
    );

    final downloadedBytes = response.data;

    if (downloadedBytes == null || downloadedBytes.isEmpty) {
      throw Exception('Downloaded image is empty');
    }

    final originalBytes = Uint8List.fromList(downloadedBytes);

    debugPrint(
      'Original: '
      '${(originalBytes.lengthInBytes / 1024).toStringAsFixed(1)} KB',
    );

    // ============================================================
    // COMPRESS
    // ============================================================

    final compressedBytes = await FlutterImageCompress.compressWithList(
      originalBytes,
      minWidth: 1600,
      minHeight: 1600,
      quality: 80,
      format: CompressFormat.webp,
      autoCorrectionAngle: true,
      keepExif: false,
    );

    if (compressedBytes.isEmpty) {
      throw Exception('Image compression returned empty bytes');
    }

    debugPrint(
      'Compressed: '
      '${(compressedBytes.lengthInBytes / 1024).toStringAsFixed(1)} KB',
    );

    // ============================================================
    // FILE NAME
    // ============================================================

    final slug = _slugify(productName);

    final safeSlug = slug.isEmpty ? bucketName : slug;

    final fileName = imageIndex == 0
        ? '$safeSlug.webp'
        : '$safeSlug-${imageIndex + 1}.webp';

    debugPrint('Uploading: $fileName');

    // ============================================================
    // UPLOAD
    // ============================================================

    await _supabase.storage
        .from(bucketName)
        .uploadBinary(
          fileName,
          compressedBytes,
          fileOptions: const FileOptions(
            contentType: 'image/webp',
            cacheControl: '31536000',
            upsert: true,
          ),
        );

    // ============================================================
    // URL
    // ============================================================

    final publicUrl = _supabase.storage.from(bucketName).getPublicUrl(fileName);

    return publicUrl;
  }

  // ============================================================
  // MIGRATE SINGLE PRODUCT
  // ============================================================

  Future<Either<Failure, List<String>>> migrateProductImages(
    String productId,
  ) async {
    try {
      final product = await _supabase
          .from('products')
          .select('id, product_name, imgURL, imagesList')
          .eq('id', productId)
          .single();

      final productName = product['product_name']?.toString() ?? '';

      if (productName.isEmpty) {
        return Left(Failure(errMessage: 'Product name is empty'));
      }

      // ============================================================
      // GET IMAGES
      // ============================================================

      final List<String> imageUrls = [];

      final imagesList = product['imagesList'];

      if (imagesList is List) {
        for (final image in imagesList) {
          final url = image.toString();

          if (url.isNotEmpty && !imageUrls.contains(url)) {
            imageUrls.add(url);
          }
        }
      }

      final mainImage = product['imgURL']?.toString() ?? '';

      if (mainImage.isNotEmpty && !imageUrls.contains(mainImage)) {
        imageUrls.insert(0, mainImage);
      }

      if (imageUrls.isEmpty) {
        return const Right([]);
      }

      // ============================================================
      // BUCKET
      // ============================================================

      final bucketResult = await _createProductBucket(productName, productId);

      final bucketName = bucketResult.fold(
        (failure) => throw Exception(failure.errMessage),
        (bucket) => bucket,
      );

      // ============================================================
      // MIGRATE
      // ============================================================

      final List<String> finalImages = [];

      for (int i = 0; i < imageUrls.length; i++) {
        final url = imageUrls[i];

        if (!_isOldProductImageUrl(url)) {
          finalImages.add(url);
          continue;
        }

        final newUrl = await _migrateSingleImage(
          oldUrl: url,
          bucketName: bucketName,
          productName: productName,
          imageIndex: i,
        );

        finalImages.add(newUrl);
      }

      // ============================================================
      // MAIN IMAGE
      // ============================================================

      String newMainImage = mainImage;

      if (_isOldProductImageUrl(mainImage)) {
        final index = imageUrls.indexOf(mainImage);

        if (index >= 0 && index < finalImages.length) {
          newMainImage = finalImages[index];
        }
      }

      // ============================================================
      // UPDATE
      // ============================================================

      final updatedRows = await _supabase
          .from('products')
          .update({'imgURL': newMainImage, 'imagesList': finalImages})
          .eq('id', productId)
          .select('id, imgURL, imagesList');

      if (updatedRows.isEmpty) {
        throw Exception(
          'Product was not updated. '
          'No row matched id: $productId',
        );
      }

      debugPrint(
        'Product updated successfully: '
        '$productId',
      );

      return Right(finalImages);
    } on PostgrestException catch (e) {
      return Left(SupabaseFailure.fromPostgrest(e));
    } catch (e) {
      return Left(Failure(errMessage: e.toString()));
    }
  }

  // ============================================================
  // DELETE CATEGORY
  // ============================================================

  Future<Either<Failure, List<WebCategoryModel>>> deleteCategoryAndProducts(
    String categoryId,
  ) async {
    try {
      final deletedRows = await _supabase
          .from('categories')
          .delete()
          .eq('category_id', categoryId)
          .select();

      final categories = deletedRows
          .map((e) => WebCategoryModel.fromJson(e))
          .toList();

      return Right(categories);
    } on PostgrestException catch (e) {
      return Left(SupabaseFailure.fromPostgrest(e));
    } catch (e) {
      return Left(Failure(errMessage: e.toString()));
    }
  }

  // ============================================================
  // DELETE PRODUCT
  // ============================================================

  Future<Either<Failure, WebProductModel>> deleteProduct(
    String productId,
  ) async {
    try {
      final productData = await _supabase
          .from('products')
          .select()
          .eq('id', productId)
          .single();

      final product = WebProductModel.fromJson(productData);

      final productName = productData['product_name']?.toString() ?? '';

      final List<String> imageUrls = [];

      if (productData['imagesList'] is List) {
        imageUrls.addAll(
          (productData['imagesList'] as List).map((image) => image.toString()),
        );
      }

      final imgURL = productData['imgURL']?.toString() ?? '';

      if (imgURL.isNotEmpty && !imageUrls.contains(imgURL)) {
        imageUrls.add(imgURL);
      }

      for (final url in imageUrls) {
        await _deleteImageFromCorrectBucket(url, productName, productId);
      }

      await _supabase.from('products').delete().eq('id', productId);

      return Right(product);
    } on PostgrestException catch (e) {
      return Left(SupabaseFailure.fromPostgrest(e));
    } on StorageException catch (e) {
      return Left(Failure(errMessage: e.message));
    } catch (e) {
      return Left(Failure(errMessage: e.toString()));
    }
  }

  // ============================================================
  // DELETE SELECTED IMAGES
  // ============================================================

  Future<Either<Failure, List<String>>> deleteImages(
    List<String> imagesURLs,
    String productId,
    String productName,
  ) async {
    try {
      if (imagesURLs.isEmpty) {
        return const Right([]);
      }

      final productData = await _supabase
          .from('products')
          .select('imagesList, imgURL')
          .eq('id', productId)
          .single();

      final List<String> currentImages = List<String>.from(
        productData['imagesList'] ?? [],
      );

      String currentMainImage = productData['imgURL'] ?? '';

      final List<String> deletedImageNames = [];

      for (final url in imagesURLs) {
        final deletedName = await _deleteImageFromCorrectBucket(
          url,
          productName,
          productId,
        );

        if (deletedName != null) {
          deletedImageNames.add(deletedName);
        }
      }

      currentImages.removeWhere((url) => imagesURLs.contains(url));

      if (imagesURLs.contains(currentMainImage)) {
        if (currentImages.isNotEmpty) {
          currentMainImage = currentImages.first;
        } else {
          currentMainImage = '';
        }
      }

      final updatedRows = await _supabase
          .from('products')
          .update({'imagesList': currentImages, 'imgURL': currentMainImage})
          .eq('id', productId)
          .select('id, imgURL, imagesList');

      if (updatedRows.isEmpty) {
        throw Exception('Product was not updated.');
      }

      // Return the remaining image URLs (not the deleted file names)
      return Right(currentImages);
    } on PostgrestException catch (e) {
      return Left(SupabaseFailure.fromPostgrest(e));
    } on StorageException catch (e) {
      return Left(Failure(errMessage: e.message));
    } catch (e) {
      return Left(Failure(errMessage: e.toString()));
    }
  }

  // ============================================================
  // DELETE ONE IMAGE
  // ============================================================

  Future<Either<Failure, List<String>>> deleteImage(String imageURL) async {
    try {
      final bucketName = _getBucketNameFromUrl(imageURL);

      final imageName = _getImageName(imageURL);

      if (bucketName == null || bucketName.isEmpty) {
        return Left(Failure(errMessage: 'Could not determine storage bucket'));
      }

      final deletedImages = await _supabase.storage.from(bucketName).remove([
        imageName,
      ]);

      final deletedImageNames = deletedImages.map((file) => file.name).toList();

      return Right(deletedImageNames);
    } on StorageException catch (e) {
      return Left(Failure(errMessage: e.message));
    } catch (e) {
      return Left(Failure(errMessage: e.toString()));
    }
  }

  // ============================================================
  // DELETE IMAGE FROM CORRECT BUCKET
  // ============================================================

  Future<String?> _deleteImageFromCorrectBucket(
    String url,
    String productName,
    String productId,
  ) async {
    final imageName = _getImageName(url);

    if (imageName.isEmpty) {
      return null;
    }

    // ============================================================
    // OLD PRODUCT BUCKET
    // ============================================================

    if (_isOldProductImageUrl(url)) {
      final deleted = await _supabase.storage.from('product_images').remove([
        imageName,
      ]);

      if (deleted.isNotEmpty) {
        return deleted.first.name;
      }

      return null;
    }

    // ============================================================
    // NEW PRODUCT BUCKET
    // ============================================================

    final bucketFromUrl = _getBucketNameFromUrl(url);

    final bucketName = bucketFromUrl ?? 'product-$productId';

    final deleted = await _supabase.storage.from(bucketName).remove([
      imageName,
    ]);

    if (deleted.isNotEmpty) {
      return deleted.first.name;
    }

    return null;
  }

  // ============================================================
  // SLUGIFY
  // ============================================================

  String _slugify(String text) {
    return text
        .toLowerCase()
        .trim()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'-+'), '-')
        .replaceAll(RegExp(r'^-|-$'), '');
  }

  // ============================================================
  // CHECK OLD PRODUCT IMAGE
  // ============================================================

  bool _isOldProductImageUrl(String url) {
    return url.contains('/storage/v1/object/public/product_images/');
  }

  // ============================================================
  // GET IMAGE FILE NAME
  // ============================================================

  String _getImageName(String url) {
    try {
      final uri = Uri.parse(url);

      if (uri.pathSegments.isEmpty) {
        return '';
      }

      return uri.pathSegments.last;
    } catch (_) {
      return '';
    }
  }

  // ============================================================
  // GET BUCKET FROM SUPABASE URL
  // ============================================================

  String? _getBucketNameFromUrl(String url) {
    try {
      final uri = Uri.parse(url);

      final segments = uri.pathSegments;

      final publicIndex = segments.indexOf('public');

      if (publicIndex == -1) {
        return null;
      }

      if (segments.length <= publicIndex + 1) {
        return null;
      }

      return segments[publicIndex + 1];
    } catch (_) {
      return null;
    }
  }
}
