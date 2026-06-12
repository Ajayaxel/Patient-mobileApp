import 'package:flutter/material.dart';
import 'package:pinput/pinput.dart';
import '../../../../core/theme/app_colors.dart';

class PinInputWidget extends StatelessWidget {
  final int length;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  const PinInputWidget({
    super.key,
    this.length = 6,
    required this.controller,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    
    // Calculate box sizes dynamically to handle narrow devices responsively
    final double boxSize = screenWidth < 360 ? 40.0 : 46.0;

    final defaultPinTheme = PinTheme(
      width: boxSize,
      height: boxSize,
      textStyle: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: AppColors.textDark,
      ),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.textLight.withAlpha(40),
          width: 1.0,
        ),
      ),
    );

    final focusedPinTheme = defaultPinTheme.copyWith(
      decoration: defaultPinTheme.decoration!.copyWith(
        border: Border.all(
          color: AppColors.primary,
          width: 1.5,
        ),
      ),
    );

    final submittedPinTheme = defaultPinTheme.copyWith(
      decoration: defaultPinTheme.decoration!.copyWith(
        border: Border.all(
          color: AppColors.primary,
          width: 1.5,
        ),
      ),
    );

    return Pinput(
      length: length,
      controller: controller,
      onChanged: onChanged,
      defaultPinTheme: defaultPinTheme,
      focusedPinTheme: focusedPinTheme,
      submittedPinTheme: submittedPinTheme,
      showCursor: true,
      cursor: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Container(
            margin: const EdgeInsets.only(bottom: 9),
            width: 2,
            height: 18,
            color: AppColors.primary,
          ),
        ],
      ),
      preFilledWidget: Text(
        '•',
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: AppColors.textLight.withAlpha(120),
        ),
      ),
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
    );
  }
}
