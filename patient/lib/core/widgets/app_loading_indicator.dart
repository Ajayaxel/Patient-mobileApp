import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class AppLoadingIndicator extends StatelessWidget {
  final double radius;
  final Color? color;

  const AppLoadingIndicator({super.key, this.radius = 8.0, this.color});

  @override
  Widget build(BuildContext context) {
    final activeColor = color ?? AppColors.primary;

    // Platform-aware check to display platform-native spinners
    if (Platform.isIOS || Platform.isMacOS) {
      return CupertinoActivityIndicator(radius: radius, color: AppColors.primary);
    }

    return SizedBox(
      width: radius * 2,
      height: radius * 2,
      child: CircularProgressIndicator(
        strokeWidth: 2.5,
        valueColor: AlwaysStoppedAnimation<Color>(activeColor),
      ),
    );
  }
}
