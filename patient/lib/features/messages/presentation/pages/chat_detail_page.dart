import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:patient/core/theme/app_colors.dart';
import '../../data/models/chat_message.dart';
import '../../data/models/chat_session.dart';
import '../bloc/chat_bloc.dart';
import '../bloc/chat_event.dart';
import '../bloc/chat_state.dart';
import '../widgets/message_bubble.dart';
import '../widgets/chat_input.dart';

class ChatDetailPage extends StatefulWidget {
  final ChatSession session;
  final ValueChanged<ChatSession>? onSessionUpdated;

  const ChatDetailPage({
    super.key,
    required this.session,
    this.onSessionUpdated,
  });

  @override
  State<ChatDetailPage> createState() => _ChatDetailPageState();
}

class _ChatDetailPageState extends State<ChatDetailPage> {
  List<ChatMessage> _messages = [];
  bool _isInitialized = false;
  final ScrollController _scrollController = ScrollController();
  final bool _isDoctorTyping = false;

  @override
  void initState() {
    super.initState();
    // Initialize list with whatever history we have in the session card initially
    _messages = List.from(widget.session.messages);
    
    // Clear any local unreads
    for (int i = 0; i < _messages.length; i++) {
      if (!_messages[i].isMe && !_messages[i].isRead) {
        _messages[i] = _messages[i].copyWith(isRead: true);
      }
    }

    // Trigger marking messages read on backend
    context.read<ChatBloc>().add(MarkMessagesReadEvent(widget.session.id));

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _notifyParentUpdate();
      _scrollToBottom(animated: false);
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _notifyParentUpdate() {
    if (widget.onSessionUpdated != null) {
      final updatedSession = widget.session.copyWith(
        messages: _messages,
        unreadCount: 0,
      );
      widget.onSessionUpdated!(updatedSession);
    }
  }

  void _scrollToBottom({bool animated = true}) {
    if (_scrollController.hasClients) {
      if (animated) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent + 100, // extra buffer
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      } else {
        _scrollController.jumpTo(
          _scrollController.position.maxScrollExtent + 100,
        );
      }
    }
  }

  void _sendMessage(
    String text, {
    String? attachmentType,
    Map<String, dynamic>? attachmentData,
  }) {
    String apiContent = text;
    
    // Convert mood log attachments to clean readable content for text API
    if (attachmentType == 'mood_log' && attachmentData != null) {
      final feeling = attachmentData['feeling'] ?? 'Okay';
      final emoji = attachmentData['emoji'] ?? '😐';
      apiContent = 'Shared a mood check-in reflection: $feeling $emoji';
    }

    if (apiContent.trim().isEmpty) return;

    // Optimistic UI update: instantly show message in list
    final tempId = 'temp_${DateTime.now().millisecondsSinceEpoch}';
    final tempMsg = ChatMessage(
      id: tempId,
      senderId: 'patient',
      senderName: 'Aanya',
      text: text.isEmpty ? apiContent : text,
      timestamp: DateTime.now(),
      isMe: true,
      isRead: false,
      attachmentType: attachmentType,
      attachmentData: attachmentData,
    );

    setState(() {
      _messages.add(tempMsg);
    });

    _notifyParentUpdate();
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());

    // Dispatch SendMessageEvent
    context.read<ChatBloc>().add(SendMessageEvent(
      contactId: widget.session.id,
      content: apiContent,
    ));
  }

  void _shareMoodLog() {
    final moodData = {
      'feeling': 'Good',
      'emoji': '🙂',
      'dateText': 'Mon, 9:38 PM',
      'tags': ['sleep', 'outside'],
    };

    _sendMessage('', attachmentType: 'mood_log', attachmentData: moodData);
  }

  void _showCrisisModal() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text(
            'Emergency Support',
            style: TextStyle(
              fontFamily: 'Georgia',
              fontWeight: FontWeight.bold,
            ),
          ),
          content: const Text(
            'If you are experiencing a life-threatening crisis, please dial emergency services (911/112) or reach out to the nearest hospital immediately.',
            style: TextStyle(fontSize: 14, height: 1.4),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'Dismiss',
                style: TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showInfoModal() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Text(
            widget.session.contactName,
            style: const TextStyle(
              fontFamily: 'Georgia',
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Role: ${widget.session.contactRole}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'This chat window provides secure communication with your BMN care team. Responses are typical during clinic hours.',
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'Close',
                style: TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  String _getDateHeaderString(DateTime date) {
    final now = DateTime.now();
    final yesterday = DateTime.now().subtract(const Duration(days: 1));

    if (_isSameDay(date, now)) {
      return 'TODAY';
    } else if (_isSameDay(date, yesterday)) {
      return 'YESTERDAY';
    } else {
      final weekdays = ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'];
      final months = [
        'JAN',
        'FEB',
        'MAR',
        'APR',
        'MAY',
        'JUN',
        'JUL',
        'AUG',
        'SEP',
        'OCT',
        'NOV',
        'DEC',
      ];
      return '${weekdays[date.weekday - 1]}, ${date.day} ${months[date.month - 1]}';
    }
  }

  @override
  Widget build(BuildContext context) {
    // Dynamic clinical subtitle based on role
    String subTitleText = 'Clinical psychologist • BMN Connect';
    if (widget.session.contactRole.toLowerCase() == 'support') {
      subTitleText = 'Care support coordinator • BMN Connect';
    } else if (widget.session.contactRole.toLowerCase() == 'psychiatrist') {
      subTitleText = 'Consultant psychiatrist • BMN Connect';
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leadingWidth: 44,
        titleSpacing: 0,
        leading: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: const Icon(
            Icons.arrow_back_rounded,
            color: AppColors.textDark,
            size: 22,
          ),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              widget.session.contactName,
              style: const TextStyle(
                fontSize: 15.5,
                fontWeight: FontWeight.w700,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 2),
            Row(
              children: [
                if (widget.session.isOnline) ...[
                  Container(
                    width: 7,
                    height: 7,
                    decoration: const BoxDecoration(
                      color: Color(0xFF4CAF50),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 5),
                ],
                Text(
                  subTitleText,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textLight,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          Container(
            width: 34,
            height: 34,
            margin: const EdgeInsets.only(right: 14),
            decoration: const BoxDecoration(
              color: Color(0xFFF3F0EC),
              shape: BoxShape.circle,
            ),
            child: IconButton(
              padding: EdgeInsets.zero,
              icon: const Icon(
                Icons.info_outline_rounded,
                color: AppColors.textDark,
                size: 18,
              ),
              onPressed: _showInfoModal,
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Yellow Alert Warning Banner
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: const BoxDecoration(
              color: Color(0xFFFFFDF5),
              border: Border(
                bottom: BorderSide(color: Color(0xFFE5E2DE), width: 1.0),
                top: BorderSide(color: Color(0xFFE5E2DE), width: 1.0),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.access_time_outlined,
                  color: AppColors.textMuted,
                  size: 15,
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Replies within 24 hours · Not for urgent matters.',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textMuted,
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: _showCrisisModal,
                  child: const Text(
                    'Crisis?',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF1A2D7C),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Conversation message list
          Expanded(
            child: BlocConsumer<ChatBloc, ChatState>(
              listener: (context, state) {
                if (state is ChatHistorySuccessState) {
                  setState(() {
                    _messages = List.from(state.messages);
                    _isInitialized = true;
                  });
                  WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom(animated: false));
                } else if (state is MessageSentSuccessState) {
                  setState(() {
                    // Remove optimistic temporary message
                    _messages.removeWhere((m) => m.id.startsWith('temp_'));
                    // Add verified backend message if not already present
                    if (!_messages.any((m) => m.id == state.sentMessage.id)) {
                      _messages.add(state.sentMessage);
                    }
                  });
                  _notifyParentUpdate();
                  WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
                } else if (state is ChatFailureState) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(state.errorMessage)),
                  );
                }
              },
              builder: (context, state) {
                if (state is ChatLoadingState && !_isInitialized) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                if (state is ChatFailureState && !_isInitialized) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.error_outline_rounded,
                            color: Colors.redAccent,
                            size: 44,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Failed to load history: ${state.errorMessage}',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textDark,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            onPressed: () {
                              context.read<ChatBloc>().add(FetchChatHistoryEvent(widget.session.id));
                            },
                            child: const Text(
                              'Retry',
                              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  physics: const BouncingScrollPhysics(),
                  itemCount: _messages.length + (_isDoctorTyping ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index == _messages.length) {
                      // Typing Indicator Row
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          children: [
                            const SizedBox(width: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: Colors.grey.shade200),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    '${widget.session.contactName.split(" ").last} is typing',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  const SizedBox(
                                    width: 10,
                                    height: 10,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 1.5,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    final message = _messages[index];

                    // Show date headers if date changes from previous message
                    bool showDateHeader = false;
                    if (index == 0) {
                      showDateHeader = true;
                    } else {
                      final prevMessage = _messages[index - 1];
                      showDateHeader = !_isSameDay(
                        message.timestamp,
                        prevMessage.timestamp,
                      );
                    }

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (showDateHeader)
                          Center(
                            child: Container(
                              margin: const EdgeInsets.only(top: 14, bottom: 6),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF3F0EC),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                _getDateHeaderString(message.timestamp),
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textMuted,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),
                          ),
                        MessageBubble(message: message),
                      ],
                    );
                  },
                );
              },
            ),
          ),
          ChatInput(
            onSend: (text) => _sendMessage(text),
            onShareMoodLog: _shareMoodLog,
            onShareVoiceNote: () {},
          ),
        ],
      ),
    );
  }
}
