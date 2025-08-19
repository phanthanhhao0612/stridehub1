import 'dart:io';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class ImageUploadService {
  // ImgBB API key from CLAUDE.md
  static const String _apiKey = 'e64a49ca517de7491f78d8edf586515a';
  static const String _baseUrl = 'https://api.imgbb.com/1/upload';

  /// Upload image to ImgBB
  /// 
  /// [imageFile] - The image file to upload
  /// [name] - Optional name for the file
  /// [expiration] - Optional expiration time in seconds (60-15552000)
  /// 
  /// Returns the image URL if successful, null if failed
  static Future<ImageUploadResult?> uploadImage({
    required File imageFile,
    String? name,
    int? expiration,
  }) async {
    try {
      debugPrint('Starting image upload to ImgBB...');

      // Read image file as bytes
      final bytes = await imageFile.readAsBytes();
      
      // Convert to base64
      final base64Image = base64Encode(bytes);
      
      debugPrint('Image converted to base64, size: ${base64Image.length} characters');

      // Prepare the request
      final uri = Uri.parse(_baseUrl);
      final request = http.MultipartRequest('POST', uri);
      
      // Add API key
      request.fields['key'] = _apiKey;
      
      // Add image data
      request.fields['image'] = base64Image;
      
      // Add optional parameters
      if (name != null && name.isNotEmpty) {
        request.fields['name'] = name;
      }
      
      if (expiration != null && expiration >= 60 && expiration <= 15552000) {
        request.fields['expiration'] = expiration.toString();
      }

      debugPrint('Sending request to ImgBB API...');
      
      // Send the request
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      
      debugPrint('ImgBB API response status: ${response.statusCode}');
      
      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);
        
        if (jsonResponse['success'] == true) {
          final data = jsonResponse['data'];
          
          final result = ImageUploadResult(
            success: true,
            imageUrl: data['url'],
            displayUrl: data['display_url'],
            thumbUrl: data['thumb']['url'],
            mediumUrl: data['medium']['url'],
            deleteUrl: data['delete_url'],
            imageId: data['id'],
            title: data['title'],
            width: data['width']?.toString(),
            height: data['height']?.toString(),
            size: data['size']?.toString(),
            expiration: data['expiration']?.toString(),
          );
          
          debugPrint('Image uploaded successfully: ${result.imageUrl}');
          return result;
        } else {
          debugPrint('ImgBB API returned success=false');
          return ImageUploadResult(
            success: false,
            errorMessage: 'Upload failed: API returned success=false',
          );
        }
      } else {
        debugPrint('ImgBB API error: ${response.statusCode} - ${response.body}');
        return ImageUploadResult(
          success: false,
          errorMessage: 'HTTP Error ${response.statusCode}: ${response.reasonPhrase}',
        );
      }
    } catch (e) {
      debugPrint('Image upload error: $e');
      return ImageUploadResult(
        success: false,
        errorMessage: 'Upload failed: ${e.toString()}',
      );
    }
  }

  /// Upload multiple images to ImgBB
  /// 
  /// [imageFiles] - List of image files to upload
  /// [namePrefix] - Optional prefix for file names
  /// [expiration] - Optional expiration time in seconds
  /// 
  /// Returns list of upload results
  static Future<List<ImageUploadResult>> uploadMultipleImages({
    required List<File> imageFiles,
    String? namePrefix,
    int? expiration,
  }) async {
    final results = <ImageUploadResult>[];
    
    for (int i = 0; i < imageFiles.length; i++) {
      final file = imageFiles[i];
      final name = namePrefix != null ? '${namePrefix}_${i + 1}' : null;
      
      final result = await uploadImage(
        imageFile: file,
        name: name,
        expiration: expiration,
      );
      
      if (result != null) {
        results.add(result);
      } else {
        results.add(ImageUploadResult(
          success: false,
          errorMessage: 'Failed to upload image ${i + 1}',
        ));
      }
      
      // Add small delay between uploads to avoid rate limiting
      if (i < imageFiles.length - 1) {
        await Future.delayed(const Duration(milliseconds: 500));
      }
    }
    
    return results;
  }

  /// Delete image from ImgBB using delete URL
  /// 
  /// [deleteUrl] - The delete URL returned from upload response
  /// 
  /// Returns true if successful, false otherwise
  static Future<bool> deleteImage(String deleteUrl) async {
    try {
      debugPrint('Deleting image from ImgBB: $deleteUrl');
      
      final response = await http.get(Uri.parse(deleteUrl));
      
      if (response.statusCode == 200) {
        debugPrint('Image deleted successfully');
        return true;
      } else {
        debugPrint('Failed to delete image: ${response.statusCode}');
        return false;
      }
    } catch (e) {
      debugPrint('Error deleting image: $e');
      return false;
    }
  }

  /// Validate image file before upload
  /// 
  /// [imageFile] - The image file to validate
  /// [maxSizeInMB] - Maximum file size in MB (default: 32MB - ImgBB limit)
  /// 
  /// Returns validation result
  static Future<ImageValidationResult> validateImage({
    required File imageFile,
    double maxSizeInMB = 32.0,
  }) async {
    try {
      // Check if file exists
      if (!await imageFile.exists()) {
        return ImageValidationResult(
          isValid: false,
          errorMessage: 'File does not exist',
        );
      }

      // Check file size
      final fileSizeInBytes = await imageFile.length();
      final fileSizeInMB = fileSizeInBytes / (1024 * 1024);
      
      if (fileSizeInMB > maxSizeInMB) {
        return ImageValidationResult(
          isValid: false,
          errorMessage: 'File size (${fileSizeInMB.toStringAsFixed(1)}MB) exceeds limit (${maxSizeInMB}MB)',
        );
      }

      // Check file extension
      final extension = imageFile.path.split('.').last.toLowerCase();
      const allowedExtensions = ['jpg', 'jpeg', 'png', 'gif', 'bmp', 'webp'];
      
      if (!allowedExtensions.contains(extension)) {
        return ImageValidationResult(
          isValid: false,
          errorMessage: 'Unsupported file format: $extension',
        );
      }

      return ImageValidationResult(
        isValid: true,
        fileSizeInMB: fileSizeInMB,
        fileExtension: extension,
      );
    } catch (e) {
      return ImageValidationResult(
        isValid: false,
        errorMessage: 'Validation error: ${e.toString()}',
      );
    }
  }
}

/// Result of image upload operation
class ImageUploadResult {
  final bool success;
  final String? imageUrl;
  final String? displayUrl;
  final String? thumbUrl;
  final String? mediumUrl;
  final String? deleteUrl;
  final String? imageId;
  final String? title;
  final String? width;
  final String? height;
  final String? size;
  final String? expiration;
  final String? errorMessage;

  ImageUploadResult({
    required this.success,
    this.imageUrl,
    this.displayUrl,
    this.thumbUrl,
    this.mediumUrl,
    this.deleteUrl,
    this.imageId,
    this.title,
    this.width,
    this.height,
    this.size,
    this.expiration,
    this.errorMessage,
  });

  @override
  String toString() {
    if (success) {
      return 'ImageUploadResult(success: true, url: $imageUrl)';
    } else {
      return 'ImageUploadResult(success: false, error: $errorMessage)';
    }
  }
}

/// Result of image validation
class ImageValidationResult {
  final bool isValid;
  final String? errorMessage;
  final double? fileSizeInMB;
  final String? fileExtension;

  ImageValidationResult({
    required this.isValid,
    this.errorMessage,
    this.fileSizeInMB,
    this.fileExtension,
  });

  @override
  String toString() {
    if (isValid) {
      return 'ImageValidationResult(valid: true, size: ${fileSizeInMB?.toStringAsFixed(1)}MB, ext: $fileExtension)';
    } else {
      return 'ImageValidationResult(valid: false, error: $errorMessage)';
    }
  }
}