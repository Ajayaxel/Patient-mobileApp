class ChatMessage {
  final String id;
  final String senderId;
  final String senderName;
  final String text;
  final DateTime timestamp;
  final bool isMe;
  final bool isRead;
  final String? attachmentType; // e.g. 'mood_log'
  final Map<String, dynamic>? attachmentData; // e.g. {'feeling': 'Ok', 'emoji': '😐', 'note': 'Reflection...', 'tags': ['Calm']}

  const ChatMessage({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.text,
    required this.timestamp,
    required this.isMe,
    this.isRead = true,
    this.attachmentType,
    this.attachmentData,
  });

  ChatMessage copyWith({
    String? id,
    String? senderId,
    String? senderName,
    String? text,
    DateTime? timestamp,
    bool? isMe,
    bool? isRead,
    String? attachmentType,
    Map<String, dynamic>? attachmentData,
  }) {
    return ChatMessage(
      id: id ?? this.id,
      senderId: senderId ?? this.senderId,
      senderName: senderName ?? this.senderName,
      text: text ?? this.text,
      timestamp: timestamp ?? this.timestamp,
      isMe: isMe ?? this.isMe,
      isRead: isRead ?? this.isRead,
      attachmentType: attachmentType ?? this.attachmentType,
      attachmentData: attachmentData ?? this.attachmentData,
    );
  }
}
