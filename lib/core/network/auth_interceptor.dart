import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/auth_service.dart';

class AuthInterceptor extends Interceptor {
  final SharedPreferences sharedPreferences;
  final AuthService authService;
  final Dio dio;

  AuthInterceptor({
    required this.sharedPreferences,
    required this.authService,
    required this.dio,
  });

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    // Allow explicit opt-out for requests that must not be modified by this interceptor
    if (options.extra['skipAuthInterceptor'] == true) {
      // Always add Content-Type for JSON requests even if skipping auth header
      options.headers['Content-Type'] = 'application/json';
      handler.next(options);
      return;
    }

    // Skip adding authorization header for auth endpoints (login, refresh-token, etc.) and SMS endpoints
    if (!options.path.startsWith('/api/auth/') &&
        !options.path.startsWith('/api/sms/')) {
      // Add authorization header for authenticated endpoints
      if (_requiresAuth(options.path)) {
        final accessToken = sharedPreferences.getString('access_token');
        // Respect explicit intent to not have Authorization header: if caller set Authorization to null, do not overwrite it
        final hasExplicitNullAuth =
            options.headers.containsKey('Authorization') &&
            options.headers['Authorization'] == null;
        if (accessToken != null && !hasExplicitNullAuth) {
          options.headers['Authorization'] = 'Bearer $accessToken';
        }
      }
    }

    // Always add Content-Type for JSON requests
    options.headers['Content-Type'] = 'application/json';

    handler.next(options);
  }

  bool _requiresAuth(String path) {
    return !path.startsWith('/api/auth/') && !path.startsWith('/api/sms/');
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    // Skip token refresh for auth endpoints (login, refresh-token, etc.) and SMS endpoints
    if (err.requestOptions.path.startsWith('/api/auth/') ||
        err.requestOptions.path.startsWith('/api/sms/')) {
      handler.next(err);
      return;
    }

    // Handle token refresh on 401 errors for protected endpoints
    if (err.response?.statusCode == 401 &&
        _requiresAuth(err.requestOptions.path)) {
      try {
        final refreshToken = await authService.getRefreshToken();
        if (refreshToken != null) {
          // Try to refresh the token. Mark this request to skip this interceptor so we don't re-add Authorization header.
          final response = await dio.post(
            '/auth/refresh-token',
            data: {'refresh_token': refreshToken},
            options: Options(
              headers: {
                'Content-Type': 'application/json',
                // Explicitly remove any authorization header for refresh requests
                'Authorization': null,
              },
              extra: {'skipAuthInterceptor': true},
              receiveTimeout: const Duration(seconds: 60), // Increased timeout
            ),
          );

          if (response.statusCode == 200) {
            final newAccessToken = response.data['access_token'];
            final newRefreshToken = response.data['refresh_token'];

            // Save new tokens
            await sharedPreferences.setString('access_token', newAccessToken);
            await sharedPreferences.setString('refresh_token', newRefreshToken);

            // Retry the original request with new token
            final originalRequest = err.requestOptions;
            originalRequest.headers['Authorization'] = 'Bearer $newAccessToken';

            final retryResponse = await dio.fetch(originalRequest);
            return handler.resolve(retryResponse);
          }
        }
      } catch (e) {
        // Token refresh failed, clear auth and redirect to login
        await authService.clearAuth();
      }
    }

    handler.next(err);
  }
}
