import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../auth/data/services/auth_api_service.dart';
import '../../data/models/chat_message.dart';
import 'chat_event.dart';
import 'chat_state.dart';

class ChatBloc extends Bloc<ChatEvent, ChatState> {
  final AuthApiService _apiService;

  ChatBloc({AuthApiService? apiService})
      : _apiService = apiService ?? AuthApiService(),
        super(ChatInitialState()) {
    on<FetchChatHistoryEvent>(_onFetchChatHistory);
    on<SendMessageEvent>(_onSendMessage);
    on<MarkMessagesReadEvent>(_onMarkMessagesRead);
  }

  Future<void> _onFetchChatHistory(
    FetchChatHistoryEvent event,
    Emitter<ChatState> emit,
  ) async {
    emit(ChatLoadingState());
    try {
      final response = await _apiService.fetchChatHistory(event.contactId);
      final success = response['success'] as bool? ?? false;
      final data = response['data'] as List<dynamic>?;

      if (success && data != null) {
        final List<ChatMessage> messages = [];
        // The API returns newest message first or oldest first. 
        // We reverse it to show oldest first in ListView (since scroll controller scrolls to bottom).
        final reversedData = List.from(data.reversed);
        
        for (var item in reversedData) {
          if (item is! Map<String, dynamic>) continue;

          final id = item['id']?.toString() ?? '';
          final senderId = item['sender_id']?.toString() ?? '';
          final rawContent = item['encrypted_content']?.toString() ?? '';

          // Determine if message is sent by me (patient)
          final isMe = senderId != event.contactId;

          // Parse encrypted content or fallback if not possible
          String messageText = rawContent;
          try {
            if (rawContent.trim().startsWith('{')) {
              // It's encrypted JSON, so display placeholder "[Encrypted Message]"
              messageText = "[Encrypted Message]";
            }
          } catch (_) {}

          final createdAtStr = item['created_at']?.toString();
          DateTime timestamp = DateTime.now();
          if (createdAtStr != null) {
            try {
              timestamp = DateTime.parse(createdAtStr).toLocal();
            } catch (_) {}
          }

          final readAt = item['read_at'];
          final isRead = readAt != null;

          messages.add(
            ChatMessage(
              id: id,
              senderId: senderId,
              senderName: isMe ? 'Aanya' : 'Doctor',
              text: messageText,
              timestamp: timestamp,
              isMe: isMe,
              isRead: isRead,
            ),
          );
        }
        emit(ChatHistorySuccessState(messages));
      } else {
        emit(ChatFailureState(
          response['message'] as String? ?? 'Failed to fetch chat history.',
        ));
      }
    } catch (e) {
      emit(ChatFailureState(e.toString().replaceAll('Exception: ', '')));
    }
  }

  Future<void> _onSendMessage(
    SendMessageEvent event,
    Emitter<ChatState> emit,
  ) async {
    try {
      final response = await _apiService.sendMessage(
        recipientId: event.contactId,
        content: event.content,
        isEncrypted: true,
      );

      final success = response['success'] as bool? ?? false;
      final data = response['data'] as Map<String, dynamic>?;

      if (success && data != null) {
        final id = data['id']?.toString() ?? DateTime.now().millisecondsSinceEpoch.toString();
        final senderId = data['sender_id']?.toString() ?? 'patient';
        
        final createdAtStr = data['created_at']?.toString();
        DateTime timestamp = DateTime.now();
        if (createdAtStr != null) {
          try {
            timestamp = DateTime.parse(createdAtStr).toLocal();
          } catch (_) {}
        }

        final sentMessage = ChatMessage(
          id: id,
          senderId: senderId,
          senderName: 'Aanya',
          text: event.content, // Optimistically display the plaintext we just sent
          timestamp: timestamp,
          isMe: true,
          isRead: false,
        );

        emit(MessageSentSuccessState(sentMessage));
      } else {
        emit(ChatFailureState(
          response['message'] as String? ?? 'Failed to send message.',
        ));
      }
    } catch (e) {
      emit(ChatFailureState(e.toString().replaceAll('Exception: ', '')));
    }
  }

  Future<void> _onMarkMessagesRead(
    MarkMessagesReadEvent event,
    Emitter<ChatState> emit,
  ) async {
    try {
      await _apiService.markMessagesRead(event.contactId);
    } catch (_) {
      // Fail silently to prevent interrupting communication flow
    }
  }
}
