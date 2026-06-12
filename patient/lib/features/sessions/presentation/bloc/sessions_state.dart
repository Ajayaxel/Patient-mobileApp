abstract class SessionsState {}

class SessionsInitialState extends SessionsState {}

class SessionsLoadingState extends SessionsState {}

class SessionsSuccessState extends SessionsState {
  final List<dynamic> upcomingSessions;
  final List<dynamic> pastSessions;

  SessionsSuccessState({
    required this.upcomingSessions,
    required this.pastSessions,
  });
}

class SessionsFailureState extends SessionsState {
  final String errorMessage;

  SessionsFailureState(this.errorMessage);
}
