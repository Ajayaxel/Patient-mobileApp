import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/services/local_storage_service.dart';
import '../../../data/services/auth_api_service.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthApiService _apiService;

  AuthBloc({AuthApiService? apiService})
      : _apiService = apiService ?? AuthApiService(),
        super(AuthInitialState()) {
    on<InitiateLoginEvent>(_onInitiateLogin);
    on<VerifyOtpEvent>(_onVerifyOtp);
    on<ResetAuthEvent>(_onResetAuth);
    on<CheckAuthStatusEvent>(_onCheckAuthStatus);
  }

  void _onCheckAuthStatus(CheckAuthStatusEvent event, Emitter<AuthState> emit) {
    if (LocalStorageService.hasToken()) {
      emit(AuthenticatedState());
    } else {
      emit(UnauthenticatedState());
    }
  }

  Future<void> _onInitiateLogin(InitiateLoginEvent event, Emitter<AuthState> emit) async {
    emit(AuthLoadingState());
    try {
      final mobileClean = event.mobile.replaceAll('+', '').replaceAll(' ', '');
      
      final response = await _apiService.initiateLogin(
        regId: event.regId,
        mobile: mobileClean,
        countryCode: event.countryCode,
      );

      final success = response['success'] as bool? ?? false;
      final message = response['message'] as String? ?? 'OTP sent successfully';

      if (success) {
        emit(OtpSentState(message: message));
      } else {
        emit(AuthFailureState(error: message));
      }
    } catch (e) {
      emit(AuthFailureState(error: e.toString().replaceAll('Exception: ', '')));
    }
  }

  Future<void> _onVerifyOtp(VerifyOtpEvent event, Emitter<AuthState> emit) async {
    emit(AuthLoadingState());
    try {
      final response = await _apiService.verifyOtp(
        regId: event.regId,
        otp: event.otp,
      );

      final success = response['success'] as bool? ?? false;

      if (success) {
        final data = response['data'] as Map<String, dynamic>?;
        if (data != null) {
          final accessToken = data['accessToken'] as String? ?? '';
          final refreshToken = data['refreshToken'] as String? ?? '';
          
          // Persistent token storage
          await LocalStorageService.saveTokens(
            accessToken: accessToken,
            refreshToken: refreshToken,
          );
        }
        emit(AuthSuccessState());
      } else {
        final message = response['message'] as String? ?? 'Verification failed';
        emit(AuthFailureState(error: message));
      }
    } catch (e) {
      emit(AuthFailureState(error: e.toString().replaceAll('Exception: ', '')));
    }
  }

  void _onResetAuth(ResetAuthEvent event, Emitter<AuthState> emit) {
    emit(AuthInitialState());
  }
}
