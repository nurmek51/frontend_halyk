import 'package:equatable/equatable.dart';

abstract class SmsAuthEvent extends Equatable {
  const SmsAuthEvent();

  @override
  List<Object> get props => [];
}

class SendOtpRequested extends SmsAuthEvent {
  final String phoneNumber;

  const SendOtpRequested(this.phoneNumber);

  @override
  List<Object> get props => [phoneNumber];
}

class VerifyOtpRequested extends SmsAuthEvent {
  final String phoneNumber;
  final String hash;
  final String otpCode;

  const VerifyOtpRequested({
    required this.phoneNumber,
    required this.hash,
    required this.otpCode,
  });

  @override
  List<Object> get props => [phoneNumber, hash, otpCode];
}

class ResendSmsOtpRequested extends SmsAuthEvent {
  final String phoneNumber;

  const ResendSmsOtpRequested(this.phoneNumber);

  @override
  List<Object> get props => [phoneNumber];
}

