import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../config/api_config.dart';
import '../../features/auth/data/models/sms_models.dart';

class AuthApiService {
  final Dio _dio;

  AuthApiService(this._dio);

  /// Exchange custom token for access and refresh tokens
  Future<ExchangeTokenResponse> exchangeToken(ExchangeTokenRequest request) async {
    try {
      if (kDebugMode) {
        print('🔄 Auth API: Exchanging custom token');
      }

      final response = await _dio.post(
        ApiEndpoints.exchangeToken,
        data: request.toJson(),
      );

      if (kDebugMode) {
        print('🔄 Auth API: Exchange token response: ${response.data}');
      }

      return ExchangeTokenResponse.fromJson(response.data);
    } on DioException catch (e) {
      if (kDebugMode) {
        print('❌ Auth API: Exchange token error: ${e.message}');
        print('❌ Auth API: Response data: ${e.response?.data}');
      }

      return ExchangeTokenResponse(
        success: false,
        error: e.response?.data['error'] ?? 'Failed to exchange token',
      );
    } catch (e) {
      if (kDebugMode) {
        print('❌ Auth API: Unexpected error: $e');
      }

      return const ExchangeTokenResponse(
        success: false,
        error: 'Unexpected error occurred',
      );
    }
  }
}
