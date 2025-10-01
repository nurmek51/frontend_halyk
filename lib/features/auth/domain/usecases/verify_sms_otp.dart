import '../../data/models/sms_models.dart';
import '../repositories/sms_auth_repository.dart';

class VerifySmsOtp {
  final SmsAuthRepository repository;

  VerifySmsOtp(this.repository);

  Future<VerifyOtpResponse> call(
    String phoneNumber,
    String hash,
    String otpCode,
  ) async {
    return await repository.verifyOtp(phoneNumber, hash, otpCode);
  }
}
