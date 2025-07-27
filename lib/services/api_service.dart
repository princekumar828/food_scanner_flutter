import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:mime/mime.dart';
import 'package:http_parser/http_parser.dart';
import '../models/food_analysis.dart';
import '../utils/constants.dart';

class ApiService {
  static const String baseUrl = AppConstants.baseUrl;

  Future<FoodAnalysis> analyzeFood(String imagePath) async {
    try {
      final uri = Uri.parse('$baseUrl${AppConstants.analyzeEndpoint}');
      final request = http.MultipartRequest('POST', uri);

      // Validate image file first
      final file = File(imagePath);
      if (!await file.exists()) {
        throw Exception('Image file does not exist at path: $imagePath');
      }

      // Check file size (limit to 10MB)
      final fileSize = await file.length();
      if (fileSize > 10 * 1024 * 1024) {
        throw Exception('Image file is too large. Maximum size is 10MB.');
      }

      // Check if file has content
      if (fileSize == 0) {
        throw Exception('Image file is empty.');
      }

      print('Image validation passed:');
      print('- File path: $imagePath');
      print('- File exists: ${await file.exists()}');
      print('- File size: ${fileSize} bytes');

      // Detect MIME type
      final mimeType = lookupMimeType(file.path) ?? 'image/jpeg';
      print('Detected MIME type: $mimeType');

      // Validate that it's an image
      if (!mimeType.startsWith('image/')) {
        throw Exception('Invalid file type. Only image files are supported.');
      }

      // Add image file - using 'file' field name as per API spec
      final multipartFile = await http.MultipartFile.fromPath(
        'file', // Changed from 'image' to 'file' to match API specification
        file.path,
        filename: 'food_image.jpg',
        contentType: MediaType.parse(mimeType),
      );
      request.files.add(multipartFile);

      // Add headers for better compatibility
      request.headers.addAll({'Accept': 'application/json'});

      print('Sending request to: $uri');
      print('Request headers: ${request.headers}');
      print('Multipart files: ${request.files.length}');

      // Send request
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      print('Response status: ${response.statusCode}');
      print('Response headers: ${response.headers}');
      print('Response body: ${response.body}');

      if (response.statusCode == 200) {
        try {
          final jsonData = json.decode(response.body);
          if (jsonData is Map<String, dynamic>) {
            return FoodAnalysis.fromJson(jsonData);
          } else {
            throw Exception(
              'Invalid response format: expected JSON object but got ${jsonData.runtimeType}',
            );
          }
        } catch (e) {
          if (e is FormatException) {
            throw Exception('Invalid JSON response: ${response.body}');
          }
          rethrow;
        }
      } else if (response.statusCode == 422) {
        // Parse validation error details
        try {
          final errorData = json.decode(response.body);
          if (errorData is Map<String, dynamic>) {
            final details = errorData['detail'] as List?;
            if (details != null && details.isNotEmpty) {
              final firstError = details[0];
              final location = firstError['loc']?.join(' -> ') ?? 'unknown';
              final message = firstError['msg'] ?? 'validation error';
              throw Exception('Validation error at $location: $message');
            }
            throw Exception('Validation error: ${response.body}');
          } else {
            throw Exception('Validation error (422): ${response.body}');
          }
        } catch (parseError) {
          // Fallback if error parsing fails
          throw Exception('Validation error (422): ${response.body}');
        }
      } else {
        throw Exception(
          'Failed to analyze food: ${response.statusCode} - ${response.body}',
        );
      }
    } catch (e) {
      print('API Error: $e');
      throw Exception('Network error: $e');
    }
  }

  Future<bool> checkServerHealth() async {
    try {
      final uri = Uri.parse('$baseUrl/health');
      final response = await http.get(uri);
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}
