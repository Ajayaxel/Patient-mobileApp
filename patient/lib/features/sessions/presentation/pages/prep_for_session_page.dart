import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_toast.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_loading_indicator.dart';
import '../prep_bloc/prep_bloc.dart';
import '../prep_bloc/prep_event.dart';
import '../prep_bloc/prep_state.dart';

class PrepForSessionPage extends StatefulWidget {
  final Map<String, dynamic> session;

  const PrepForSessionPage({super.key, required this.session});

  @override
  State<PrepForSessionPage> createState() => _PrepForSessionPageState();
}

class _PrepForSessionPageState extends State<PrepForSessionPage> {
  String _selectedMood = 'Down';
  late TextEditingController _mindController;
  late TextEditingController _discussController1;
  late TextEditingController _discussController2;
  late TextEditingController _discussController3;

  List<dynamic>? _questions;

  @override
  void initState() {
    super.initState();
    _mindController = TextEditingController();
    _discussController1 = TextEditingController();
    _discussController2 = TextEditingController();
    _discussController3 = TextEditingController();
  }

  @override
  void dispose() {
    _mindController.dispose();
    _discussController1.dispose();
    _discussController2.dispose();
    _discussController3.dispose();
    super.dispose();
  }

  // Calculate 1 hour before session time dynamically
  String _calculateEditDeadline(String timeString) {
    try {
      final cleanTime = timeString.trim();
      if (!cleanTime.contains(':')) return '3:00 PM';
      final parts = cleanTime.split(':');
      int hour = int.parse(parts[0]);
      final rest = parts[1].split(' ');
      int minute = int.parse(rest[0]);
      String ampm = rest.length > 1 ? rest[1].toUpperCase() : 'PM';

      // Deduct 1 hour
      hour -= 1;
      if (hour == 0) {
        hour = 12;
      } else if (hour < 0) {
        hour = 11;
        ampm = ampm == 'PM' ? 'AM' : 'PM';
      }

      final minuteStr = minute.toString().padLeft(2, '0');
      return '$hour:$minuteStr $ampm';
    } catch (_) {
      return '3:00 PM';
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isToday = widget.session['isToday'] == true;
    final String time = widget.session['time'] ?? '4:00 PM';
    final String doctorName = widget.session['doctorName'] ?? 'Dr. Rhea Iyer';
    final String doctorShort = doctorName.split(' ').take(2).join(' ');

    // Format date string dynamically
    final DateTime? dateTime = widget.session['bookingDateTime'] as DateTime?;
    String dateString = 'Today';
    if (dateTime != null) {
      final weekday = ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'][dateTime.weekday - 1];
      final month = ['JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN', 'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC'][dateTime.month - 1];
      dateString = isToday ? 'Today' : '$weekday, ${dateTime.day} $month';
    }

    final String editDeadline = _calculateEditDeadline(time);

    return BlocProvider<PrepBloc>(
      create: (context) => PrepBloc()..add(FetchPrepQuestionsEvent()),
      child: BlocConsumer<PrepBloc, PrepState>(
        listener: (context, state) {
          if (state is PrepLoadSuccessState) {
            setState(() {
              _questions = state.questions;
            });
          } else if (state is PrepFailureState) {
            AppToast.showError(context, state.errorMessage);
          } else if (state is PrepSubmitSuccessState) {
            AppToast.showSuccess(
              context,
              'Prep details successfully sent to $doctorShort!',
            );
            Navigator.pop(context);
          } else if (state is PrepSubmitFailureState) {
            AppToast.showError(context, state.errorMessage);
          }
        },
        builder: (context, state) {
          if (state is PrepLoadingState && _questions == null) {
            return const Scaffold(
              backgroundColor: AppColors.background,
              body: Center(
                child: AppLoadingIndicator(),
              ),
            );
          }

          // Dynamic Question Configuration
          String q1Text = 'How are you, right now?';
          String q1Sub = 'Five-second mood entry.';
          List<String> q1Options = ['Low', 'Down', 'Okay', 'Good', 'Great'];

          String q2Text = "What's on your mind?";
          String q2Sub = 'One paragraph. The therapist reads this first.';

          String q3Text = 'What you want to discuss';
          String q3Sub = 'Three is plenty.';

          if (_questions != null && _questions!.isNotEmpty) {
            for (var q in _questions!) {
              final num = q['question_number'];
              final txt = q['question_text'] as String?;
              final sub = q['sub_text'] as String?;
              final type = q['question_type'] as String?;
              final opts = q['options'] as List<dynamic>?;

              if (num == 1 || type == 'mood_rating') {
                q1Text = txt ?? q1Text;
                q1Sub = sub ?? q1Sub;
                if (opts != null) {
                  q1Options = opts.map((o) => o.toString()).toList();
                }
              } else if (num == 2 || type == 'paragraph') {
                q2Text = txt ?? q2Text;
                q2Sub = sub ?? q2Sub;
              } else if (num == 3 || type == 'list') {
                q3Text = txt ?? q3Text;
                q3Sub = sub ?? q3Sub;
              }
            }
          }

          // Helper mapping for sentiment icons
          final Map<String, IconData> moodIconMap = {
            'Low': Icons.sentiment_very_dissatisfied_rounded,
            'Down': Icons.sentiment_dissatisfied_rounded,
            'Okay': Icons.sentiment_neutral_rounded,
            'Good': Icons.sentiment_satisfied_rounded,
            'Great': Icons.sentiment_very_satisfied_rounded,
          };

          return Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              scrolledUnderElevation: 0,
              automaticallyImplyLeading: false,
              centerTitle: true,
              leading: Padding(
                padding: const EdgeInsets.only(left: 12.0, top: 4.0, bottom: 4.0),
                child: GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.grey.shade200, width: 1.2),
                    ),
                    child: const Icon(
                      Icons.arrow_back_rounded,
                      color: AppColors.textDark,
                      size: 20,
                    ),
                  ),
                ),
              ),
              title: Column(
                children: [
                  const Text(
                    'Prep for Session',
                    style: TextStyle(
                      fontSize: 16.5,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '$dateString • $time with $doctorShort',
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textLight,
                    ),
                  ),
                ],
              ),
            ),
            body: SafeArea(
              child: Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Notification Banner
                          Container(
                            decoration: BoxDecoration(
                              color: const Color(0xFFF1F3FB), // Ultra light slate blue
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: const Color(0xFFDCE2F3),
                                width: 1.0,
                              ),
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(
                                  Icons.visibility_outlined,
                                  color: Color(0xFF131F75),
                                  size: 18,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: RichText(
                                    text: TextSpan(
                                      style: const TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF131F75),
                                        height: 1.4,
                                      ),
                                      children: [
                                        TextSpan(text: 'Shared with $doctorShort one hour before the session. Edit until '),
                                        TextSpan(
                                          text: editDeadline,
                                          style: const TextStyle(fontWeight: FontWeight.w800),
                                        ),
                                        const TextSpan(text: '.'),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Step 1: Mood Tracker
                          _buildStepHeader(
                            stepNumber: '1',
                            title: q1Text,
                            subtitle: q1Sub,
                          ),
                          const SizedBox(height: 12),
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(color: Colors.grey.shade200, width: 1.2),
                            ),
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: q1Options.map((label) {
                                final icon = moodIconMap[label] ?? Icons.sentiment_neutral_rounded;
                                final isSelected = _selectedMood == label;

                                return Expanded(
                                  child: GestureDetector(
                                    onTap: () {
                                      setState(() {
                                        _selectedMood = label;
                                      });
                                    },
                                    child: AnimatedContainer(
                                      duration: const Duration(milliseconds: 200),
                                      margin: const EdgeInsets.symmetric(horizontal: 4),
                                      padding: const EdgeInsets.symmetric(vertical: 12),
                                      decoration: BoxDecoration(
                                        color: isSelected
                                            ? const Color(0xFFF1F3FB)
                                            : Colors.transparent,
                                        borderRadius: BorderRadius.circular(16),
                                        border: Border.all(
                                          color: isSelected
                                              ? const Color(0xFF131F75)
                                              : Colors.transparent,
                                          width: 1.5,
                                        ),
                                      ),
                                      child: Column(
                                        children: [
                                          Icon(
                                            icon,
                                            color: isSelected
                                                ? const Color(0xFF131F75)
                                                : Colors.grey.shade400,
                                            size: 26,
                                          ),
                                          const SizedBox(height: 6),
                                          Text(
                                            label,
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: isSelected
                                                  ? FontWeight.w800
                                                  : FontWeight.w600,
                                              color: isSelected
                                                  ? const Color(0xFF131F75)
                                                  : Colors.grey.shade500,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Step 2: What's on your mind?
                          _buildStepHeader(
                            stepNumber: '2',
                            title: q2Text,
                            subtitle: q2Sub,
                          ),
                          const SizedBox(height: 12),
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(color: Colors.grey.shade200, width: 1.2),
                            ),
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                TextField(
                                  controller: _mindController,
                                  maxLines: null,
                                  keyboardType: TextInputType.multiline,
                                  style: const TextStyle(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textDark,
                                    height: 1.5,
                                  ),
                                  decoration: const InputDecoration(
                                    border: InputBorder.none,
                                    hintText: "The body-scan practice started feeling weird after a few days — I keep stopping mid-way. Saturday's argument at dinner is still on my mind. I'm sleeping a little better but waking up at 4.",
                                    hintStyle: TextStyle(
                                      color: Colors.grey,
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w600,
                                      height: 1.5,
                                    ),
                                    contentPadding: EdgeInsets.zero,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                          width: 8,
                                          height: 8,
                                          decoration: const BoxDecoration(
                                            color: Color(0xFF1E8D49),
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        const Text(
                                          'Autosaved • 2s ago',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.textLight,
                                          ),
                                        ),
                                      ],
                                    ),
                                    GestureDetector(
                                      onTap: () {
                                        AppToast.showSuccess(context, 'Voice recording started...');
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                        decoration: BoxDecoration(
                                          color: Colors.grey.shade50,
                                          borderRadius: BorderRadius.circular(20),
                                          border: Border.all(
                                            color: Colors.grey.shade200,
                                            width: 1.0,
                                          ),
                                        ),
                                        child: Row(
                                          children: const [
                                            Icon(
                                              Icons.mic_none_outlined,
                                              color: AppColors.textDark,
                                              size: 15,
                                            ),
                                            SizedBox(width: 6),
                                            Text(
                                              'Voice',
                                              style: TextStyle(
                                                fontSize: 12.5,
                                                fontWeight: FontWeight.w800,
                                                color: AppColors.textDark,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Step 3: What you want to discuss
                          _buildStepHeader(
                            stepNumber: '3',
                            title: q3Text,
                            subtitle: q3Sub,
                          ),
                          const SizedBox(height: 10),
                          _buildDiscussItem(
                            number: '1',
                            defaultHint: 'Why the body scan feels off',
                            controller: _discussController1,
                          ),
                          const SizedBox(height: 10),
                          _buildDiscussItem(
                            number: '2',
                            defaultHint: "Saturday's argument with dad",
                            controller: _discussController2,
                          ),
                          const SizedBox(height: 10),
                          _buildDiscussItem(
                            number: '3',
                            defaultHint: 'Early waking — pattern or noise?',
                            controller: _discussController3,
                            badgeText: 'From journal',
                          ),
                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
                  ),

                  // Bottom Sticky Action Button
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 0),
                    child: AppButton(
                      text: 'Send to $doctorShort',
                      isLoading: state is PrepSubmittingState,
                      onPressed: () {
                        final t1 = _discussController1.text.trim();
                        final t2 = _discussController2.text.trim();
                        final t3 = _discussController3.text.trim();

                        final topics = [
                          t1.isNotEmpty ? t1 : "Why the body scan feels off",
                          t2.isNotEmpty ? t2 : "Saturday's argument with dad",
                          t3.isNotEmpty ? t3 : "Early waking — pattern or noise?",
                        ];

                        final mindVal = _mindController.text.trim();
                        final finalMindText = mindVal.isNotEmpty
                            ? mindVal
                            : "The body-scan practice started feeling weird after a few days — I keep stopping mid-way. Saturday's argument at dinner is still on my mind. I'm sleeping a little better but waking up at 4.";

                        context.read<PrepBloc>().add(
                          SubmitPrepAnswersEvent(
                            bookingId: widget.session['id']?.toString() ?? '',
                            moodValue: _selectedMood,
                            mindText: finalMindText,
                            topicsToDiscuss: topics,
                            sharedWithDoctor: true,
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildStepHeader({
    required String stepNumber,
    required String title,
    required String subtitle,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 22,
          height: 22,
          decoration: const BoxDecoration(
            color: Color(0xFF131F75),
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: Text(
            stepNumber,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w400,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w300,
                  color: AppColors.textLight,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDiscussItem({
    required String number,
    required String defaultHint,
    required TextEditingController controller,
    String? badgeText,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200, width: 1.2),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 2),
      child: Row(
        children: [
          Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.grey.shade100),
            ),
            alignment: Alignment.center,
            child: Text(
              number,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
                color: AppColors.textDark,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: TextField(
              controller: controller,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppColors.textDark,
              ),
              decoration: InputDecoration(
                border: InputBorder.none,
                hintText: defaultHint,
                hintStyle: TextStyle(
                  color: Colors.grey.shade400,
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                ),
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
          if (badgeText != null) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF0E0), // Soft orange/peach
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                badgeText,
                style: const TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFFE4993C),
                ),
              ),
            ),
            const SizedBox(width: 12),
          ],
          Icon(
            Icons.menu_rounded,
            color: Colors.grey.shade400,
            size: 20,
          ),
        ],
      ),
    );
  }
}
