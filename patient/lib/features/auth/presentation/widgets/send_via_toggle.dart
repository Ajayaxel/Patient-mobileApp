import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

enum SendVia { sms, whatsapp }

class SendViaToggle extends StatelessWidget {
  final SendVia selectedOption;
  final ValueChanged<SendVia> onChanged;

  const SendViaToggle({
    super.key,
    required this.selectedOption,
    required this.onChanged,
  });

  Widget _buildSendViaOption(BuildContext context, String label, {required bool isSelected}) {
    final type = label == 'SMS' ? SendVia.sms : SendVia.whatsapp;
    return GestureDetector(
      onTap: () => onChanged(type),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 44,
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.textLight.withAlpha(50),
            width: 1,
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.white : AppColors.textDark,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(6),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'SEND CODE VIA',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: AppColors.textLight,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildSendViaOption(context, 'SMS', isSelected: selectedOption == SendVia.sms),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildSendViaOption(context, 'WhatsApp', isSelected: selectedOption == SendVia.whatsapp),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
