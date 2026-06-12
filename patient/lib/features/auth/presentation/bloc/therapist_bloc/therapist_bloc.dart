import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/services/auth_api_service.dart';
import 'therapist_event.dart';
import 'therapist_state.dart';

class TherapistBloc extends Bloc<TherapistEvent, TherapistState> {
  final AuthApiService _apiService;

  TherapistBloc({AuthApiService? apiService})
      : _apiService = apiService ?? AuthApiService(),
        super(TherapistInitialState()) {
    on<FetchTherapistDetailsEvent>(_onFetchTherapistDetails);
  }

  Future<void> _onFetchTherapistDetails(
    FetchTherapistDetailsEvent event,
    Emitter<TherapistState> emit,
  ) async {
    emit(TherapistLoadingState());
    try {
      final response = await _apiService.fetchMyDoctors();
      
      final success = response['success'] as bool? ?? false;
      final dataList = response['data'] as List<dynamic>?;

      if (success && dataList != null && dataList.isNotEmpty) {
        final doctorMap = dataList[0] as Map<String, dynamic>;
        final doctor = DoctorModel.fromJson(doctorMap);
        emit(TherapistSuccessState(doctor: doctor));
      } else {
        emit(TherapistFailureState(
          error: response['message'] as String? ?? 'No therapist found.',
        ));
      }
    } catch (e) {
      emit(TherapistFailureState(
        error: e.toString().replaceAll('Exception: ', ''),
      ));
    }
  }
}
