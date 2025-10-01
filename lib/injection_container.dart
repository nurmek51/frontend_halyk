import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/config/api_config.dart';
import 'core/network/auth_interceptor.dart';
import 'core/services/auth_service.dart';
import 'core/services/image_upload_service.dart';
import 'core/services/sms_api_service.dart';
import 'core/services/auth_api_service.dart';
import 'features/auth/data/datasources/auth_remote_datasource.dart';
import 'features/auth/data/datasources/profile_remote_datasource.dart';
import 'features/auth/data/datasources/sms_auth_remote_datasource.dart';
import 'features/auth/data/repositories/auth_repository_impl.dart';
import 'features/auth/data/repositories/sms_auth_repository_impl.dart';
import 'features/auth/domain/repositories/auth_repository.dart';
import 'features/auth/domain/repositories/sms_auth_repository.dart' as sms_repo;
import 'features/auth/domain/usecases/request_otp.dart';
import 'features/auth/domain/usecases/verify_otp.dart';
import 'features/auth/domain/usecases/send_sms_otp.dart';
import 'features/auth/domain/usecases/verify_sms_otp.dart';
import 'features/auth/domain/usecases/exchange_auth_token.dart';
import 'features/auth/domain/usecases/create_profile.dart';
import 'features/auth/domain/usecases/get_cities.dart';
import 'features/auth/domain/usecases/refresh_token.dart';
import 'features/auth/domain/usecases/check_auth_status.dart';
import 'features/auth/domain/usecases/check_user_profile.dart';
import 'features/auth/domain/usecases/get_profile_me.dart';
import 'features/auth/domain/usecases/update_profile.dart';
import 'features/auth/domain/usecases/save_tokens.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/auth/presentation/bloc/sms_auth_bloc.dart';

// Application imports
import 'features/applications/data/datasources/application_remote_datasource.dart';
import 'features/applications/data/repositories/application_repository_impl.dart';
import 'features/applications/domain/repositories/application_repository.dart';
import 'features/applications/domain/usecases/create_application.dart';
import 'features/applications/domain/usecases/get_user_applications.dart';
import 'features/applications/domain/usecases/geocode_address.dart';
import 'features/applications/domain/usecases/get_geolocation_address.dart';
import 'features/applications/presentation/bloc/application_bloc.dart';

final GetIt sl = GetIt.instance;

Future<void> initializeDependencies() async {
  // Load environment variables with comprehensive error handling
  try {
    await dotenv.load(fileName: '.env');
    print('✅ Environment variables loaded from .env file');
  } catch (e) {
    print('⚠️  Could not load .env file: $e. Using ApiConfig defaults.');
    // Continue without .env file - ApiConfig will handle fallbacks
  }

  try {
    // External dependencies
    final sharedPreferences = await SharedPreferences.getInstance();
    sl.registerLazySingleton(() => sharedPreferences);

    // Test API configuration
    print('📡 API Configuration:');
    print('   Base URL: ${ApiConfig.baseUrl}');
    print('   API v1 URL: ${ApiConfig.apiV1Url}');

    // Auth Service
    sl.registerLazySingleton(() => AuthService(sl()));

    // SMS API Service
    sl.registerLazySingleton<SmsApiService>(() => SmsApiService(sl()));

    // Auth API Service
    sl.registerLazySingleton<AuthApiService>(() => AuthApiService(sl()));

    // Image Upload Service
    sl.registerLazySingleton<ImageUploadService>(() => ImageBanUploadService());

    // Dio
    final dio = Dio();
    dio.options.baseUrl = ApiConfig.apiV1Url;
    dio.options.connectTimeout = const Duration(
      milliseconds: ApiConfig.connectTimeout,
    );
    dio.options.receiveTimeout = const Duration(
      milliseconds: ApiConfig.receiveTimeout,
    );
    dio.options.sendTimeout = const Duration(
      milliseconds: ApiConfig.sendTimeout,
    );
    dio.options.headers.addAll(ApiConfig.defaultHeaders);

    // Add debug logging for API calls
    if (kDebugMode) {
      print('🔗 HTTP Client Configuration:');
      print('   Base URL: ${dio.options.baseUrl}');
      print('   Timeouts: ${dio.options.connectTimeout}ms');
    }

    // Add logging interceptor in debug mode
    if (kDebugMode) {
      dio.interceptors.add(
        LogInterceptor(
          request: true,
          requestBody: false,
          responseBody: false,
          requestHeader: false,
          responseHeader: false,
          error: true,
          logPrint: (obj) {
            // Custom logging to show only URLs and status
            final message = obj.toString();
            if (message.contains('REQUEST')) {
              final lines = message.split('\n');
              for (final line in lines) {
                if (line.contains('uri:') || line.contains('method:')) {
                  print('📡 $line');
                }
              }
            } else if (message.contains('RESPONSE')) {
              final lines = message.split('\n');
              for (final line in lines) {
                if (line.contains('uri:') || line.contains('statusCode:')) {
                  print('📡 $line');
                }
              }
            } else if (message.contains('ERROR')) {
              print('❌ API Error: $message');
            }
          },
        ),
      );
    }

    // Add auth interceptor
    dio.interceptors.add(
      AuthInterceptor(
        sharedPreferences: sharedPreferences,
        authService: sl(),
        dio: dio,
      ),
    );

    sl.registerLazySingleton(() => dio);

    // Data Sources
    sl.registerLazySingleton<AuthRemoteDataSource>(
      () => AuthRemoteDataSourceImpl(dio: sl(), authApiService: sl()),
    );

    sl.registerLazySingleton<ProfileRemoteDataSource>(
      () => ProfileRemoteDataSourceImpl(dio: sl()),
    );

    sl.registerLazySingleton<SmsAuthRemoteDataSource>(
      () => SmsAuthRemoteDataSourceImpl(smsApiService: sl()),
    );

    // Repositories
    sl.registerLazySingleton<AuthRepository>(
      () => AuthRepositoryImpl(
        remoteDataSource: sl(),
        profileRemoteDataSource: sl(),
        sharedPreferences: sl(),
      ),
    );

    sl.registerLazySingleton<sms_repo.SmsAuthRepository>(
      () => SmsAuthRepositoryImpl(remoteDataSource: sl()),
    );

    // Use Cases
    sl.registerLazySingleton(() => RequestOtp(sl()));
    sl.registerLazySingleton(() => VerifyOtp(sl()));
    sl.registerLazySingleton(() => SendSmsOtp(sl()));
    sl.registerLazySingleton(() => VerifySmsOtp(sl()));
    sl.registerLazySingleton(() => ExchangeAuthToken(repository: sl()));
    sl.registerLazySingleton(() => CreateProfile(sl()));
    sl.registerLazySingleton(() => GetCities(sl()));
    sl.registerLazySingleton(() => RefreshToken(sl()));
    sl.registerLazySingleton(() => CheckAuthStatus(sl()));
    sl.registerLazySingleton(() => CheckUserProfile(sl()));
    sl.registerLazySingleton(() => GetProfileMeUseCase(sl()));
    sl.registerLazySingleton(() => UpdateProfile(sl()));
    sl.registerLazySingleton(() => SaveTokens(sl()));

    // Application Data Sources
    sl.registerLazySingleton<ApplicationRemoteDataSource>(
      () => ApplicationRemoteDataSourceImpl(dio: sl()),
    );

    // Application Repositories
    sl.registerLazySingleton<ApplicationRepository>(
      () => ApplicationRepositoryImpl(remoteDataSource: sl()),
    );

    // Application Use Cases
    sl.registerLazySingleton(() => CreateApplication(sl()));
    sl.registerLazySingleton(() => GetUserApplications(sl()));
    sl.registerLazySingleton(() => GeocodeAddress(sl()));
    sl.registerLazySingleton(() => GetGeolocationAddress(sl()));

    // BLoC
    sl.registerFactory(
      () => AuthBloc(
        requestOtp: sl(),
        verifyOtp: sl(),
        sendSmsOtp: sl(),
        verifySmsOtp: sl(),
        exchangeAuthToken: sl(),
        createProfile: sl(),
        getCities: sl(),
        refreshToken: sl(),
        checkAuthStatus: sl(),
        checkUserProfile: sl(),
        getProfileMe: sl(),
        updateProfile: sl(),
        saveTokens: sl(),
      ),
    );

    sl.registerFactory(
      () => SmsAuthBloc(
        sendSmsOtp: sl(),
        verifySmsOtp: sl(),
      ),
    );

    sl.registerFactory(
      () => ApplicationBloc(
        createApplication: sl(),
        getUserApplications: sl(),
        geocodeAddress: sl(),
        getGeolocationAddress: sl(),
        imageUploadService: sl(),
      ),
    );

    print('✅ All dependencies initialized successfully');
  } catch (e, stackTrace) {
    print('❌ Failed to initialize dependencies: $e');
    print('Stack trace: $stackTrace');
    rethrow;
  }
}
