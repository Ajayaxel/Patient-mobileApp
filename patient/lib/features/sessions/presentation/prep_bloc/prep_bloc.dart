import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../auth/data/services/auth_api_service.dart';
import 'prep_event.dart';
import 'prep_state.dart';

class PrepBloc extends Bloc<PrepEvent, PrepState> {
  final AuthApiService _apiService;

  PrepBloc({AuthApiService? apiService})
      : _apiService = apiService ?? AuthApiService(),
        super(PrepInitialState()) {
    on<FetchPrepQuestionsEvent>(_onFetchPrepQuestions);
    on<SubmitPrepAnswersEvent>(_onSubmitPrepAnswers);
  }

  Future<void> _onFetchPrepQuestions(
    FetchPrepQuestionsEvent event,
    Emitter<PrepState> emit,
  ) async {
    emit(PrepLoadingState());
    try {
      final response = await _apiService.fetchPrepareInputs();
      final success = response['success'] as bool? ?? false;
      final data = response['data'] as List<dynamic>?;

      if (success && data != null) {
        emit(PrepLoadSuccessState(questions: data));
      } else {
        emit(PrepFailureState(errorMessage: 'Failed to retrieve questions from API'));
      }
    } catch (e) {
      emit(PrepFailureState(errorMessage: e.toString()));
    }
  }

  Future<void> _onSubmitPrepAnswers(
    SubmitPrepAnswersEvent event,
    Emitter<PrepState> emit,
  ) async {
    emit(PrepSubmittingState());
    try {
      final response = await _apiService.submitPrepareSessions(
        bookingId: event.bookingId,
        moodValue: event.moodValue,
        mindText: event.mindText,
        topicsToDiscuss: event.topicsToDiscuss,
        sharedWithDoctor: event.sharedWithDoctor,
      );
      final success = response['success'] as bool? ?? false;

      if (success) {
        emit(PrepSubmitSuccessState());
      } else {
        emit(PrepSubmitFailureState(errorMessage: 'API submission was not successful'));
      }
    } catch (e) {
      emit(PrepSubmitFailureState(errorMessage: e.toString()));
    }
  }
}
