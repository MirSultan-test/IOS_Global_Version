import 'dart:io';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;

class FileCompressionHelper {

  /// Compress file based on its type
  static Future<File?> compressFile(File file) async {
    final String extension = path.extension(file.path).toLowerCase();

    // Check if it's an image
    if (_isImage(extension)) {
      return await _compressImage(file);
    }
    // For other files, you might want to use different compression
    else if (_isCompressible(extension)) {
      // For now, return original file for non-image files
      // You can add PDF/document compression here if needed
      return file;
    }

    return file;
  }

  /// Check if file is an image
  static bool _isImage(String extension) {
    return ['.jpg', '.jpeg', '.png', '.heic', '.heif', '.webp'].contains(extension);
  }

  /// Check if file type supports compression
  static bool _isCompressible(String extension) {
    return ['.pdf', '.doc', '.docx'].contains(extension);
  }

  /// Compress image file
  static Future<File?> _compressImage(File file) async {
    try {
      final dir = await getTemporaryDirectory();
      final targetPath = path.join(
        dir.path,
        'compressed_${DateTime.now().millisecondsSinceEpoch}${path.extension(file.path)}',
      );

      // Get original file size
      final originalSize = await file.length();
      final originalSizeInMB = originalSize / (1024 * 1024);

      print('Original image size: ${originalSizeInMB.toStringAsFixed(2)} MB');

      // Adjust quality based on file size
      int quality = 85;
      if (originalSizeInMB > 5) {
        quality = 60;
      } else if (originalSizeInMB > 2) {
        quality = 70;
      }

      final result = await FlutterImageCompress.compressAndGetFile(
        file.absolute.path,
        targetPath,
        quality: quality,
        minWidth: 1920,
        minHeight: 1080,
      );

      if (result != null) {
        final compressedSize = await result.length();
        final compressedSizeInMB = compressedSize / (1024 * 1024);
        print('Compressed image size: ${compressedSizeInMB.toStringAsFixed(2)} MB');

        // If compressed file is still too large, compress more aggressively
        if (compressedSizeInMB > 1) {
          return await _compressImageAggressively(File(result.path));
        }

        return File(result.path);
      }

      return file;
    } catch (e) {
      print('Error compressing image: $e');
      return file;
    }
  }

  /// More aggressive compression for large files
  static Future<File?> _compressImageAggressively(File file) async {
    try {
      final dir = await getTemporaryDirectory();
      final targetPath = path.join(
        dir.path,
        'compressed_aggressive_${DateTime.now().millisecondsSinceEpoch}${path.extension(file.path)}',
      );

      final result = await FlutterImageCompress.compressAndGetFile(
        file.absolute.path,
        targetPath,
        quality: 80,
        minWidth: 1280,
        minHeight: 720,
      );

      if (result != null) {
        final compressedSize = await result.length();
        final compressedSizeInMB = compressedSize / (1024 * 1024);
        print('Aggressively compressed size: ${compressedSizeInMB.toStringAsFixed(2)} MB');
        return File(result.path);
      }

      return file;
    } catch (e) {
      print('Error in aggressive compression: $e');
      return file;
    }
  }
}