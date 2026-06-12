import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../auth/data/services/auth_api_service.dart';
import 'session_event.dart';
import 'session_state.dart';

class SessionBloc extends Bloc<SessionEvent, SessionState> {
  final AuthApiService _apiService;

  SessionBloc({AuthApiService? apiService})
      : _apiService = apiService ?? AuthApiService(),
        super(SessionInitialState()) {
    on<FetchNextSessionEvent>(_onFetchNextSession);
  }

  Future<void> _onFetchNextSession(
    FetchNextSessionEvent event,
    Emitter<SessionState> emit,
  ) async {
    emit(SessionLoadingState());
    try {
      final response = await _apiService.fetchNextSession();
      
      final success = response['success'] as bool? ?? false;
      
      if (success) {
        final dataMap = response['data'] as Map<String, dynamic>?;
        if (dataMap != null) {
          final session = SessionModel.fromJson(dataMap);
          emit(SessionSuccessState(session));
        } else {
          // data is null, meaning no upcoming session
          emit(SessionSuccessState(null));
        }
      } else {
        emit(SessionFailureState(
          response['message'] as String? ?? 'Failed to fetch upcoming session.',
        ));
      }
    } catch (e) {
      emit(SessionFailureState(
        e.toString().replaceAll('Exception: ', ''),
      ));
    }
  }
}
