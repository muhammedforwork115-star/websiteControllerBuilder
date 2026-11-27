import 'dart:typed_data';

import 'package:flutter_image_compress/flutter_image_compress.dart';

class ImageCompressionService {
  // Target: approximately 200–300 KB
  static const int _minTargetBytes = 200 * 1024;
  static const int _maxTargetBytes = 300 * 1024;

  // Cap dimensions — do NOT upscale images smaller than this.
  static const int _maxWidth = 1600;
  static const int _maxHeight = 1600;

  Future<Uint8List?> compressToTargetSize(Uint8List bytes) async {
    if (bytes.isEmpty) {
      return null;
    }

    // Already within target size — still convert to webp to normalise format.
    if (bytes.length >= _minTargetBytes && bytes.length <= _maxTargetBytes) {
      return _convertToWebp(bytes, quality: 90);
    }

    // Image is already small enough — just convert format.
    if (bytes.length < _minTargetBytes) {
      return _convertToWebp(bytes, quality: 90);
    }

    // Image is too large — step down quality until it fits.
    const qualities = [90, 85, 80, 75, 70, 65, 60, 55, 50, 45, 40, 35, 30];

    Uint8List? bestResult;

    for (final quality in qualities) {
      final result = await FlutterImageCompress.compressWithList(
        bytes,
        minWidth: _maxWidth,
        minHeight: _maxHeight,
        quality: quality,
        format: CompressFormat.webp,
        keepExif: false,
      );

      if (result.isEmpty) continue;

      bestResult = result;

      // Hit the sweet spot.
      if (result.length >= _minTargetBytes &&
          result.length <= _maxTargetBytes) {
        return result;
      }

      // Went below target — good enough, stop here.
      if (result.length < _minTargetBytes) {
        return result;
      }
    }

    // Return the best we managed (lowest quality pass).
    return bestResult;
  }

  Future<Uint8List?> _convertToWebp(Uint8List bytes, {int quality = 90}) async {
    final result = await FlutterImageCompress.compressWithList(
      bytes,
      minWidth: _maxWidth,
      minHeight: _maxHeight,
      quality: quality,
      format: CompressFormat.webp,
      keepExif: false,
    );
    return result.isEmpty ? bytes : result;
  }

  Future<Uint8List?> compressXFile(XFile file) async {
    final bytes = await file.readAsBytes();
    return compressToTargetSize(bytes);
  }

  Future<Uint8List?> compress(
    Uint8List bytes, {
    int quality = 80,
    int minWidth = _maxWidth,
    int minHeight = _maxHeight,
  }) async {
    if (bytes.isEmpty) {
      return null;
    }

    final result = await FlutterImageCompress.compressWithList(
      bytes,
      minWidth: minWidth,
      minHeight: minHeight,
      quality: quality,
      format: CompressFormat.webp,
      keepExif: false,
    );

    return result.isEmpty ? null : result;
  }

  double getSizeInKB(Uint8List bytes) {
    return bytes.length / 1024;
  }
}
