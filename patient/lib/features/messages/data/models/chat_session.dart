import 'chat_message.dart';

class ChatSession {
  final String id;
  final String contactName;
  final String contactAvatar;
  final String contactRole; // e.g. "Therapist", "Psychiatrist", "Care Support"
  final bool isOnline;
  final String lastActive; // "Online", "Active 5m ago", "Offline"
  final List<ChatMessage> messages;
  final int unreadCount;

  const ChatSession({
    required this.id,
    required this.contactName,
    required this.contactAvatar,
    required this.contactRole,
    required this.isOnline,
    required this.lastActive,
    required this.messages,
    required this.unreadCount,
  });

  ChatMessage? get lastMessage => messages.isNotEmpty ? messages.last : null;

  ChatSession copyWith({
    String? id,
    String? contactName,
    String? contactAvatar,
    String? contactRole,
    bool? isOnline,
    String? lastActive,
    List<ChatMessage>? messages,
    int? unreadCount,
  }) {
    return ChatSession(
      id: id ?? this.id,
      contactName: contactName ?? this.contactName,
      contactAvatar: contactAvatar ?? this.contactAvatar,
      contactRole: contactRole ?? this.contactRole,
      isOnline: isOnline ?? this.isOnline,
      lastActive: lastActive ?? this.lastActive,
      messages: messages ?? this.messages,
      unreadCount: unreadCount ?? this.unreadCount,
    );
  }
}
