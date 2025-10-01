import '../entities/profile_entities.dart';
import '../repositories/auth_repository.dart';

class CreateProfile {
  final AuthRepository repository;

  CreateProfile(this.repository);

  Future<void> call(ProfileData profileData) async {
    await repository.createProfile(profileData);
  }
}
