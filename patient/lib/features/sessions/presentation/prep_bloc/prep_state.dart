abstract class PrepState {}

class PrepInitialState extends PrepState {}

class PrepLoadingState extends PrepState {}

class PrepLoadSuccessState extends PrepState {
  final List<dynamic> questions;

  PrepLoadSuccessState({required this.questions});
}

class PrepFailureState extends PrepState {
  final String errorMessage;

  PrepFailureState({required this.errorMessage});
}

class PrepSubmittingState extends PrepState {}

class PrepSubmitSuccessState extends PrepState {}

class PrepSubmitFailureState extends PrepState {
  final String errorMessage;

  PrepSubmitFailureState({required this.errorMessage});
}
