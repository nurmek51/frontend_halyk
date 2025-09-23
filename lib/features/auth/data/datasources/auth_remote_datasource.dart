import 'package:dio/dio.dart';
import '../models/auth_models.dart';

abstract class AuthRemoteDataSource {
  Future<void> requestOtp(OtpRequestModel request);
  Future<AuthTokensModel> verifyOtp(OtpVerificationModel verification);
  Future<AuthTokensModel> refreshToken(String refreshToken);
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final Dio dio;

  AuthRemoteDataSourceImpl({required this.dio});

  @override
  Future<void> requestOtp(OtpRequestModel request) async {
    try {
      await dio.post('/api/auth/request-otp', data: request.toJson());
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  @override
  Future<AuthTokensModel> verifyOtp(OtpVerificationModel verification) async {
    try {
      final response = await dio.post(
        '/api/auth/verify-otp',
        data: verification.toJson(),
      );

      // Check if OTP verification was successful
      final isVerified = response.data['is_verified'] as bool?;
      final tokens = response.data['tokens'];

      if (isVerified != true || tokens == null) {
        // Verification failed
        final message =
            response.data['message'] as String? ?? 'Invalid OTP code';
        throw Exception(message);
      }

      return AuthTokensModel.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  @override
  Future<AuthTokensModel> refreshToken(String token) async {
    try {
      print('🔄 Making refresh token request...');
      // Use longer timeout for refresh token requests and ensure no auth header
      final response = await dio.post(
        '/api/auth/refresh-token',
        data: {'refresh_token': token},
        options: Options(
          receiveTimeout: const Duration(seconds: 60), // Increased timeout
          sendTimeout: const Duration(seconds: 30),
          headers: {
            'Content-Type': 'application/json',
            // Explicitly remove any authorization header for refresh requests
            'Authorization': null,
          },
        ),
      );

      print('✅ Refresh token response received');
      return AuthTokensModel.fromJson(response.data);
    } on DioException catch (e) {
      print('❌ Refresh token request failed: ${e.message}');
      throw _handleError(e);
    }
  }

  Exception _handleError(DioException e) {
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.sendTimeout) {
      return Exception(
        'Превышено время ожидания. Проверьте подключение к интернету',
      );
    } else if (e.type == DioExceptionType.connectionError) {
      return Exception('Ошибка подключения. Проверьте подключение к интернету');
    }

    switch (e.response?.statusCode) {
      case 400:
        return Exception('Неверный формат данных. Проверьте введенные данные');
      case 401:
        return Exception('Неверный код подтверждения');
      case 403:
        return Exception('Доступ запрещен');
      case 404:
        return Exception('Сервис временно недоступен');
      case 429:
        return Exception('Слишком много попыток. Попробуйте позже');
      case 500:
        return Exception('Внутренняя ошибка сервера. Попробуйте позже');
      case 502:
      case 503:
      case 504:
        return Exception('Сервис временно недоступен. Попробуйте позже');
      default:
        return Exception('Произошла ошибка. Попробуйте еще раз');
    }
  }
}
