import '../../../../core/services/sms_api_service.dart';
import '../models/sms_models.dart';

abstract class SmsAuthRemoteDataSource {
  Future<SendOtpResponse> sendOtp(String phoneNumber);
  Future<VerifyOtpResponse> verifyOtp(
    String phoneNumber,
    String hash,
    String otpCode,
  );
}

class SmsAuthRemoteDataSourceImpl implements SmsAuthRemoteDataSource {
  final SmsApiService smsApiService;

  SmsAuthRemoteDataSourceImpl({required this.smsApiService});

  @override
  Future<SendOtpResponse> sendOtp(String phoneNumber) async {
    try {
      final request = SendOtpRequest(phone: phoneNumber);
      return await smsApiService.sendOtp(request);
    } catch (e) {
      throw Exception('Failed to send OTP: $e');
    }
  }

  @override
  Future<VerifyOtpResponse> verifyOtp(
    String phoneNumber,
    String hash,
    String otpCode,
  ) async {
    try {
      final request = VerifyOtpRequest(
        phone: phoneNumber,
        hash: hash,
        otp: otpCode,
      );
      return await smsApiService.verifyOtp(request);
    } catch (e) {
      throw Exception('Failed to verify OTP: $e');
    }
  }

}
