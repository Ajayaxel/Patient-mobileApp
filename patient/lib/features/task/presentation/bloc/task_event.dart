abstract class TaskEvent {}

class FetchTasksEvent extends TaskEvent {}

class CompleteTaskEvent extends TaskEvent {
  final String taskId;

  CompleteTaskEvent(this.taskId);
}
