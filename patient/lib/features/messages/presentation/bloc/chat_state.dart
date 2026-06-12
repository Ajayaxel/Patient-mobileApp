import '../../data/models/chat_message.dart';

abstract class ChatState {}

class ChatInitialState extends ChatState {}

class ChatLoadingState extends ChatState {}

class ChatHistorySuccessState extends ChatState {
  final List<ChatMessage> messages;
  ChatHistorySuccessState(this.messages);
}

class ChatFailureState extends ChatState {
  final String errorMessage;
  ChatFailureState(this.errorMessage);
}

class MessageSentSuccessState extends ChatState {
  final ChatMessage sentMessage;
  MessageSentSuccessState(this.sentMessage);
}
