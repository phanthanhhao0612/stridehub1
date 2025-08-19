import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'image_upload_service.dart';

class ImagePickerService {
  static final ImagePicker _picker = ImagePicker();

  /// Pick single image from gallery
  static Future<File?> pickImageFromGallery() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1920,
        imageQuality: 85,
      );
      
      if (image != null) {
        debugPrint('Image picked from gallery: ${image.path}');
        return File(image.path);
      }
      
      return null;
    } on PlatformException catch (e) {
      debugPrint('Failed to pick image from gallery: $e');
      return null;
    }
  }

  /// Pick single image from camera
  static Future<File?> pickImageFromCamera() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1920,
        maxHeight: 1920,
        imageQuality: 85,
      );
      
      if (image != null) {
        debugPrint('Image captured from camera: ${image.path}');
        return File(image.path);
      }
      
      return null;
    } on PlatformException catch (e) {
      debugPrint('Failed to capture image from camera: $e');
      return null;
    }
  }

  /// Pick multiple images from gallery
  static Future<List<File>> pickMultipleImagesFromGallery({
    int? maxImages,
  }) async {
    try {
      final List<XFile> images = await _picker.pickMultiImage(
        maxWidth: 1920,
        maxHeight: 1920,
        imageQuality: 85,
      );
      
      List<File> imageFiles = images.map((image) => File(image.path)).toList();
      
      // Limit number of images if specified
      if (maxImages != null && imageFiles.length > maxImages) {
        imageFiles = imageFiles.take(maxImages).toList();
        debugPrint('Limited selection to $maxImages images');
      }
      
      debugPrint('Picked ${imageFiles.length} images from gallery');
      return imageFiles;
    } on PlatformException catch (e) {
      debugPrint('Failed to pick multiple images: $e');
      return [];
    }
  }

  /// Show image source selection dialog and pick image
  static Future<File?> showImageSourceDialog({
    required Function(String) showDialog,
    String? title,
  }) async {
    try {
      // This method would typically show a dialog to choose between camera and gallery
      // For now, we'll default to gallery
      return await pickImageFromGallery();
    } catch (e) {
      debugPrint('Error in image source dialog: $e');
      return null;
    }
  }

  /// Pick and upload single image
  static Future<ImageUploadResult?> pickAndUploadImage({
    ImageSource source = ImageSource.gallery,
    String? name,
    int? expiration,
    double maxSizeInMB = 32.0,
  }) async {
    try {
      File? imageFile;
      
      if (source == ImageSource.gallery) {
        imageFile = await pickImageFromGallery();
      } else {
        imageFile = await pickImageFromCamera();
      }
      
      if (imageFile == null) {
        debugPrint('No image selected');
        return null;
      }

      // Validate image
      final validation = await ImageUploadService.validateImage(
        imageFile: imageFile,
        maxSizeInMB: maxSizeInMB,
      );

      if (!validation.isValid) {
        debugPrint('Image validation failed: ${validation.errorMessage}');
        return ImageUploadResult(
          success: false,
          errorMessage: validation.errorMessage,
        );
      }

      debugPrint('Image validation passed, uploading...');

      // Upload image
      final result = await ImageUploadService.uploadImage(
        imageFile: imageFile,
        name: name,
        expiration: expiration,
      );

      if (result?.success == true) {
        debugPrint('Image uploaded successfully: ${result?.imageUrl}');
        
        // Clean up local file
        try {
          await imageFile.delete();
          debugPrint('Local image file cleaned up');
        } catch (e) {
          debugPrint('Failed to clean up local file: $e');
        }
      }

      return result;
    } catch (e) {
      debugPrint('Error in pick and upload: $e');
      return ImageUploadResult(
        success: false,
        errorMessage: 'Failed to pick and upload image: ${e.toString()}',
      );
    }
  }

  /// Pick and upload multiple images
  static Future<List<ImageUploadResult>> pickAndUploadMultipleImages({
    int? maxImages,
    String? namePrefix,
    int? expiration,
    double maxSizeInMB = 32.0,
  }) async {
    try {
      final imageFiles = await pickMultipleImagesFromGallery(
        maxImages: maxImages,
      );

      if (imageFiles.isEmpty) {
        debugPrint('No images selected');
        return [];
      }

      final results = <ImageUploadResult>[];

      for (int i = 0; i < imageFiles.length; i++) {
        final imageFile = imageFiles[i];
        
        // Validate image
        final validation = await ImageUploadService.validateImage(
          imageFile: imageFile,
          maxSizeInMB: maxSizeInMB,
        );

        if (!validation.isValid) {
          debugPrint('Image ${i + 1} validation failed: ${validation.errorMessage}');
          results.add(ImageUploadResult(
            success: false,
            errorMessage: validation.errorMessage,
          ));
          continue;
        }

        // Upload image
        final name = namePrefix != null ? '${namePrefix}_${i + 1}' : null;
        final result = await ImageUploadService.uploadImage(
          imageFile: imageFile,
          name: name,
          expiration: expiration,
        );

        if (result != null) {
          results.add(result);
          
          if (result.success) {
            // Clean up local file
            try {
              await imageFile.delete();
            } catch (e) {
              debugPrint('Failed to clean up local file ${i + 1}: $e');
            }
          }
        } else {
          results.add(ImageUploadResult(
            success: false,
            errorMessage: 'Failed to upload image ${i + 1}',
          ));
        }

        // Add delay between uploads
        if (i < imageFiles.length - 1) {
          await Future.delayed(const Duration(milliseconds: 500));
        }
      }

      final successCount = results.where((r) => r.success).length;
      debugPrint('Uploaded $successCount out of ${imageFiles.length} images successfully');

      return results;
    } catch (e) {
      debugPrint('Error in pick and upload multiple: $e');
      return [
        ImageUploadResult(
          success: false,
          errorMessage: 'Failed to pick and upload images: ${e.toString()}',
        )
      ];
    }
  }

  /// Compress image before upload (optional utility)
  static Future<File?> compressImage({
    required File imageFile,
    int maxWidth = 1920,
    int maxHeight = 1920,
    int quality = 85,
  }) async {
    try {
      // This would require additional package like flutter_image_compress
      // For now, we'll just return the original file
      debugPrint('Image compression not implemented, returning original file');
      return imageFile;
    } catch (e) {
      debugPrint('Error compressing image: $e');
      return null;
    }
  }

  /// Get image info
  static Future<ImageInfo?> getImageInfo(File imageFile) async {
    try {
      final bytes = await imageFile.readAsBytes();
      final size = bytes.length;
      final extension = imageFile.path.split('.').last.toLowerCase();
      
      return ImageInfo(
        path: imageFile.path,
        sizeInBytes: size,
        sizeInMB: size / (1024 * 1024),
        extension: extension,
      );
    } catch (e) {
      debugPrint('Error getting image info: $e');
      return null;
    }
  }
}

/// Image information class
class ImageInfo {
  final String path;
  final int sizeInBytes;
  final double sizeInMB;
  final String extension;

  ImageInfo({
    required this.path,
    required this.sizeInBytes,
    required this.sizeInMB,
    required this.extension,
  });

  @override
  String toString() {
    return 'ImageInfo(path: $path, size: ${sizeInMB.toStringAsFixed(1)}MB, ext: $extension)';
  }
}