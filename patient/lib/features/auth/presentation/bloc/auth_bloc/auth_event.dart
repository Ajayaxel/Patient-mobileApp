import 'package:flutter/foundation.dart';

@immutable
abstract class AuthEvent {}

class InitiateLoginEvent extends AuthEvent {
  final String regId;
  final String mobile;
  final String countryCode;

  InitiateLoginEvent({
    required this.regId,
    required this.mobile,
    required this.countryCode,
  });
}

class VerifyOtpEvent extends AuthEvent {
  final String regId;
  final String otp;

  VerifyOtpEvent({
    required this.regId,
    required this.otp,
  });
}

class ResetAuthEvent extends AuthEvent {}

class CheckAuthStatusEvent extends AuthEvent {}
