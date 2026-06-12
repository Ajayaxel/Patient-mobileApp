import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class DoctorAvatar extends StatelessWidget {
  final String? avatarUrl;
  final double size;
  final bool isDarkCard;

  const DoctorAvatar({
    super.key,
    required this.avatarUrl,
    required this.size,
    required this.isDarkCard,
  });

  @override
  Widget build(BuildContext context) {
    final hasImage = avatarUrl != null &&
        avatarUrl!.isNotEmpty &&
        avatarUrl!.startsWith('http');

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: isDarkCard ? Colors.white12 : Colors.grey.shade200,
        shape: BoxShape.circle,
      ),
      clipBehavior: Clip.antiAlias,
      child: hasImage
          ? Image.network(
              avatarUrl!,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Icon(
                  Icons.person,
                  size: size * 0.55,
                  color: isDarkCard ? Colors.white70 : AppColors.textMuted,
                );
              },
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child;
                return Center(
                  child: SizedBox(
                    width: size * 0.4,
                    height: size * 0.4,
                    child: CircularProgressIndicator(
                      strokeWidth: 1.5,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        isDarkCard ? Colors.white70 : AppColors.buttonColor,
                      ),
                    ),
                  ),
                );
              },
            )
          : Icon(
              Icons.person,
              size: size * 0.55,
              color: isDarkCard ? Colors.white70 : AppColors.textMuted,
            ),
    );
  }
}
