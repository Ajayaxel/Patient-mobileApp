abstract class ChatEvent {}

class FetchChatHistoryEvent extends ChatEvent {
  final String contactId;
  FetchChatHistoryEvent(this.contactId);
}

class SendMessageEvent extends ChatEvent {
  final String contactId;
  final String content;
  SendMessageEvent({required this.contactId, required this.content});
}

class MarkMessagesReadEvent extends ChatEvent {
  final String contactId;
  MarkMessagesReadEvent(this.contactId);
}
