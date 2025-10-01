import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

abstract class ImageUploadService {
  Future<String> uploadImage(File imageFile, {String name = "image"});
  Future<String> uploadImageFromBytes(
    Uint8List imageBytes, {
    String name = "image",
  });
}

class ImageBanUploadService implements ImageUploadService {
  final Dio _dio;
  static const String _imageBanApiUrl = "https://api.imageban.ru/v1";

  ImageBanUploadService({Dio? dio}) : _dio = dio ?? Dio();

  @override
  Future<String> uploadImage(File imageFile, {String name = "image"}) async {
    final imageBytes = await imageFile.readAsBytes();
    return uploadImageFromBytes(imageBytes, name: name);
  }

  @override
  Future<String> uploadImageFromBytes(
    Uint8List imageBytes, {
    String name = "image",
  }) async {
    debugPrint(
      '🖼️ ImageBanUploadService: Starting upload for $name with ${imageBytes.length} bytes',
    );
    debugPrint('🌐 Platform: ${kIsWeb ? "Web" : "Mobile"}');
    try {
      // Проверяем, что у нас есть API ключ
      final apiKey = dotenv.env['IMAGEBAN_API_KEY'];
      debugPrint(
        '🔑 API Key check: ${apiKey != null && apiKey.isNotEmpty ? "✅ Found" : "❌ Missing"}',
      );
      debugPrint('🔑 Raw dotenv data: ${dotenv.env}');

      if (apiKey == null || apiKey.isEmpty) {
        debugPrint('❌ ImageBan API key not found in environment variables');
        throw Exception('ImageBan API key not found in environment variables');
      }

      // Конвертируем изображение в base64
      debugPrint('🔄 Converting ${imageBytes.length} bytes to base64...');
      final base64String = base64Encode(imageBytes);
      debugPrint(
        '✅ Base64 conversion complete, length: ${base64String.length}',
      );

      // Проверяем, является ли строка уже URL (только если это не бинарные данные изображения)
      final decodedString = String.fromCharCodes(imageBytes);
      if (_isValidUrl(decodedString)) {
        debugPrint('🌐 Input is already a valid URL: $decodedString');
        return decodedString;
      }

      // Удаляем префикс data:image если есть
      String imageData = base64String;
      if (base64String.startsWith('data:')) {
        imageData = base64String.split(',')[1];
        debugPrint('📝 Removed data URL prefix');
      }

      // Формируем данные для загрузки
      debugPrint('📦 Creating form data...');
      final formData = FormData.fromMap({"image": imageData, "name": name});

      // Отправляем запрос на сервер
      debugPrint('🚀 Sending POST request to $_imageBanApiUrl');
      final response = await _dio.post(
        _imageBanApiUrl,
        data: formData,
        options: Options(headers: {'Authorization': 'TOKEN $apiKey'}),
      );

      debugPrint(
        '📨 Response received: status=${response.statusCode}, data=${response.data}',
      );

      // Обрабатываем ответ
      final responseData = response.data;

      if (responseData['error'] != null) {
        debugPrint('❌ Server error: ${responseData['error']}');
        throw Exception('Upload error: ${responseData['error']}');
      }

      // Возвращаем URL загруженного изображения
      final imageUrl = responseData['data']?['link'];
      if (imageUrl == null) {
        debugPrint('❌ Image URL not found in response data');
        throw Exception('Image URL not found in response');
      }

      debugPrint('✅ Upload successful! Image URL: $imageUrl');
      return imageUrl as String;
    } on DioException catch (e) {
      debugPrint('🌐 Network error during image upload: ${e.message}');
      debugPrint('🔍 Error details: ${e.response?.data}');
      throw Exception('Network error during image upload: ${e.message}');
    } catch (e) {
      debugPrint('💥 Unexpected error during image upload: $e');
      throw Exception('Error uploading image: $e');
    }
  }

  bool _isValidUrl(String urlString) {
    try {
      final uri = Uri.parse(urlString);
      return uri.hasAbsolutePath &&
          (uri.isScheme('http') || uri.isScheme('https'));
    } catch (e) {
      return false;
    }
  }
}
