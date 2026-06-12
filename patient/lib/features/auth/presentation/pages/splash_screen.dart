import 'package:flutter/material.dart';
import 'package:patient/features/main/presentation/main_screen.dart';
import '../../../../core/services/local_storage_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_layout.dart';
import '../../../../core/widgets/app_button.dart';

import 'phone_input_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // Bypasses landing flows immediately if access tokens are detected
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (LocalStorageService.hasToken()) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => const MainScreen(),
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: AppLayout.getResponsiveScreenPadding(context),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. Top Header Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Logo + Brand details
                  Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withAlpha(10),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Image.asset(
                          'assets/logo.png',
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'BMN Connects',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textDark,
                              letterSpacing: -0.4,
                            ),
                          ),
                          Text(
                            'Mind Practice',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.textMuted,
                              height: 1.1,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),

                  // Shield Button
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withAlpha(10),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: IconButton(
                      padding: EdgeInsets.zero,
                      icon: const Icon(
                        Icons.shield_outlined,
                        color: AppColors.textDark,
                        size: 22,
                      ),
                      onPressed: () {
                        // Safety details action
                      },
                    ),
                  ),
                ],
              ),

              const Spacer(flex: 2),

              // 2. FOR PATIENTS Label
              const Text(
                'FOR PATIENTS',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textLight,
                  letterSpacing: 1.8,
                ),
              ),
              const SizedBox(height: 16),

              // 3. Main Headline
              RichText(
                text: const TextSpan(
                  style: TextStyle(
                    fontSize: 34,
                    height: 1.22,
                    fontFamily: 'Georgia',
                    fontWeight: FontWeight.w800,
                  ),
                  children: [
                    TextSpan(
                      text: 'Stay connected\nwith your therapist.\n',
                      style: TextStyle(color: AppColors.textDark),
                    ),
                    TextSpan(
                      text: "Track how you're\ndoing ",
                      style: TextStyle(color: AppColors.textBlue),
                    ),
                    TextSpan(
                      text: 'between\nsessions.',
                      style: TextStyle(color: AppColors.textDark),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // 4. Description/Sub-heading
              const Text(
                'A quiet, private space for the work between you and the person you see.',
                style: TextStyle(
                  fontSize: 16.5,
                  height: 1.35,
                  fontWeight: FontWeight.w400,
                  color: AppColors.textMuted,
                ),
              ),

              const Spacer(flex: 3),

              // 5. Main Action Button
              AppButton(
                text: 'Continue with phone',
                icon: Icons.phone_outlined,
                height: 49,
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const PhoneInputScreen(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),

              // 6. Secondary CTA: Already have an account? Sign in
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'Already have an account? ',
                    style: TextStyle(
                      fontSize: 14.5,
                      color: AppColors.textMuted,
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      // Sign in action
                    },
                    child: const Text(
                      'Sign in',
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.buttonColor,
                      ),
                    ),
                  ),
                ],
              ),

              const Spacer(flex: 1),

              // 7. Footer / Disclaimer
              const Text(
                'By continuing you agree to our Terms & Privacy.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.textLight,
                  fontWeight: FontWeight.w400,
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}
