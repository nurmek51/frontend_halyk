import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:app_tracking_transparency/app_tracking_transparency.dart';
import 'package:halyk_ambassador_client/features/auth/presentation/pages/phone_input_page.dart';
import 'package:halyk_ambassador_client/features/auth/presentation/pages/menu_page.dart';
import 'package:halyk_ambassador_client/features/auth/presentation/pages/profile_creation_page.dart';
import 'package:halyk_ambassador_client/features/auth/presentation/pages/otp_verification_page.dart';

import 'core/theme/app_theme.dart';
import 'core/services/auth_service.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/auth/presentation/bloc/auth_event.dart';
import 'features/auth/presentation/bloc/auth_state.dart';
import 'injection_container.dart' as di;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Add error handling for initialization
  try {
    print('🚀 Starting Halyk Ambassador App...');
    print('🌐 Environment: ${kDebugMode ? "Development" : "Production"}');

    await di.initializeDependencies();
    print('✅ App initialization completed');
    runApp(const MyApp());
  } catch (e, stackTrace) {
    print('❌ Failed to initialize app: $e');
    print('Stack trace: $stackTrace');

    // Run a simplified version without dependencies for debugging
    runApp(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const CircularProgressIndicator(),
                const SizedBox(height: 16),
                const Text(
                  'Halyk Ambassador',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Mabry Pro',
                    fontFamilyFallback: ['Ubuntu', 'Arial', 'sans-serif'],
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Initializing...',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey,
                    fontFamily: 'Mabry Pro',
                    fontFamilyFallback: ['Ubuntu', 'Arial', 'sans-serif'],
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Error: ${e.toString()}',
                  style: const TextStyle(fontSize: 12, color: Colors.red),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    // For all platforms, try to restart the app by re-initializing
                    main();
                  },
                  child: const Text('Restart'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  void initState() {
    super.initState();
    // Request ATT permission after the first frame is rendered
    if (Platform.isIOS) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _requestTrackingPermission();
      });
    }
  }

  Future<void> _requestTrackingPermission() async {
    try {
      final status = await AppTrackingTransparency.trackingAuthorizationStatus;
      print('Current ATT status: $status');

      if (status == TrackingStatus.notDetermined) {
        await Future.delayed(const Duration(milliseconds: 500));
        
        final newStatus = await AppTrackingTransparency.requestTrackingAuthorization();
        print('ATT permission requested, new status: $newStatus');
      }
    } catch (e) {
      print('Failed to request tracking authorization: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => di.sl<AuthBloc>()..add(CheckAuthStatusEvent()),
      child: MaterialApp(
        title: 'Halyk Ambassador',
        theme: AppTheme.theme,
        home: const AuthWrapper(),
      ),
    );
  }
}

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> with WidgetsBindingObserver {
  Timer? _refreshTimer;
  bool _isRefreshingToken = false;
  DateTime? _lastRefreshTime;
  late StreamSubscription<AuthState> _authStateSubscription;
  bool _refreshFailed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _startTokenRefreshTimer();
    _authStateSubscription = context.read<AuthBloc>().stream.listen((state) {
      if (state is AuthError) {
        _refreshFailed = true;
        _refreshTimer?.cancel();
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _refreshTimer?.cancel();
    _refreshTimer = null;
    _authStateSubscription.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);

    if (state == AppLifecycleState.resumed &&
        !_isRefreshingToken &&
        !_refreshFailed &&
        _lastRefreshTime != null &&
        DateTime.now().difference(_lastRefreshTime!).inMinutes >= 5) {
      _refreshToken();
    }
  }

  void _startTokenRefreshTimer() {
    // Cancel any existing timer
    _refreshTimer?.cancel();

    // Refresh token every 25 minutes (tokens usually expire in 30 minutes)
    _refreshTimer = Timer.periodic(const Duration(minutes: 25), (timer) {
      if (mounted && !_isRefreshingToken) {
        _refreshToken();
      }
    });
  }

  Future<void> _refreshToken() async {
    if (_isRefreshingToken || _refreshFailed) {
      return;
    }

    // Check if we have a valid refresh token (skip for SMS auth)
    final refreshToken = await di.sl<AuthService>().getRefreshToken();
    if (refreshToken == null || refreshToken == 'sms_refresh_token') {
      // No refresh token or SMS token, skip refresh
      _isRefreshingToken = false;
      return;
    }

    _isRefreshingToken = true;
    _lastRefreshTime = DateTime.now();

    try {
      // Dispatch the refresh event
      context.read<AuthBloc>().add(RefreshTokenEvent());

      // Wait for the token refresh to complete or timeout
      await Future.delayed(const Duration(seconds: 90));
    } catch (e) {
      // Handle refresh token error (e.g., log out the user)
      _refreshFailed = true;
      print('❌ Refresh token failed: $e');
      // Optionally, navigate to login or show a message
    } finally {
      // Reset the flag after completion or timeout
      if (mounted) {
        _isRefreshingToken = false;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        if (state is AuthLoading ||
            state is AuthInitial ||
            state is ProfileMeLoading) {
          return const Scaffold(
            backgroundColor: Color(0xFFF1F2F1),
            body: Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF35645B)),
              ),
            ),
          );
        } else if (state is ProfileMeError) {
          // Handle profile loading error - check if it's auth related
          if (state.message.contains('Неавторизован') ||
              state.message.contains('401')) {
            // 401 error means user is authenticated but profile doesn't exist
            // This should already be handled by AuthBloc, but as fallback redirect to phone input
            return const PhoneInputPage();
          } else {
            // Other profile errors - redirect to login
            return const PhoneInputPage();
          }
        } else if (state is ProfileMeLoaded || state is UserProfileExists) {
          return const MenuPage();
        } else if (state is UserProfileNotFound) {
          return ProfileCreationPage(authContext: state.authContext);
        } else if (state is OtpSent) {
          return OtpVerificationPage(phoneNumber: state.phoneNumber);
        } else if (state is OtpError) {
          return OtpVerificationPage(phoneNumber: state.phoneNumber);
        } else {
          // Unauthenticated or other states
          return const PhoneInputPage();
        }
      },
    );
  }
}
