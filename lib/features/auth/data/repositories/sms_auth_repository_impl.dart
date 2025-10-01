import '../datasources/sms_auth_remote_datasource.dart';
import '../models/sms_models.dart';
import '../../domain/repositories/sms_auth_repository.dart';

class SmsAuthRepositoryImpl implements SmsAuthRepository {
  final SmsAuthRemoteDataSource remoteDataSource;

  SmsAuthRepositoryImpl({required this.remoteDataSource});

  @override
  Future<SendOtpResponse> sendOtp(String phoneNumber) async {
    return await remoteDataSource.sendOtp(phoneNumber);
  }

  @override
  Future<VerifyOtpResponse> verifyOtp(
    String phoneNumber,
    String hash,
    String otpCode,
  ) async {
    return await remoteDataSource.verifyOtp(phoneNumber, hash, otpCode);
  }

}
