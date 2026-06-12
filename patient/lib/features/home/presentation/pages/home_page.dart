// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:patient/core/theme/app_colors.dart';
import 'package:patient/core/widgets/pulsing_skeleton.dart';
import 'package:patient/core/widgets/app_button.dart';
import 'package:patient/features/home/presentation/pages/prepare_session_page.dart';
import 'package:patient/features/home/presentation/pages/mood_logging_page.dart';
import 'package:patient/features/home/presentation/pages/journal_welcome_page.dart';
import 'package:patient/features/messages/presentation/pages/messages_page.dart';
import 'package:patient/features/notification/presentation/bloc/notification_bloc.dart';
import 'package:patient/features/notification/presentation/bloc/notification_event.dart';
import 'package:patient/features/notification/presentation/bloc/notification_state.dart';
import 'package:patient/features/notification/presentation/pages/notification_screen.dart';
import '../bloc/session_bloc/session_bloc.dart';
import '../bloc/session_bloc/session_event.dart';
import '../bloc/session_bloc/session_state.dart';
import '../bloc/mood_bloc/mood_bloc.dart';
import '../bloc/mood_bloc/mood_event.dart';
import '../bloc/mood_bloc/mood_state.dart';
import '../../../profile/presentation/bloc/profile_bloc/profile_bloc.dart';
import '../../../profile/presentation/bloc/profile_bloc/profile_event.dart';
import '../../../profile/presentation/bloc/profile_bloc/profile_state.dart';


class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // Pre-selected to 2 ("Okay") to match the user's screenshot by default
  int _selectedMoodIndex = 2;

  @override
  void initState() {
    super.initState();
    // Dispatch FetchNextSessionEvent to load the upcoming session using the fresh saved token
    context.read<SessionBloc>().add(FetchNextSessionEvent());
    // Dispatch FetchProfileEvent to load the user profile
    context.read<ProfileBloc>().add(FetchProfileEvent());
    // Dispatch FetchMoodOptionsEvent to load dynamic mood feelings and tags options
    context.read<MoodBloc>().add(FetchMoodOptionsEvent());
    // Dispatch FetchNotificationsEvent to load notifications
    context.read<NotificationBloc>().add(FetchNotificationsEvent());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const _HomeHeader(),
              const SizedBox(height: 16),
              BlocBuilder<SessionBloc, SessionState>(
                builder: (context, state) {
                  if (state is SessionSuccessState) {
                    if (state.session != null) {
                      final session = state.session!;
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const _YourTherapyTitleRow(),
                          const SizedBox(height: 16),
                          _NextSessionCard(session: session),
                          const SizedBox(height: 16),
                        ],
                      );
                    } else {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const _YourTherapyTitleRow(),
                          const SizedBox(height: 16),
                          Container(
                            padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(
                                color: Colors.grey.shade200.withOpacity(0.8),
                                width: 1.2,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.02),
                                  blurRadius: 15,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF9F6F2),
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: const Color(0xFFEADBCE).withOpacity(0.5),
                                      width: 1,
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons.event_busy_outlined,
                                    color: AppColors.buttonColor,
                                    size: 30,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                const Text(
                                  'No upcoming session',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w900,
                                    fontFamily: 'Georgia',
                                    color: AppColors.textDark,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                const Text(
                                  'You do not have any sessions scheduled.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                SizedBox(
                                  width: 140,
                                  child: AppButton(
                                    text: 'Reload',
                                    height: 36,
                                    icon: Icons.refresh_rounded,
                                    onPressed: () {
                                      context.read<SessionBloc>().add(FetchNextSessionEvent());
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],
                      );
                    }
                  }

                  if (state is SessionLoadingState || state is SessionInitialState) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const _YourTherapyTitleRow(),
                        const SizedBox(height: 16),
                        Container(
                          height: 160,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.01),
                                blurRadius: 15,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          padding: const EdgeInsets.all(18),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: const [
                                  PulsingSkeleton(width: 100, height: 12),
                                  PulsingSkeleton(
                                    width: 80,
                                    height: 24,
                                    borderRadius: BorderRadius.all(Radius.circular(12)),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              const PulsingSkeleton(width: 120, height: 12),
                              const SizedBox(height: 12),
                              const PulsingSkeleton(width: 200, height: 32),
                              const Spacer(),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: const [
                                  PulsingSkeleton(width: 140, height: 16),
                                  PulsingSkeleton(
                                    width: 100,
                                    height: 26,
                                    borderRadius: BorderRadius.all(Radius.circular(15)),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                    );
                  }

                  return const SizedBox.shrink();
                },
              ),
              _TodayCheckInCard(
                selectedMoodIndex: _selectedMoodIndex,
                onMoodSelected: (index) {
                  setState(() {
                    _selectedMoodIndex = index;
                  });
                },
              ),
              const SizedBox(height: 16),
              const _BottomGridRow(),
              const SizedBox(height: 16),
              const _LastReflectionCard(),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}

/// 1. Premium Top Greeting Header Widget
class _HomeHeader extends StatelessWidget {
  const _HomeHeader();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2.0),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const CircleAvatar(
                radius: 22,
                backgroundImage: NetworkImage(
                  'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=150',
                ),
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Tuesday · 21 May',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textMuted,
                  ),
                ),
                const SizedBox(height: 2),
                BlocBuilder<ProfileBloc, ProfileState>(
                  builder: (context, state) {
                    String greetingName = 'Aanya';
                    if (state is ProfileSuccessState) {
                      final name = state.profile.firstName;
                      if (name.isNotEmpty) {
                        greetingName = '${name[0].toUpperCase()}${name.substring(1)}';
                      }
                    }
                    return Text(
                      'Hey, $greetingName',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textDark,
                      ),
                    );
                  },
                ),
              ],
            ),
          ],
        ),
        BlocBuilder<NotificationBloc, NotificationState>(
          builder: (context, state) {
            final bool hasUnread = state is NotificationSuccessState &&
                state.notifications.any((n) => !n.isRead);

            return GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const NotificationScreen()),
                );
              },
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.grey.shade200, width: 1.2),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.02),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    const Icon(
                      Icons.notifications_none_outlined,
                      color: AppColors.textDark,
                      size: 20,
                    ),
                    if (hasUnread)
                      Positioned(
                        top: 12,
                        right: 12,
                        child: Container(
                          width: 7,
                          height: 7,
                          decoration: const BoxDecoration(
                            color: Color(0xFFF2A33A), // Match app badge dot
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

/// 2. "Your therapy, today." Title Row
class _YourTherapyTitleRow extends StatelessWidget {
  const _YourTherapyTitleRow();

  @override
  Widget build(BuildContext context) {
    return const Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Expanded(
          child: Text(
            'Your therapy, today.',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              fontFamily: 'Georgia',
              color: AppColors.textDark,
              letterSpacing: -0.4,
            ),
          ),
        ),
        Text(
          'WEEK 12',
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w500,
            color: AppColors.textLight,
            letterSpacing: 1.3,
          ),
        ),
      ],
    );
  }
}

/// 3. Highly Premium Next Session Information Gradient Card
class _NextSessionCard extends StatelessWidget {
  final SessionModel session;

  const _NextSessionCard({required this.session});

  @override
  Widget build(BuildContext context) {
    // 1. Dynamic Consultation Status / Type Badge
    final consultationLabel = session.consultationType.toUpperCase();

    // 2. Parse Date dynamically
    DateTime? parsedDate;
    try {
      parsedDate = DateTime.parse(session.bookingDate);
    } catch (_) {}

    String dateLabel = 'UPCOMING';
    if (parsedDate != null) {
      final now = DateTime.now();
      if (parsedDate.year == now.year && parsedDate.month == now.month && parsedDate.day == now.day) {
        dateLabel = 'TODAY';
      } else {
        final weekdays = ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'];
        final months = ['JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN', 'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC'];
        dateLabel = '${weekdays[parsedDate.weekday - 1]}, ${parsedDate.day} ${months[parsedDate.month - 1]}';
      }
    }

    // 3. Format bookingTime (24h -> 12h AM/PM)
    String formattedTime = session.bookingTime;
    try {
      final parts = session.bookingTime.split(':');
      if (parts.length >= 2) {
        final hour = int.parse(parts[0]);
        final minute = int.parse(parts[1]);
        final ampm = hour >= 12 ? 'PM' : 'AM';
        final hour12 = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
        final minStr = minute < 10 ? '0$minute' : '$minute';
        formattedTime = '$hour12:$minStr $ampm';
      }
    } catch (_) {}

    // 4. Dynamic Avatar fallbacks
    final doctorAvatarUrl = (session.doctorAvatar != null && session.doctorAvatar!.isNotEmpty)
        ? session.doctorAvatar!
        : 'https://images.unsplash.com/photo-1559839734-2b71ea197ec2?w=100'; // Clean doctor professional fallback

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const PrepareSessionPage()),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: const LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: [
              Color(0xFF1B223C), // Sleek Navy/Midnight Blue
              Color(0xFF38251C), // Deep Chocolate Brown
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.12),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'NEXT SESSION',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFFD4AF37), // Sophisticated Gold accent
                    letterSpacing: 1.4,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withAlpha(20),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: const BoxDecoration(
                          color: Color(0xFF4CAF50), // Alive green dot
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        consultationLabel,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 5),
            Text(
              dateLabel,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: Colors.white54,
                letterSpacing: 1.0,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              formattedTime,
              style: const TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.w800,
                color: Colors.white,
                fontFamily: 'Inter',
                letterSpacing: -1.0,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    session.sessionType,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: Colors.white70,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withAlpha(25),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircleAvatar(
                        radius: 11,
                        backgroundImage: NetworkImage(doctorAvatarUrl),
                        backgroundColor: Colors.white30,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        session.doctorName,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// 4. Today's Mood Check-in Card (Five Emoticon Grid)
class _TodayCheckInCard extends StatelessWidget {
  final int? selectedMoodIndex;
  final ValueChanged<int> onMoodSelected;

  const _TodayCheckInCard({
    required this.selectedMoodIndex,
    required this.onMoodSelected,
  });

  String _getEmojiString(String name) {
    switch (name.toLowerCase()) {
      case 'awful':
        return '☹️';
      case 'low':
        return '🙁';
      case 'ok':
      case 'okay':
        return '😐';
      case 'good':
        return '🙂';
      case 'great':
        return '😄';
      default:
        return '🙂';
    }
  }

  @override
  Widget build(BuildContext context) {
    final moodState = context.watch<MoodBloc>().state;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: Colors.grey.shade200.withOpacity(0.8),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      padding: const EdgeInsets.all(15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'How are you, right now?',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      fontFamily: 'Georgia',
                      color: AppColors.textDark,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Five seconds. Shared with Dr. Iyer if you want.',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
              Text(
                'DAILY',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textLight.withOpacity(0.8),
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          if (moodState is MoodSuccessState)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(moodState.options.feelings.length, (index) {
                final f = moodState.options.feelings[index];
                final label = f.name.toLowerCase() == 'ok' ? 'Okay' : '${f.name[0].toUpperCase()}${f.name.substring(1)}';
                final emojiStr = _getEmojiString(f.name);
                final isSelected = selectedMoodIndex == index;
                return Expanded(
                  child: GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              MoodLoggingPage(initialMoodIndex: index),
                        ),
                      ).then((_) {
                        onMoodSelected(index);
                      });
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: EdgeInsets.only(
                        left: index == 0 ? 0 : 4,
                        right: index == moodState.options.feelings.length - 1 ? 0 : 4,
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? const Color(0xFFE9ECFA)
                            : const Color(0xFFF6F4F2),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isSelected
                              ? AppColors.buttonColor
                              : Colors.transparent,
                          width: 1.5,
                        ),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            emojiStr,
                            style: TextStyle(
                              fontSize: 12,
                              color: isSelected
                                  ? AppColors.buttonColor
                                  : AppColors.textMuted,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            label,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: isSelected
                                  ? FontWeight.w800
                                  : FontWeight.w600,
                              color: isSelected
                                  ? AppColors.buttonColor
                                  : AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            )
          else if (moodState is MoodLoadingState || moodState is MoodInitialState)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(5, (index) {
                return Expanded(
                  child: Container(
                    margin: EdgeInsets.only(
                      left: index == 0 ? 0 : 4,
                      right: index == 4 ? 0 : 4,
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF6F4F2),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          PulsingSkeleton(
                            width: 16,
                            height: 16,
                            borderRadius: BorderRadius.all(Radius.circular(8)),
                          ),
                          SizedBox(height: 8),
                          PulsingSkeleton(width: 32, height: 10),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            )
          else
            const Center(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  'Failed to load feelings.',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textMuted,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// 5. Messages & Thought Log Symmetric Grid Card Row
class _BottomGridRow extends StatelessWidget {
  const _BottomGridRow();

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Left card: Messages
          Expanded(
            child: GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const MessagesPage()),
                );
              },
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: Colors.grey.shade200.withOpacity(0.8),
                    width: 1.2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.02),
                      blurRadius: 15,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(9),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF4F2EE),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.chat_bubble_outline_rounded,
                            color: AppColors.textDark,
                            size: 18,
                          ),
                        ),
                        Container(
                          width: 20,
                          height: 20,
                          decoration: const BoxDecoration(
                            color: AppColors.buttonColor, // Predefined Indigo
                            shape: BoxShape.circle,
                          ),
                          child: const Center(
                            child: Text(
                              '2',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 15),
                    const Text(
                      'Messages',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Dr. Iyer replied • 2h',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),

          // Right card: Thought log
          Expanded(
            child: GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const JournalWelcomePage(),
                  ),
                );
              },
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: Colors.grey.shade200.withOpacity(0.8),
                    width: 1.2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.02),
                      blurRadius: 15,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(9),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEF5E7), // Light Gold Tint
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.edit_note_rounded,
                            color: Color(0xFFD48316),
                            size: 20,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(
                              0xFFFFF2E2,
                            ), // Warm Light Orange Badge
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Text(
                            '1 OPEN',
                            style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFFD48316),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'Thought log',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Waiting for you • due Fri',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 6. Last Reflection Card at bottom
class _LastReflectionCard extends StatelessWidget {
  const _LastReflectionCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFf5f1ed), // Beautiful soft beige/gray
        borderRadius: BorderRadius.circular(22),
      ),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'LAST REFLECTION',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textMuted,
                  letterSpacing: 1.2,
                ),
              ),
              const Text(
                'Sun, 19 May',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textLight,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            '🟡 Felt lighter after Saturday\'s walk — first time in three weeks the morning didn\'t feel heavy.',
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w500,
              color: AppColors.textDark,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _buildTag('sleep'),
              const SizedBox(width: 8),
              _buildTag('exercise'),
              const SizedBox(width: 8),
              _buildTag('shared'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTag(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade300, width: 0.8),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
          color: AppColors.textMuted,
        ),
      ),
    );
  }
}
