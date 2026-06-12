// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:patient/core/theme/app_colors.dart';
import '../../data/models/chat_session.dart';
import '../bloc/contacts_bloc.dart';
import '../bloc/contacts_event.dart';
import '../bloc/contacts_state.dart';
import '../bloc/chat_bloc.dart';
import '../bloc/chat_event.dart';
import '../widgets/chat_card.dart';
import 'chat_detail_page.dart';

class MessagesPage extends StatefulWidget {
  const MessagesPage({super.key});

  @override
  State<MessagesPage> createState() => _MessagesPageState();
}

class _MessagesPageState extends State<MessagesPage> {
  List<ChatSession> _sessions = [];
  bool _isInitialized = false;
  String _searchQuery = '';
  String _selectedFilter = 'All'; // 'All', 'Therapists', 'Support'

  @override
  void initState() {
    super.initState();
    // Trigger load of contacts from the API
    context.read<ContactsBloc>().add(FetchContactsEvent());
  }

  List<ChatSession> _getFilteredSessions() {
    return _sessions.where((session) {
      // 1. Search Query Filter
      final matchSearch = session.contactName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          session.contactRole.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          session.messages.any((m) => m.text.toLowerCase().contains(_searchQuery.toLowerCase()));

      // 2. Chip Filter
      bool matchChip = true;
      if (_selectedFilter == 'Therapists') {
        matchChip = session.contactRole == 'Therapist' || session.contactRole == 'Psychiatrist';
      } else if (_selectedFilter == 'Support') {
        matchChip = session.contactRole == 'Support';
      }

      return matchSearch && matchChip;
    }).toList();
  }

  void _updateSessionState(ChatSession updatedSession) {
    setState(() {
      final index = _sessions.indexWhere((s) => s.id == updatedSession.id);
      if (index != -1) {
        _sessions[index] = updatedSession;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: BlocConsumer<ContactsBloc, ContactsState>(
          listener: (context, state) {
            if (state is ContactsSuccessState) {
              setState(() {
                _sessions = List.from(state.contacts);
                _isInitialized = true;
              });
            }
          },
          builder: (context, state) {
            if (state is ContactsLoadingState && !_isInitialized) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            if (state is ContactsFailureState && !_isInitialized) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.error_outline_rounded,
                        color: Colors.redAccent,
                        size: 48,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Failed to load chats: ${state.errorMessage}',
                        style: const TextStyle(
                          fontSize: 15,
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
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                        ),
                        onPressed: () {
                          context.read<ContactsBloc>().add(FetchContactsEvent());
                        },
                        child: const Text(
                          'Retry',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            final filteredSessions = _getFilteredSessions();

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Page Header
                Padding(
                  padding: const EdgeInsets.only(left: 18, right: 18, top: 16, bottom: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Messages',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w600,
                          fontFamily: 'Georgia',
                          color: AppColors.textDark,
                          letterSpacing: -0.5,
                        ),
                      ),
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.grey.shade200, width: 1.2),
                        ),
                        child: IconButton(
                          icon: const Icon(
                            Icons.more_vert,
                            color: AppColors.textDark,
                            size: 18,
                          ),
                          onPressed: () {},
                        ),
                      ),
                    ],
                  ),
                ),
                
                // Search Bar
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: Colors.grey.shade200,
                        width: 1.2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.01),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: TextField(
                      onChanged: (val) {
                        setState(() {
                          _searchQuery = val;
                        });
                      },
                      decoration: const InputDecoration(
                        icon: Icon(Icons.search_rounded, color: AppColors.textLight, size: 20),
                        hintText: 'Search chats, messages...',
                        hintStyle: TextStyle(
                          fontSize: 13.5,
                          color: AppColors.textLight,
                        ),
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.symmetric(vertical: 11),
                      ),
                    ),
                  ),
                ),

                // Choice Chips Filter
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
                  child: Row(
                    children: ['All', 'Therapists', 'Support'].map((filter) {
                      final isSelected = _selectedFilter == filter;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(
                            filter,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                              color: isSelected ? Colors.white : AppColors.textMuted,
                            ),
                          ),
                          selected: isSelected,
                          selectedColor: AppColors.primary,
                          backgroundColor: Colors.white,
                          checkmarkColor: Colors.white,
                          showCheckmark: false,
                          side: BorderSide(
                            color: isSelected ? Colors.transparent : Colors.grey.shade200,
                            width: 1.2,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          onSelected: (selected) {
                            if (selected) {
                              setState(() {
                                _selectedFilter = filter;
                              });
                            }
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),

                const SizedBox(height: 8),

                // Chat Session List
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () async {
                      context.read<ContactsBloc>().add(FetchContactsEvent());
                    },
                    child: filteredSessions.isEmpty
                        ? ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            children: [
                              SizedBox(height: MediaQuery.of(context).size.height * 0.15),
                              Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(16),
                                      decoration: BoxDecoration(
                                        color: Colors.grey.shade100,
                                        shape: BoxShape.circle,
                                      ),
                                      child: Icon(
                                        Icons.chat_bubble_outline_rounded,
                                        size: 40,
                                        color: Colors.grey.shade400,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    const Text(
                                      'No conversations found',
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.textDark,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    const Text(
                                      'Try adjusting your search filters.',
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        color: AppColors.textMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          )
                        : ListView.builder(
                            physics: const AlwaysScrollableScrollPhysics(
                              parent: BouncingScrollPhysics(),
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 18),
                            itemCount: filteredSessions.length,
                            itemBuilder: (context, index) {
                              final session = filteredSessions[index];
                              return ChatCard(
                                session: session,
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => BlocProvider<ChatBloc>(
                                        create: (context) => ChatBloc()..add(FetchChatHistoryEvent(session.id)),
                                        child: ChatDetailPage(
                                          session: session,
                                          onSessionUpdated: _updateSessionState,
                                        ),
                                      ),
                                    ),
                                  ).then((_) {
                                    // Refresh contacts when coming back to update unread counts
                                    if (context.mounted) {
                                      context.read<ContactsBloc>().add(FetchContactsEvent());
                                    }
                                  });
                                },
                              );
                            },
                          ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
