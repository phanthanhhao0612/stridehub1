import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../core/constants/app_constants.dart';

class ImgBBResponse {
  final bool success;
  final String? url;
  final String? deleteUrl;
  final String? error;

  ImgBBResponse({
    required this.success,
    this.url,
    this.deleteUrl,
    this.error,
  });

  factory ImgBBResponse.fromJson(Map<String, dynamic> json) {
    if (json['success'] == true) {
      return ImgBBResponse(
        success: true,
        url: json['data']['url'],
        deleteUrl: json['data']['delete_url'],
      );
    } else {
      return ImgBBResponse(
        success: false,
        error: json['error']['message'] ?? 'Upload failed',
      );
    }
  }
}

class ImgBBService {
  static const String _baseUrl = AppConstants.imgbbUploadUrl;
  static const String _apiKey = AppConstants.imgbbApiKey;

  Future<ImgBBResponse> uploadImage(File imageFile) async {
    try {
      // Check file size (32MB limit)
      final fileSizeInBytes = await imageFile.length();
      if (fileSizeInBytes > AppConstants.maxImageSize) {
        return ImgBBResponse(
          success: false,
          error: 'Kích thước file quá lớn. Tối đa 32MB.',
        );
      }

      // Convert image to base64
      final bytes = await imageFile.readAsBytes();
      final base64Image = base64Encode(bytes);

      // Prepare request
      final uri = Uri.parse('$_baseUrl?key=$_apiKey');
      final request = http.MultipartRequest('POST', uri);
      
      request.fields['image'] = base64Image;
      request.fields['name'] = imageFile.path.split('/').last;

      // Send request
      final response = await request.send();
      final responseBody = await response.stream.bytesToString();

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(responseBody);
        return ImgBBResponse.fromJson(jsonResponse);
      } else {
        return ImgBBResponse(
          success: false,
          error: 'Upload failed with status: ${response.statusCode}',
        );
      }
    } catch (e) {
      return ImgBBResponse(
        success: false,
        error: 'Lỗi khi upload ảnh: $e',
      );
    }
  }

  Future<ImgBBResponse> uploadImageFromBytes(
    List<int> imageBytes,
    String fileName,
  ) async {
    try {
      // Check file size
      if (imageBytes.length > AppConstants.maxImageSize) {
        return ImgBBResponse(
          success: false,
          error: 'Kích thước file quá lớn. Tối đa 32MB.',
        );
      }

      // Convert to base64
      final base64Image = base64Encode(imageBytes);

      // Prepare request
      final uri = Uri.parse('$_baseUrl?key=$_apiKey');
      final request = http.MultipartRequest('POST', uri);
      
      request.fields['image'] = base64Image;
      request.fields['name'] = fileName;

      // Send request
      final response = await request.send();
      final responseBody = await response.stream.bytesToString();

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(responseBody);
        return ImgBBResponse.fromJson(jsonResponse);
      } else {
        return ImgBBResponse(
          success: false,
          error: 'Upload failed with status: ${response.statusCode}',
        );
      }
    } catch (e) {
      return ImgBBResponse(
        success: false,
        error: 'Lỗi khi upload ảnh: $e',
      );
    }
  }

  Future<List<ImgBBResponse>> uploadMultipleImages(List<File> imageFiles) async {
    List<ImgBBResponse> results = [];

    for (File imageFile in imageFiles) {
      final result = await uploadImage(imageFile);
      results.add(result);
    }

    return results;
  }

  // Utility method to validate image file
  bool isValidImageFile(File file) {
    final extension = file.path.toLowerCase().split('.').last;
    final validExtensions = ['jpg', 'jpeg', 'png', 'gif', 'bmp', 'webp'];
    return validExtensions.contains(extension);
  }

  // Get file size in MB
  Future<double> getFileSizeInMB(File file) async {
    final bytes = await file.length();
    return bytes / (1024 * 1024);
  }
}