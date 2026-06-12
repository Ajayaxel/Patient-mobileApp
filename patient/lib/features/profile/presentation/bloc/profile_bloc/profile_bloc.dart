import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../auth/data/services/auth_api_service.dart';
import 'profile_event.dart';
import 'profile_state.dart';

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  final AuthApiService _apiService;

  ProfileBloc({AuthApiService? apiService})
      : _apiService = apiService ?? AuthApiService(),
        super(ProfileInitialState()) {
    on<FetchProfileEvent>(_onFetchProfile);
  }

  Future<void> _onFetchProfile(
    FetchProfileEvent event,
    Emitter<ProfileState> emit,
  ) async {
    emit(ProfileLoadingState());
    try {
      final response = await _apiService.fetchProfile();
      
      final success = response['success'] as bool? ?? false;
      final dataMap = response['data'] as Map<String, dynamic>?;

      if (success && dataMap != null) {
        final profile = ProfileModel.fromJson(dataMap);
        emit(ProfileSuccessState(profile));
      } else {
        emit(ProfileFailureState(
          response['message'] as String? ?? 'Failed to load profile details.',
        ));
      }
    } catch (e) {
      emit(ProfileFailureState(
        e.toString().replaceAll('Exception: ', ''),
      ));
    }
  }
}
