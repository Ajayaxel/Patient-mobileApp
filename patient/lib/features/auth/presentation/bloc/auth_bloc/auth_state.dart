import 'package:flutter/foundation.dart';

@immutable
abstract class AuthState {}

class AuthInitialState extends AuthState {}

class AuthLoadingState extends AuthState {}

class OtpSentState extends AuthState {
  final String message;

  OtpSentState({required this.message});
}

class AuthSuccessState extends AuthState {}

class AuthFailureState extends AuthState {
  final String error;

  AuthFailureState({required this.error});
}

class AuthenticatedState extends AuthState {}

class UnauthenticatedState extends AuthState {}
