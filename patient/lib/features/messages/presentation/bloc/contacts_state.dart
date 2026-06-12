import '../../data/models/chat_session.dart';

abstract class ContactsState {}

class ContactsInitialState extends ContactsState {}

class ContactsLoadingState extends ContactsState {}

class ContactsSuccessState extends ContactsState {
  final List<ChatSession> contacts;

  ContactsSuccessState({required this.contacts});
}

class ContactsFailureState extends ContactsState {
  final String errorMessage;

  ContactsFailureState(this.errorMessage);
}
