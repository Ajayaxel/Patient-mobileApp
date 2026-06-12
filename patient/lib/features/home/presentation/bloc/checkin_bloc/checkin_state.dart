abstract class CheckInState {}

class CheckInInitialState extends CheckInState {}

class CheckInLoadingState extends CheckInState {}

class CheckInSuccessState extends CheckInState {
  final String message;
  final Map<String, dynamic> data;

  CheckInSuccessState({
    required this.message,
    required this.data,
  });
}

class CheckInFailureState extends CheckInState {
  final String error;

  CheckInFailureState({required this.error});
}
