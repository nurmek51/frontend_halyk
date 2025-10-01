import 'package:flutter/foundation.dart';

/// API Endpoints constants
class ApiEndpoints {
  // Auth endpoints
  static const String requestOtp = '/auth/request-otp';
  static const String verifyOtp = '/auth/verify-otp';
  static const String checkVerification = '/auth/check-verification';
  static const String refreshToken = '/auth/refresh-token';
  static const String exchangeToken = '/auth/exchange-token';

  // SMS Authentication endpoints
  static const String smsSendOtp = '/sms/send-otp';
  static const String smsVerifyOtp = '/sms/verify-otp';

  // Profile endpoints
  static const String createProfile = '/accounts/profile/';
  static const String getProfile = '/accounts/profile/me/';
  static const String updateProfile = '/accounts/profile/me/';
  static const String deleteProfile = '/accounts/profile/me/';
  static const String patchProfile = '/accounts/profile/me/';

  // Application endpoints
  static const String applications = '/applications/';
  static const String createApplication = '/applications/';
  static const String applicationsByStatus =
      '/applications/status/{status_value}/';
  static const String myApplications = '/applications/me/';
  static const String applicationById = '/applications/{application_id}/';
  static const String updateApplication = '/applications/{application_id}/';
  static const String patchApplication = '/applications/{application_id}/';
  static const String deleteApplication = '/applications/{application_id}/';
  static const String updateApplicationStatus =
      '/applications/{application_id}/status/';

  // Geolocation endpoints
  static const String geocode = '/geo/geocode';
  static const String reverseGeocode = '/geo/reverse-geocode';
  static const String autocomplete = '/geo/autocomplete';
  static const String geolocationAddress = '/geo/geolocation-address';

  // Default endpoints
  static const String root = '/';
  static const String health = '/health';
}

class ApiConfig {
  // Production API URL - backend работает на этом эндпоинте
  static const String _productionBaseUrl =
      'https://halyk-ambassador.rekassa.kz';
  static const String _developmentBaseUrl = 'http://localhost:8000';

  /// Получить базовый URL для API
  static String get baseUrl {
    // Проверяем переменную окружения из Docker build
    const apiUrl = String.fromEnvironment('API_URL');
    if (apiUrl.isNotEmpty) {
      if (kDebugMode) {
        print('🔧 Using API_URL from environment: $apiUrl');
      }
      return apiUrl;
    }

    // For mobile platforms (iOS, Android), always use production
    // For web in debug mode, use development server
    // For web in release mode, use production
    String selectedUrl;
    if (kDebugMode && kIsWeb) {
      selectedUrl = _developmentBaseUrl;
      if (kDebugMode) {
        print('🌐 Web Debug Mode: Using development URL: $selectedUrl');
      }
    } else {
      selectedUrl = _productionBaseUrl;
      if (kDebugMode) {
        if (kIsWeb) {
          print('🌐 Web Release Mode: Using production URL: $selectedUrl');
        } else {
          print('📱 Mobile Platform: Using production URL: $selectedUrl');
        }
      }
    }

    return selectedUrl;
  }

  /// Получить полный URL для API v1
  static String get apiV1Url => '$baseUrl/api';

  /// Получить IMAGEBAN API key из переменной окружения
  static String get imagebanApiKey {
    const key = String.fromEnvironment('IMAGEBAN_API_KEY');
    return key;
  }

  /// Таймауты для запросов
  static const int connectTimeout = 30000; // 30 seconds
  static const int receiveTimeout = 30000; // 30 seconds
  static const int sendTimeout = 30000; // 30 seconds

  /// Заголовки по умолчанию
  static Map<String, String> get defaultHeaders => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };
}
