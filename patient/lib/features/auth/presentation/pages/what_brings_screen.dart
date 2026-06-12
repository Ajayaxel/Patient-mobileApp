// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_layout.dart';
import '../../../../core/widgets/app_button.dart';
import 'data_privacy_screen.dart';

class WhatBringsScreen extends StatefulWidget {
  const WhatBringsScreen({super.key});

  @override
  State<WhatBringsScreen> createState() => _WhatBringsScreenState();
}

class _WhatBringsScreenState extends State<WhatBringsScreen> {
  final List<String> _options = [
    'Anxiety',
    'Mood / Depression',
    'Relationships',
    'Work stress',
    'Sleep',
    'Grief',
    'Self-esteem',
    'Something else',
  ];

  late final Set<String> _selectedOptions;

  @override
  void initState() {
    super.initState();
    _selectedOptions = {'Anxiety', 'Sleep'};
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: AppLayout.getResponsiveScreenPadding(context),
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 8),
              
              // 1. Back button & Stepper indicator row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: Colors.grey.shade200,
                          width: 1.2,
                        ),
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.arrow_back_ios_new_rounded,
                          color: AppColors.textDark,
                          size: 16,
                        ),
                      ),
                    ),
                  ),
                  
                  // Custom progress stepper indicator dots (Step 2 active)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildInactiveStepDot(),
                      const SizedBox(width: 5),
                      // Active Step 2 wide pill
                      Container(
                        width: 20,
                        height: 4,
                        decoration: BoxDecoration(
                          color: AppColors.buttonColor,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      const SizedBox(width: 5),
                      _buildInactiveStepDot(),
                      const SizedBox(width: 5),
                      _buildInactiveStepDot(),
                    ],
                  ),
                  const SizedBox(width: 44),
                ],
              ),
              
              SizedBox(height: AppLayout.getResponsiveSpacing(context, 28)),
              
              // 2. Title & Subtitle
              const Text(
                'What brings you here?',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                  color: AppColors.textDark,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Pick everything that fits. You can change this with Dr. Iyer later.',
                style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textMuted,
                  height: 1.35,
                ),
              ),
              
              SizedBox(height: AppLayout.getResponsiveSpacing(context, 20)),
              
              // 3. From Dr. Iyer Banner
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFF6F4F2),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Icon(
                        Icons.chat_bubble_outline_rounded,
                        color: AppColors.textMuted.withOpacity(0.8),
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: 'From Dr. Iyer: ',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                color: AppColors.textDark,
                              ),
                            ),
                            TextSpan(
                              text: 'No wrong answers. This helps us shape your first session.',
                            ),
                          ],
                        ),
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.textMuted,
                          height: 1.35,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              
              SizedBox(height: AppLayout.getResponsiveSpacing(context, 20)),
              
              // 4. Wrap choice chips
              Wrap(
                spacing: 8,
                runSpacing: 10,
                children: _options.map((option) {
                  final isSelected = _selectedOptions.contains(option);
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        if (isSelected) {
                          _selectedOptions.remove(option);
                        } else {
                          _selectedOptions.add(option);
                        }
                      });
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.buttonColor : Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isSelected ? Colors.transparent : Colors.grey.shade300,
                          width: 1.0,
                        ),
                        boxShadow: isSelected
                            ? [
                                BoxShadow(
                                  color: AppColors.buttonColor.withOpacity(0.15),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                ),
                              ]
                            : null,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (isSelected) ...[
                            const Icon(Icons.check_rounded, color: Colors.white, size: 15),
                            const SizedBox(width: 6),
                          ],
                          Text(
                            option,
                            style: TextStyle(
                              color: isSelected ? Colors.white : AppColors.textMuted,
                              fontWeight: FontWeight.w600,
                              fontSize: 13.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
              
              SizedBox(height: AppLayout.getResponsiveSpacing(context, 24)),
              
              // 5. Input text field for Dr. Iyer notes
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Anything specific you want Dr. Iyer to know? (optional)',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textLight,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: Colors.grey.shade200,
                        width: 1.2,
                      ),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    child: const TextField(
                      maxLines: 4,
                      decoration: InputDecoration(
                        hintText: 'A word or two is fine.',
                        hintStyle: TextStyle(
                          color: AppColors.textLight,
                          fontSize: 14.5,
                          fontWeight: FontWeight.w400,
                        ),
                        border: InputBorder.none,
                      ),
                      style: TextStyle(
                        fontSize: 14.5,
                        color: AppColors.textDark,
                      ),
                    ),
                  ),
                ],
              ),
              
              // Extra margin space for floating bottom buttons
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppButton(
                text: 'Continue  →',
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const DataPrivacyScreen(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Progress saved successfully.')),
                      );
                    },
                    child: const Text(
                      'Save & continue later',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const DataPrivacyScreen(),
                        ),
                      );
                    },
                    child: const Text(
                      'Skip this question',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInactiveStepDot() {
    return Container(
      width: 6,
      height: 4,
      decoration: BoxDecoration(
        color: const Color(0xFFE5E5E5),
        borderRadius: BorderRadius.circular(10),
      ),
    );
  }
}
