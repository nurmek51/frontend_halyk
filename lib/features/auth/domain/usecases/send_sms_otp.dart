import '../../data/models/sms_models.dart';
import '../repositories/sms_auth_repository.dart';

class SendSmsOtp {
  final SmsAuthRepository repository;

  SendSmsOtp(this.repository);

  Future<SendOtpResponse> call(String phoneNumber) async {
    return await repository.sendOtp(phoneNumber);
  }
}
