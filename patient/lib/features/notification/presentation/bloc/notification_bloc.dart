import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/repositories/notification_repository.dart';
import 'notification_event.dart';
import 'notification_state.dart';

class NotificationBloc extends Bloc<NotificationEvent, NotificationState> {
  final NotificationRepository repository;

  NotificationBloc(this.repository) : super(NotificationInitialState()) {
    on<FetchNotificationsEvent>(_onFetchNotifications);
    on<MarkAllNotificationsReadEvent>(_onMarkAllRead);
  }

  Future<void> _onFetchNotifications(
    FetchNotificationsEvent event,
    Emitter<NotificationState> emit,
  ) async {
    emit(NotificationLoadingState());
    try {
      final notifications = await repository.fetchNotifications();
      emit(NotificationSuccessState(notifications));
    } catch (e) {
      emit(NotificationFailureState(e.toString().replaceAll('Exception: ', '')));
    }
  }

  Future<void> _onMarkAllRead(
    MarkAllNotificationsReadEvent event,
    Emitter<NotificationState> emit,
  ) async {
    try {
      final success = await repository.markAllNotificationsRead();
      if (success) {
        // Fetch fresh list after successfully marking all as read
        final notifications = await repository.fetchNotifications();
        emit(NotificationSuccessState(notifications));
      }
    } catch (e) {
      // Keep existing success state if possible, or emit failure
      if (state is NotificationSuccessState) {
        // Don't override success state with failure, just let the state remain
      } else {
        emit(NotificationFailureState(e.toString().replaceAll('Exception: ', '')));
      }
    }
  }
}
