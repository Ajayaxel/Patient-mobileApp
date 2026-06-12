import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../auth/data/services/auth_api_service.dart';
import 'checkin_event.dart';
import 'checkin_state.dart';

class CheckInBloc extends Bloc<CheckInEvent, CheckInState> {
  final AuthApiService _apiService;

  CheckInBloc({AuthApiService? apiService})
      : _apiService = apiService ?? AuthApiService(),
        super(CheckInInitialState()) {
    on<SubmitCheckInEvent>(_onSubmitCheckIn);
  }

  Future<void> _onSubmitCheckIn(
    SubmitCheckInEvent event,
    Emitter<CheckInState> emit,
  ) async {
    emit(CheckInLoadingState());
    try {
      final response = await _apiService.submitCheckIn(
        feeling: event.feeling,
        note: event.note,
        tags: event.tags,
        shared: event.shared,
      );

      final success = response['success'] as bool? ?? false;
      final message = response['message'] as String? ?? 'Check-in submitted successfully';
      final dataMap = response['data'] as Map<String, dynamic>? ?? {};

      if (success) {
        emit(CheckInSuccessState(message: message, data: dataMap));
      } else {
        emit(CheckInFailureState(
          error: response['message'] as String? ?? 'Failed to submit check-in.',
        ));
      }
    } catch (e) {
      emit(CheckInFailureState(
        error: e.toString().replaceAll('Exception: ', ''),
      ));
    }
  }
}
