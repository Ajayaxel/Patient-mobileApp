import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class RequestsTabContent extends StatelessWidget {
  final VoidCallback onRequestAdditional;

  const RequestsTabContent({
    super.key,
    required this.onRequestAdditional,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      key: const ValueKey('requests'),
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
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(2),
                  blurRadius: 15,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: const Icon(
              Icons.hourglass_empty_rounded,
              color: AppColors.textLight,
              size: 44,
            ),
          ),
        ),
        const SizedBox(height: 24),
        const Text(
          'No Session Requests',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w900,
            color: AppColors.textDark,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'You don\'t have any pending requests.\nFeel free to request an additional session.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w500,
            color: AppColors.textMuted,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 32),
        GestureDetector(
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
        ),
        const SizedBox(height: 20),
      ],
    );
  }
}
