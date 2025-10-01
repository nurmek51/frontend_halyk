import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../injection_container.dart';
import '../../../../core/services/auth_service.dart';
import '../../domain/entities/auth_entities.dart';
import '../../domain/usecases/request_otp.dart';
import '../../domain/usecases/verify_otp.dart';
import '../../domain/usecases/send_sms_otp.dart';
import '../../domain/usecases/verify_sms_otp.dart';
import '../../domain/usecases/exchange_auth_token.dart';
import '../../domain/usecases/create_profile.dart';
import '../../domain/usecases/get_cities.dart';
import '../../domain/usecases/refresh_token.dart';
import '../../domain/usecases/check_auth_status.dart';
import '../../domain/usecases/check_user_profile.dart';
import '../../domain/usecases/get_profile_me.dart';
import '../../domain/usecases/update_profile.dart';
import '../../domain/usecases/save_tokens.dart';
import '../../data/models/auth_models.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final RequestOtp requestOtp;
  final VerifyOtp verifyOtp;
  final SendSmsOtp sendSmsOtp;
  final VerifySmsOtp verifySmsOtp;
  final ExchangeAuthToken exchangeAuthToken;
  final CreateProfile createProfile;
  final GetCities getCities;
  final RefreshToken refreshToken;
  final CheckAuthStatus checkAuthStatus;
  final CheckUserProfile checkUserProfile;
  final GetProfileMeUseCase getProfileMe;
  final UpdateProfile updateProfile;
  final SaveTokens saveTokens;

  bool _isRefreshingToken = false;
  String? _currentOtpHash; // Store hash for OTP verification

  AuthBloc({
    required this.requestOtp,
    required this.verifyOtp,
    required this.sendSmsOtp,
    required this.verifySmsOtp,
    required this.exchangeAuthToken,
    required this.createProfile,
    required this.getCities,
    required this.refreshToken,
    required this.checkAuthStatus,
    required this.checkUserProfile,
    required this.getProfileMe,
    required this.updateProfile,
    required this.saveTokens,
  }) : super(AuthInitial()) {
    on<RequestOtpEvent>(_onRequestOtp);
    on<VerifyOtpEvent>(_onVerifyOtp);
    on<ResendOtpEvent>(_onResendOtp);
    on<CreateProfileEvent>(_onCreateProfile);
    on<LoadCitiesEvent>(_onLoadCities);
    on<CheckAuthStatusEvent>(_onCheckAuthStatus);
    on<RefreshTokenEvent>(_onRefreshToken);
    on<LogoutEvent>(_onLogout);
    on<CheckUserProfileEvent>(_onCheckUserProfile);
    on<GetProfileMeEvent>(_onGetProfileMe);
    on<UpdateProfileEvent>(_onUpdateProfile);
  }

  Future<void> _onRequestOtp(
    RequestOtpEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    try {
      if (kDebugMode) {
        print('🔐 Auth BLoC: Requesting OTP for ${event.phoneNumber}');
      }

      final result = await sendSmsOtp(event.phoneNumber);

      if (result.success && result.hash != null) {
        _currentOtpHash = result.hash;
        if (kDebugMode) {
          print('✅ Auth BLoC: OTP sent successfully');
        }
        emit(OtpSent(event.phoneNumber));
      } else {
        if (kDebugMode) {
          print('❌ Auth BLoC: Failed to send OTP: ${result.error}');
        }
        emit(AuthError(result.error ?? 'Failed to send OTP'));
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Auth BLoC: Exception sending OTP: $e');
      }
      emit(AuthError('Failed to send OTP: $e'));
    }
  }

  Future<void> _onVerifyOtp(
    VerifyOtpEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    try {
      if (_currentOtpHash == null) {
        emit(
          OtpError(
            message: 'No OTP session found. Please request OTP again.',
            phoneNumber: event.phoneNumber,
          ),
        );
        return;
      }

      if (kDebugMode) {
        print('🔐 Auth BLoC: Verifying OTP for ${event.phoneNumber}');
      }

      final result = await verifySmsOtp(
        event.phoneNumber,
        _currentOtpHash!,
        event.otpCode,
      );

      if (result.success && result.token != null) {
        if (kDebugMode) {
          print('✅ Auth BLoC: OTP verified successfully, exchanging token...');
        }

        // Exchange the custom token for access and refresh tokens
        try {
          final exchangeResult = await exchangeAuthToken(result.token!);

          if (exchangeResult.success &&
              exchangeResult.accessToken != null &&
              exchangeResult.refreshToken != null) {
            if (kDebugMode) {
              print('✅ Auth BLoC: Token exchange successful');
            }

            // Save the proper access and refresh tokens
            final authTokens = AuthTokensModel(
              accessToken: exchangeResult.accessToken!,
              refreshToken: exchangeResult.refreshToken!,
              accountId: result.userData?['account_id'] ?? event.phoneNumber,
              phoneNumber: event.phoneNumber,
            );

            final authContext = AuthContext(
              accountId: authTokens.accountId ?? event.phoneNumber,
              phoneNumber: event.phoneNumber,
              tokens: authTokens,
            );

            // Save tokens with proper expiration
            await saveTokens(authTokens);

            // Also save to auth service with expiration info
            final authService = sl<AuthService>();
            await authService.saveAuthContext(
              authContext,
              expiresIn: exchangeResult.expiresIn,
            );

            // Check if user profile exists
            try {
              final profileExists = await checkUserProfile(
                authTokens.accountId ?? event.phoneNumber,
              );
              if (profileExists) {
                // Profile exists, load profile data and navigate to menu
                emit(ProfileMeLoading());
                try {
                  final profile = await getProfileMe();
                  emit(ProfileMeLoaded(profile));
                } catch (e) {
                  // If profile loading fails but profile exists, still show user as authenticated
                  emit(UserProfileExists(authContext));
                }
              } else {
                // Profile doesn't exist or 401 unauthorized - navigate to profile creation
                emit(UserProfileNotFound(authContext));
              }
            } catch (e) {
              if (kDebugMode) {
                print(
                  '❌ Auth BLoC: Error checking profile during OTP verification: $e',
                );
              }
              // If profile check fails, assume profile needs to be created
              emit(UserProfileNotFound(authContext));
            }
          } else {
            // Token exchange failed
            if (kDebugMode) {
              print(
                '❌ Auth BLoC: Token exchange failed: ${exchangeResult.error}',
              );
            }
            emit(
              OtpError(
                message: exchangeResult.error ?? 'Failed to exchange token',
                phoneNumber: event.phoneNumber,
              ),
            );
          }
        } catch (e) {
          // Token exchange exception
          if (kDebugMode) {
            print('❌ Auth BLoC: Exception during token exchange: $e');
          }
          emit(
            OtpError(
              message: 'Failed to exchange token: $e',
              phoneNumber: event.phoneNumber,
            ),
          );
        }
      } else {
        if (kDebugMode) {
          print('❌ Auth BLoC: Failed to verify OTP: ${result.error}');
        }
        emit(
          OtpError(
            message: result.error ?? 'Invalid OTP code',
            phoneNumber: event.phoneNumber,
          ),
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Auth BLoC: Exception verifying OTP: $e');
      }
      emit(OtpError(message: e.toString(), phoneNumber: event.phoneNumber));
    }
  }

  Future<void> _onResendOtp(
    ResendOtpEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    try {
      if (kDebugMode) {
        print('🔐 Auth BLoC: Resending OTP to ${event.phoneNumber}');
      }

      final result = await sendSmsOtp(event.phoneNumber);

      if (result.success && result.hash != null) {
        _currentOtpHash = result.hash;
        if (kDebugMode) {
          print('✅ Auth BLoC: OTP resent successfully');
        }
        emit(OtpSent(event.phoneNumber));
      } else {
        if (kDebugMode) {
          print('❌ Auth BLoC: Failed to resend OTP: ${result.error}');
        }
        emit(AuthError(result.error ?? 'Failed to resend OTP'));
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Auth BLoC: Exception resending OTP: $e');
      }
      emit(AuthError('Failed to resend OTP: $e'));
    }
  }

  Future<void> _onCreateProfile(
    CreateProfileEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    try {
      await createProfile(event.profileData);
      // After profile creation, get the current auth context and load profile data
      final authContext = await checkAuthStatus();
      if (authContext != null) {
        // Load profile data immediately after creation
        emit(ProfileMeLoading());
        try {
          final profile = await getProfileMe();
          emit(ProfileMeLoaded(profile));
        } catch (e) {
          // If profile loading fails, still show user as authenticated
          emit(UserProfileExists(authContext));
        }
      } else {
        emit(Unauthenticated());
      }
    } catch (e) {
      emit(ProfileError(e.toString()));
    }
  }

  Future<void> _onLoadCities(
    LoadCitiesEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    try {
      final cities = await getCities();
      emit(CitiesLoaded(cities));
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  Future<void> _onCheckAuthStatus(
    CheckAuthStatusEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    try {
      final authContext = await checkAuthStatus();
      if (authContext != null) {
        // User has valid tokens, check if they have a profile by calling profile/me
        try {
          final profileExists = await checkUserProfile(authContext.accountId);
          if (profileExists) {
            // Load profile data immediately after authentication
            emit(ProfileMeLoading());
            try {
              final profile = await getProfileMe();
              emit(ProfileMeLoaded(profile));
            } catch (e) {
              // If profile loading fails, still show user as authenticated
              emit(UserProfileExists(authContext));
            }
          } else {
            // Profile doesn't exist or 401 unauthorized - redirect to profile creation
            emit(UserProfileNotFound(authContext));
          }
        } catch (e) {
          if (kDebugMode) {
            print('❌ Auth BLoC: Error checking profile in auth status: $e');
          }
          // If any error occurs during profile check, assume profile needs to be created
          emit(UserProfileNotFound(authContext));
        }
      } else {
        emit(Unauthenticated());
      }
    } catch (e) {
      emit(Unauthenticated());
    }
  }

  Future<void> _onRefreshToken(
    RefreshTokenEvent event,
    Emitter<AuthState> emit,
  ) async {
    // Prevent multiple simultaneous refresh requests
    if (_isRefreshingToken) {
      return;
    }

    _isRefreshingToken = true;

    try {
      final currentContext = await checkAuthStatus();
      if (currentContext != null) {
        // Validate that we have a refresh token
        if (currentContext.tokens.refreshToken.isEmpty) {
          emit(Unauthenticated());
          return;
        }

        final newTokens = await refreshToken(
          currentContext.tokens.refreshToken,
        );

        final updatedContext = AuthContext(
          accountId: currentContext.accountId,
          phoneNumber: currentContext.phoneNumber,
          tokens: newTokens,
        );

        // Maintain current profile state when refreshing tokens
        // DO NOT refetch profile data - it should only be fetched once on app start
        if (state is ProfileMeLoaded) {
          // Keep existing profile data, just update the auth context if needed
          final currentProfile = (state as ProfileMeLoaded).profile;
          emit(ProfileMeLoaded(currentProfile));
        } else if (state is UserProfileExists) {
          emit(UserProfileExists(updatedContext));
        } else if (state is UserProfileNotFound) {
          emit(UserProfileNotFound(updatedContext));
        }
      } else {
        emit(Unauthenticated());
      }
    } catch (e) {
      // Don't emit Unauthenticated on refresh failure - keep current state
      // The AuthInterceptor will handle retrying failed requests
    } finally {
      _isRefreshingToken = false;
    }
  }

  Future<void> _onLogout(LogoutEvent event, Emitter<AuthState> emit) async {
    // Clear tokens will be handled by auth service
    emit(Unauthenticated());
  }

  Future<void> _onCheckUserProfile(
    CheckUserProfileEvent event,
    Emitter<AuthState> emit,
  ) async {
    try {
      final authContext = await checkAuthStatus();
      if (authContext != null) {
        final profileExists = await checkUserProfile(event.accountId);
        if (profileExists) {
          emit(UserProfileExists(authContext));
        } else {
          // Profile doesn't exist or 401 unauthorized - redirect to profile creation
          emit(UserProfileNotFound(authContext));
        }
      } else {
        emit(Unauthenticated());
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Auth BLoC: Error in _onCheckUserProfile: $e');
      }
      // On any error, assume profile needs to be created if user is authenticated
      final authContext = await checkAuthStatus();
      if (authContext != null) {
        emit(UserProfileNotFound(authContext));
      } else {
        emit(Unauthenticated());
      }
    }
  }

  Future<void> _onGetProfileMe(
    GetProfileMeEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(ProfileMeLoading());
    try {
      final profile = await getProfileMe();
      emit(ProfileMeLoaded(profile));
    } catch (e) {
      // Check if it's a 401 unauthorized error
      if (e.toString().contains('Неавторизован') ||
          e.toString().contains('401')) {
        // User is authenticated but profile doesn't exist - redirect to profile creation
        final authContext = await checkAuthStatus();
        if (authContext != null) {
          emit(UserProfileNotFound(authContext));
        } else {
          emit(Unauthenticated());
        }
      } else {
        emit(ProfileMeError(e.toString()));
      }
    }
  }

  Future<void> _onUpdateProfile(
    UpdateProfileEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(ProfileMeLoading());
    try {
      await updateProfile(event.profileData);
      final profile = await getProfileMe();
      emit(ProfileMeLoaded(profile));
    } catch (e) {
      emit(ProfileMeError(e.toString()));
    }
  }
}
