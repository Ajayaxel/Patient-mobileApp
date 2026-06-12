import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import 'session_card.dart';

class PastTabContent extends StatelessWidget {
  final List<dynamic> list;
  final Function(String?) onTapVideo;

  const PastTabContent({
    super.key,
    required this.list,
    required this.onTapVideo,
  });

  @override
  Widget build(BuildContext context) {
    if (list.isEmpty) {
      return Column(
        key: const ValueKey('past_empty'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 48),
          Center(
            child: Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.grey.shade100, width: 2),
              ),
              child: const Icon(
                Icons.history_rounded,
                color: AppColors.textLight,
                size: 44,
              ),
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'No Past Sessions',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Completed sessions will appear here.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w500,
              color: AppColors.textMuted,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 20),
        ],
      );
    }

    return Column(
      key: const ValueKey('past'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'COMPLETED SESSIONS',
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
                color: AppColors.textLight,
                letterSpacing: 1.2,
              ),
            ),
            Text(
              '${list.length} completed',
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: AppColors.textLight,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ...list.map(
          (session) => Column(
            children: [
              SessionCard(
                session: session,
                isCompleted: true,
                onTapVideo: () => onTapVideo(session['meetingLink']),
              ),
              const SizedBox(height: 14),
            ],
          ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }
}
