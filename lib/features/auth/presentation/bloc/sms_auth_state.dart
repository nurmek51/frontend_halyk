import 'package:equatable/equatable.dart';

abstract class SmsAuthState extends Equatable {
  const SmsAuthState();

  @override
  List<Object?> get props => [];
}

class SmsAuthInitial extends SmsAuthState {}

class SmsAuthLoading extends SmsAuthState {}

class OtpSentSuccess extends SmsAuthState {
  final String phoneNumber;
  final String hash;
  final String message;

  const OtpSentSuccess({
    required this.phoneNumber,
    required this.hash,
    required this.message,
  });

  @override
  List<Object> get props => [phoneNumber, hash, message];
}

class OtpVerifiedSuccess extends SmsAuthState {
  final String phoneNumber;
  final String token;
  final Map<String, dynamic> userData;

  const OtpVerifiedSuccess({
    required this.phoneNumber,
    required this.token,
    required this.userData,
  });

  @override
  List<Object> get props => [phoneNumber, token, userData];
}

class SmsAuthError extends SmsAuthState {
  final String message;
  final String? phoneNumber;

  const SmsAuthError({required this.message, this.phoneNumber});

  @override
  List<Object?> get props => [message, phoneNumber];
}
