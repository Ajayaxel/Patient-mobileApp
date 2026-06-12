import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import 'session_card.dart';
import 'session_today_card.dart';

class UpcomingTabContent extends StatelessWidget {
  final List<dynamic> list;
  final Function(String?) onTapVideo;
  final VoidCallback onRequestAdditional;

  const UpcomingTabContent({
    super.key,
    required this.list,
    required this.onTapVideo,
    required this.onRequestAdditional,
  });

  @override
  Widget build(BuildContext context) {
    if (list.isEmpty) {
      return Column(
        key: const ValueKey('upcoming_empty'),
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
                Icons.calendar_today_outlined,
                color: AppColors.textLight,
                size: 44,
              ),
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'No Upcoming Sessions',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'You do not have any sessions booked.\nRequest an additional session to get started.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w500,
              color: AppColors.textMuted,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 32),
          _buildRequestButton(),
          const SizedBox(height: 20),
        ],
      );
    }

    // Categorize upcoming list
    final todayList = list.where((s) => s['category'] == 'TODAY').toList();
    final thisWeekList = list.where((s) => s['category'] == 'THIS WEEK').toList();
    final laterList = list.where((s) => s['category'] == 'LATER').toList();

    return Column(
      key: const ValueKey('upcoming'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (todayList.isNotEmpty) ...[
          _buildSectionHeader('TODAY', '${todayList.length} session'),
          const SizedBox(height: 10),
          ...todayList.map(
            (session) => Column(
              children: [
                SessionTodayCard(
                  session: session,
                  onTapVideo: () => onTapVideo(session['meetingLink']),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ],

        if (thisWeekList.isNotEmpty) ...[
          _buildSectionHeader('THIS WEEK', '${thisWeekList.length} session'),
          const SizedBox(height: 10),
          ...thisWeekList.map(
            (session) => Column(
              children: [
                SessionCard(
                  session: session,
                  onTapVideo: () => onTapVideo(session['meetingLink']),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ],

        if (laterList.isNotEmpty) ...[
          _buildSectionHeader('LATER', '${laterList.length} sessions'),
          const SizedBox(height: 10),
          ...laterList.map(
            (session) => Column(
              children: [
                SessionCard(
                  session: session,
                  onTapVideo: () => onTapVideo(session['meetingLink']),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ],

        // Custom Dashed Request Button
        _buildRequestButton(),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildSectionHeader(String title, String countText) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w800,
            color: AppColors.textLight,
            letterSpacing: 1.2,
          ),
        ),
        Text(
          countText,
          style: const TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: AppColors.textLight,
          ),
        ),
      ],
    );
  }

  Widget _buildRequestButton() {
    return GestureDetector(
      onTap: onRequestAdditional,
      child: Container(
        height: 52,
        decoration: BoxDecoration(
          color: const Color(0xFFF9F6F2),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: const Color(0xFFEADBCE),
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.add, color: AppColors.buttonColor, size: 20),
            SizedBox(width: 8),
            Text(
              'Request additional session',
              style: TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w800,
                color: AppColors.buttonColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
