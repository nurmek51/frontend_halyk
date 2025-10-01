import '../entities/auth_entities.dart';
import '../repositories/auth_repository.dart';

class SaveTokens {
  final AuthRepository repository;

  SaveTokens(this.repository);

  Future<void> call(AuthTokens tokens) async {
    return await repository.saveTokens(tokens);
  }
}
