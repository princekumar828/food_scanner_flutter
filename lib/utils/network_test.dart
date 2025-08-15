import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:mime/mime.dart';
import 'constants.dart';

class NetworkTest {
  static Function(String)? _logger;

  static void setLogger(Function(String) logger) {
    _logger = logger;
  }

  static void _log(String message) {
    print(message);
    if (_logger != null) {
      _logger!(message);
    }
  }

  static Future<void> testApiConnection() async {
    try {
      _log('🔍 Testing API connection...');

      // First test basic connectivity
      final healthUri = Uri.parse('${AppConstants.baseUrl}/health');
      _log('📡 Testing health endpoint: $healthUri');

      final healthResponse = await http.get(healthUri);
      _log('📊 Health check - Status: ${healthResponse.statusCode}');
      _log('📝 Health check - Body: ${healthResponse.body}');

      if (healthResponse.statusCode != 200) {
        _log('❌ Health check failed');
        return;
      }

      _log('✅ Health check passed');
    } catch (e) {
      _log('❌ Network test failed: $e');
    }
  }

  static Future<void> testImageUpload(String imagePath) async {
    try {
      _log('🔍 Testing image upload...');

      final uri = Uri.parse(
        '${AppConstants.baseUrl}${AppConstants.analyzeEndpoint}',
      );
      _log('📡 Upload endpoint: $uri');

      final file = File(imagePath);
      if (!await file.exists()) {
        _log('❌ Image file does not exist: $imagePath');
        return;
      }

      final fileSize = await file.length();
      _log('📏 File size: $fileSize bytes');

      final mimeType = lookupMimeType(file.path) ?? 'image/jpeg';
      _log('🎭 MIME type: $mimeType');

      final request = http.MultipartRequest('POST', uri);

      final multipartFile = await http.MultipartFile.fromPath(
        'file',
        file.path,
        filename: 'test_image.jpg',
        contentType: MediaType.parse(mimeType),
      );

      request.files.add(multipartFile);
      request.headers.addAll({'Accept': 'application/json'});

      _log('📤 Sending test request...');
      _log('🔧 Request headers: ${request.headers}');
      _log('📁 Files count: ${request.files.length}');

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      _log('📊 Response status: ${response.statusCode}');
      _log('📋 Response headers: ${response.headers}');
      _log('📝 Response body: ${response.body}');

      if (response.statusCode == 200) {
        _log('✅ Image upload test passed');
      } else if (response.statusCode == 422) {
        _log('❌ Validation error (422):');
        try {
          final errorData = json.decode(response.body);
          final details = errorData['detail'] as List?;
          if (details != null) {
            for (var detail in details) {
              final location =
                  (detail['loc'] as List?)?.join(' -> ') ?? 'unknown';
              final message = detail['msg'] ?? 'unknown error';
              _log('  🔸 $location: $message');
            }
          }
        } catch (parseError) {
          _log('  📝 Raw error: ${response.body}');
        }
      } else {
        _log('❌ Upload failed with status ${response.statusCode}');
      }
    } catch (e) {
      _log('❌ Image upload test failed: $e');
    }
  }
}
