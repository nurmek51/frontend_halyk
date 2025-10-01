import '../entities/profile_entities.dart';
import '../repositories/auth_repository.dart';

class GetCities {
  final AuthRepository repository;

  GetCities(this.repository);

  Future<List<City>> call() async {
    return await repository.getCities();
  }
}
