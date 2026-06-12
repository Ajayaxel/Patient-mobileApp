import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../auth/data/services/auth_api_service.dart';
import '../../data/models/chat_message.dart';
import '../../data/models/chat_session.dart';
import 'contacts_event.dart';
import 'contacts_state.dart';

class ContactsBloc extends Bloc<ContactsEvent, ContactsState> {
  final AuthApiService _apiService;

  ContactsBloc({AuthApiService? apiService})
      : _apiService = apiService ?? AuthApiService(),
        super(ContactsInitialState()) {
    on<FetchContactsEvent>(_onFetchContacts);
  }

  Future<void> _onFetchContacts(
    FetchContactsEvent event,
    Emitter<ContactsState> emit,
  ) async {
    emit(ContactsLoadingState());
    try {
      final response = await _apiService.fetchContacts();
      final success = response['success'] as bool? ?? false;
      final data = response['data'] as List<dynamic>?;

      if (success && data != null) {
        final List<ChatSession> contacts = [];
        for (var item in data) {
          if (item is! Map<String, dynamic>) continue;

          final id = item['id']?.toString() ?? '';
          final name = item['name']?.toString() ?? '';
          final avatar = item['avatar']?.toString() ?? '';
          
          // Format role: therapist -> Therapist, support -> Support, psychiatrist -> Psychiatrist
          final rawRole = item['role']?.toString() ?? 'therapist';
          String role = 'Therapist';
          if (rawRole.toLowerCase() == 'support') {
            role = 'Support';
          } else if (rawRole.toLowerCase() == 'psychiatrist') {
            role = 'Psychiatrist';
          } else if (rawRole.isNotEmpty) {
            role = rawRole[0].toUpperCase() + rawRole.substring(1).toLowerCase();
          }

          final online = item['online'] as bool? ?? false;
          final unreadCount = item['unreadCount'] as int? ?? 0;
          final lastMessageAt = item['lastMessageAt'] as int?;

          // Format lastActive status
          String lastActive = 'Offline';
          if (online) {
            lastActive = 'Online';
          } else if (lastMessageAt != null && lastMessageAt > 0) {
            final lastMsgTime = DateTime.fromMillisecondsSinceEpoch(lastMessageAt);
            final difference = DateTime.now().difference(lastMsgTime);
            if (difference.inMinutes < 60) {
              lastActive = 'Active ${difference.inMinutes}m ago';
            } else if (difference.inHours < 24) {
              lastActive = 'Active ${difference.inHours}h ago';
            } else {
              lastActive = 'Active ${difference.inDays}d ago';
            }
          }

          // Build dummy last message if lastMessageAt is present
          final List<ChatMessage> messages = [];
          if (lastMessageAt != null && lastMessageAt > 0) {
            messages.add(
              ChatMessage(
                id: 'dummy_$id',
                senderId: 'doctor',
                senderName: name,
                text: '', // Empty text is handled gracefully by ChatCard returning "No messages yet" with timestamp
                timestamp: DateTime.fromMillisecondsSinceEpoch(lastMessageAt),
                isMe: false,
                isRead: true,
              ),
            );
          }

          contacts.add(
            ChatSession(
              id: id,
              contactName: name,
              contactAvatar: avatar,
              contactRole: role,
              isOnline: online,
              lastActive: lastActive,
              messages: messages,
              unreadCount: unreadCount,
            ),
          );
        }

        emit(ContactsSuccessState(contacts: contacts));
      } else {
        emit(ContactsFailureState(
          response['message'] as String? ?? 'Failed to load contacts.',
        ));
      }
    } catch (e) {
      emit(ContactsFailureState(
        e.toString().replaceAll('Exception: ', ''),
      ));
    }
  }
}
