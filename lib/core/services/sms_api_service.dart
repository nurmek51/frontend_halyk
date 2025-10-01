import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../config/api_config.dart';
import '../../features/auth/data/models/sms_models.dart';

class SmsApiService {
  final Dio _dio;

  SmsApiService(this._dio);

  /// Отправить OTP код на телефон
  Future<SendOtpResponse> sendOtp(SendOtpRequest request) async {
    try {
      if (kDebugMode) {
        print('📱 SMS API: Sending OTP to ${request.phone}');
      }

      final response = await _dio.post(
        ApiEndpoints.smsSendOtp,
        data: request.toJson(),
      );

      if (kDebugMode) {
        print('📱 SMS API: Send OTP response: ${response.data}');
      }

      return SendOtpResponse.fromJson(response.data);
    } on DioException catch (e) {
      if (kDebugMode) {
        print('❌ SMS API: Send OTP error: ${e.message}');
        print('❌ SMS API: Response data: ${e.response?.data}');
      }

      return SendOtpResponse(
        success: false,
        error: e.response?.data['error'] ?? 'Failed to send OTP',
      );
    } catch (e) {
      if (kDebugMode) {
        print('❌ SMS API: Unexpected error: $e');
      }

      return const SendOtpResponse(
        success: false,
        error: 'Unexpected error occurred',
      );
    }
  }

  /// Проверить OTP код
  Future<VerifyOtpResponse> verifyOtp(VerifyOtpRequest request) async {
    try {
      if (kDebugMode) {
        print('📱 SMS API: Verifying OTP for ${request.phone}');
      }

      final response = await _dio.post(
        ApiEndpoints.smsVerifyOtp,
        data: request.toJson(),
      );

      if (kDebugMode) {
        print('📱 SMS API: Verify OTP response: ${response.data}');
      }

      return VerifyOtpResponse.fromJson(response.data);
    } on DioException catch (e) {
      if (kDebugMode) {
        print('❌ SMS API: Verify OTP error: ${e.message}');
        print('❌ SMS API: Response data: ${e.response?.data}');
      }

      return VerifyOtpResponse(
        success: false,
        error: e.response?.data['error'] ?? 'Failed to verify OTP',
      );
    } catch (e) {
      if (kDebugMode) {
        print('❌ SMS API: Unexpected error: $e');
      }

      return const VerifyOtpResponse(
        success: false,
        error: 'Unexpected error occurred',
      );
    }
  }

}
