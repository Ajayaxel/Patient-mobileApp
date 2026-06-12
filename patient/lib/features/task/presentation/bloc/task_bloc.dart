import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/repositories/task_repository.dart';
import 'task_event.dart';
import 'task_state.dart';

class TaskBloc extends Bloc<TaskEvent, TaskState> {
  final TaskRepository _repository;

  TaskBloc({TaskRepository? repository})
      : _repository = repository ?? TaskRepository(),
        super(TaskInitialState()) {
    on<FetchTasksEvent>(_onFetchTasks);
    on<CompleteTaskEvent>(_onCompleteTask);
  }

  Future<void> _onFetchTasks(
    FetchTasksEvent event,
    Emitter<TaskState> emit,
  ) async {
    emit(TaskLoadingState());
    try {
      final plans = await _repository.fetchTasks();
      emit(TaskSuccessState(plans: plans));
    } catch (e) {
      emit(TaskFailureState(e.toString().replaceAll('Exception: ', '')));
    }
  }

  void _onCompleteTask(
    CompleteTaskEvent event,
    Emitter<TaskState> emit,
  ) {
    final currentState = state;
    if (currentState is TaskSuccessState) {
      final updatedPlans = currentState.plans.map((plan) {
        final updatedTasks = plan.tasks.map((task) {
          if (task.id == event.taskId) {
            return task.copyWith(
              status: 'completed',
              currentStatus: 'completed',
              completedAt: DateTime.now(),
            );
          }
          return task;
        }).toList();
        return plan.copyWith(tasks: updatedTasks);
      }).toList();
      emit(TaskSuccessState(plans: updatedPlans));
    }
  }
}
