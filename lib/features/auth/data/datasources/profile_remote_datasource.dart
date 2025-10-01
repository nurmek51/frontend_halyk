import 'package:dio/dio.dart';
import '../../../../core/config/api_config.dart';
import '../models/profile_models.dart';

abstract class ProfileRemoteDataSource {
  Future<void> createProfile(ProfileDataModel profileData);
  Future<List<CityModel>> getCities();
  Future<ProfileDataModel> getUserProfile(String accountId);
  Future<UserProfileModel> getProfileMe();
  Future<UserProfileModel> updateProfile(ProfileDataModel profileData);
}

class ProfileRemoteDataSourceImpl implements ProfileRemoteDataSource {
  final Dio dio;

  ProfileRemoteDataSourceImpl({required this.dio});

  @override
  Future<void> createProfile(ProfileDataModel profileData) async {
    try {
      await dio.post(ApiEndpoints.createProfile, data: profileData.toJson());
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  @override
  Future<List<CityModel>> getCities() async {
    // For now return mock data based on Figma design
    await Future.delayed(
      const Duration(milliseconds: 500),
    ); // Simulate network delay

    return [
      const CityModel(id: '1', name: 'Астана'),
      const CityModel(id: '2', name: 'Алматы'),
      const CityModel(id: '3', name: 'Абай'),
      const CityModel(id: '4', name: 'Акколь'),
      const CityModel(id: '5', name: 'Аксай'),
      const CityModel(id: '6', name: 'Аксу'),
      const CityModel(id: '7', name: 'Актау'),
      const CityModel(id: '8', name: 'Актобе'),
      const CityModel(id: '9', name: 'Алатау'),
      const CityModel(id: '10', name: 'Алга'),
      const CityModel(id: '11', name: 'Алтай'),
      const CityModel(id: '12', name: 'Арал'),
      const CityModel(id: '13', name: 'Аркалык'),
    ];
  }

  @override
  Future<ProfileDataModel> getUserProfile(String accountId) async {
    try {
      final response = await dio.get(ApiEndpoints.getProfile);
      return ProfileDataModel.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  @override
  Future<UserProfileModel> getProfileMe() async {
    try {
      final response = await dio.get(ApiEndpoints.getProfile);
      return UserProfileModel.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  @override
  Future<UserProfileModel> updateProfile(ProfileDataModel profileData) async {
    // Add validation to ensure address_query is not empty
    if (profileData.addressQuery.isEmpty) {
      throw Exception('Address query cannot be empty');
    }

    try {
      final response = await dio.put(
        ApiEndpoints.updateProfile,
        data: profileData.toJson(),
      );

      final result = UserProfileModel.fromJson(response.data);
      return result;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Exception _handleError(DioException e) {
    switch (e.response?.statusCode) {
      case 400:
        return Exception('Неверный формат данных');
      case 401:
        return Exception('Неавторизован');
      case 404:
        return Exception('Профиль не найден');
      case 422:
        return Exception('Данные не прошли валидацию');
      case 500:
        return Exception('Ошибка сервера');
      default:
        return Exception('Ошибка сети');
    }
  }
}
