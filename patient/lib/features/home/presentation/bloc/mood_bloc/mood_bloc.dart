import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../auth/data/services/auth_api_service.dart';
import 'mood_event.dart';
import 'mood_state.dart';

class MoodBloc extends Bloc<MoodEvent, MoodState> {
  final AuthApiService _apiService;

  MoodBloc({AuthApiService? apiService})
      : _apiService = apiService ?? AuthApiService(),
        super(MoodInitialState()) {
    on<FetchMoodOptionsEvent>(_onFetchMoodOptions);
  }

  Future<void> _onFetchMoodOptions(
    FetchMoodOptionsEvent event,
    Emitter<MoodState> emit,
  ) async {
    emit(MoodLoadingState());
    try {
      final response = await _apiService.fetchMoodOptions();
      
      final success = response['success'] as bool? ?? false;
      final dataMap = response['data'] as Map<String, dynamic>?;

      if (success && dataMap != null) {
        final options = MoodOptionsModel.fromJson(dataMap);
        emit(MoodSuccessState(options));
      } else {
        emit(MoodFailureState(
          response['message'] as String? ?? 'Failed to load mood options.',
        ));
      }
    } catch (e) {
      emit(MoodFailureState(
        e.toString().replaceAll('Exception: ', ''),
      ));
    }
  }
}
