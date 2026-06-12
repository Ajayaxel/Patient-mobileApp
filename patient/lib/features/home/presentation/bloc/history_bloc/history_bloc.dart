import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../auth/data/services/auth_api_service.dart';
import 'history_event.dart';
import 'history_state.dart';

class HistoryBloc extends Bloc<HistoryEvent, HistoryState> {
  final AuthApiService _apiService;

  HistoryBloc(this._apiService) : super(HistoryInitialState()) {
    on<FetchHistoryEvent>((event, emit) async {
      emit(HistoryLoadingState());
      try {
        final res = await _apiService.fetchCheckInHistory(
          range: event.range,
          tag: event.tag,
        );
        if (res['success'] == true && res['data'] != null) {
          final historyData = HistoryModel.fromJson(res['data'] as Map<String, dynamic>);
          emit(HistorySuccessState(historyData));
        } else {
          emit(HistoryFailureState(res['message']?.toString() ?? 'Failed to load history'));
        }
      } catch (e) {
        emit(HistoryFailureState(e.toString().replaceAll('Exception: ', '')));
      }
    });
  }
}
