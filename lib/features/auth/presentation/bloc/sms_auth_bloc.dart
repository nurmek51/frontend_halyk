import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/foundation.dart';
import '../../domain/usecases/send_sms_otp.dart';
import '../../domain/usecases/verify_sms_otp.dart';
import 'sms_auth_event.dart';
import 'sms_auth_state.dart';

class SmsAuthBloc extends Bloc<SmsAuthEvent, SmsAuthState> {
  final SendSmsOtp sendSmsOtp;
  final VerifySmsOtp verifySmsOtp;

  SmsAuthBloc({
    required this.sendSmsOtp, 
    required this.verifySmsOtp,
  }) : super(SmsAuthInitial()) {
    on<SendOtpRequested>(_onSendOtpRequested);
    on<VerifyOtpRequested>(_onVerifyOtpRequested);
    on<ResendSmsOtpRequested>(_onResendSmsOtpRequested);
  }

  Future<void> _onSendOtpRequested(
    SendOtpRequested event,
    Emitter<SmsAuthState> emit,
  ) async {
    emit(SmsAuthLoading());

    try {
      if (kDebugMode) {
        print('🔐 SMS Auth BLoC: Sending OTP to ${event.phoneNumber}');
      }

      final result = await sendSmsOtp(event.phoneNumber);

      if (result.success && result.hash != null) {
        if (kDebugMode) {
          print('✅ SMS Auth BLoC: OTP sent successfully');
        }
        emit(
          OtpSentSuccess(
            phoneNumber: event.phoneNumber,
            hash: result.hash!,
            message: result.message ?? 'OTP sent successfully',
          ),
        );
      } else {
        if (kDebugMode) {
          print('❌ SMS Auth BLoC: Failed to send OTP: ${result.error}');
        }
        emit(
          SmsAuthError(
            message: result.error ?? 'Failed to send OTP',
            phoneNumber: event.phoneNumber,
          ),
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ SMS Auth BLoC: Exception sending OTP: $e');
      }
      emit(
        SmsAuthError(
          message: 'Failed to send OTP: $e',
          phoneNumber: event.phoneNumber,
        ),
      );
    }
  }

  Future<void> _onVerifyOtpRequested(
    VerifyOtpRequested event,
    Emitter<SmsAuthState> emit,
  ) async {
    emit(SmsAuthLoading());

    try {
      if (kDebugMode) {
        print('🔐 SMS Auth BLoC: Verifying OTP for ${event.phoneNumber}');
      }

      final result = await verifySmsOtp(
        event.phoneNumber,
        event.hash,
        event.otpCode,
      );

      if (result.success && result.token != null) {
        if (kDebugMode) {
          print('✅ SMS Auth BLoC: OTP verified successfully');
        }
        emit(
          OtpVerifiedSuccess(
            phoneNumber: event.phoneNumber,
            token: result.token!,
            userData: result.userData ?? {},
          ),
        );
      } else {
        if (kDebugMode) {
          print('❌ SMS Auth BLoC: Failed to verify OTP: ${result.error}');
        }
        emit(
          SmsAuthError(
            message: result.error ?? 'Invalid OTP code',
            phoneNumber: event.phoneNumber,
          ),
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ SMS Auth BLoC: Exception verifying OTP: $e');
      }
      emit(
        SmsAuthError(
          message: 'Failed to verify OTP: $e',
          phoneNumber: event.phoneNumber,
        ),
      );
    }
  }

  Future<void> _onResendSmsOtpRequested(
    ResendSmsOtpRequested event,
    Emitter<SmsAuthState> emit,
  ) async {
    emit(SmsAuthLoading());

    try {
      if (kDebugMode) {
        print('🔐 SMS Auth BLoC: Resending OTP to ${event.phoneNumber}');
      }

      final result = await sendSmsOtp(event.phoneNumber);

      if (result.success && result.hash != null) {
        if (kDebugMode) {
          print('✅ SMS Auth BLoC: OTP resent successfully');
        }
        emit(
          OtpSentSuccess(
            phoneNumber: event.phoneNumber,
            hash: result.hash!,
            message: result.message ?? 'OTP sent successfully',
          ),
        );
      } else {
        if (kDebugMode) {
          print('❌ SMS Auth BLoC: Failed to resend OTP: ${result.error}');
        }
        emit(
          SmsAuthError(
            message: result.error ?? 'Failed to resend OTP',
            phoneNumber: event.phoneNumber,
          ),
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ SMS Auth BLoC: Exception resending OTP: $e');
      }
      emit(
        SmsAuthError(
          message: 'Failed to resend OTP: $e',
          phoneNumber: event.phoneNumber,
        ),
      );
    }
  }
}
