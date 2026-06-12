import '../../data/models/task_model.dart';

abstract class TaskState {}

class TaskInitialState extends TaskState {}

class TaskLoadingState extends TaskState {}

class TaskSuccessState extends TaskState {
  final List<TherapyPlanModel> plans;

  TaskSuccessState({required this.plans});
}

class TaskFailureState extends TaskState {
  final String errorMessage;

  TaskFailureState(this.errorMessage);
}
