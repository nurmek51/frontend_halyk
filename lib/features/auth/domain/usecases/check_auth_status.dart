import '../entities/auth_entities.dart';
import '../repositories/auth_repository.dart';

class CheckAuthStatus {
  final AuthRepository repository;

  CheckAuthStatus(this.repository);

  Future<AuthContext?> call() async {
    return await repository.getStoredAuthContext();
  }
}
