import '../../data/models/sms_models.dart';

abstract class SmsAuthRepository {
  Future<SendOtpResponse> sendOtp(String phoneNumber);
  Future<VerifyOtpResponse> verifyOtp(
    String phoneNumber,
    String hash,
    String otpCode,
  );
}
