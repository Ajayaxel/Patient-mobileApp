import '../../data/models/notification_model.dart';

abstract class NotificationState {}

class NotificationInitialState extends NotificationState {}

class NotificationLoadingState extends NotificationState {}

class NotificationSuccessState extends NotificationState {
  final List<NotificationModel> notifications;

  NotificationSuccessState(this.notifications);
}

class NotificationFailureState extends NotificationState {
  final String errorMessage;

  NotificationFailureState(this.errorMessage);
}
