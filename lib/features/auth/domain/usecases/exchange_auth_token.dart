import '../../data/models/sms_models.dart';
import '../repositories/auth_repository.dart';

class ExchangeAuthToken {
  final AuthRepository repository;

  ExchangeAuthToken({required this.repository});

  Future<ExchangeTokenResponse> call(String customToken) async {
    return await repository.exchangeToken(customToken);
  }
}
