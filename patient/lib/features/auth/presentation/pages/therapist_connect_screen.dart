// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_layout.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/pulsing_skeleton.dart';
import '../bloc/therapist_bloc/therapist_bloc.dart';
import '../bloc/therapist_bloc/therapist_event.dart';
import '../bloc/therapist_bloc/therapist_state.dart';
import 'what_brings_screen.dart';

class TherapistConnectScreen extends StatefulWidget {
  const TherapistConnectScreen({super.key});

  @override
  State<TherapistConnectScreen> createState() => _TherapistConnectScreenState();
}

class _TherapistConnectScreenState extends State<TherapistConnectScreen> {
  @override
  void initState() {
    super.initState();
    context.read<TherapistBloc>().add(FetchTherapistDetailsEvent());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: BlocBuilder<TherapistBloc, TherapistState>(
          builder: (context, state) {
            // 1. Loading State
            if (state is TherapistLoadingState || state is TherapistInitialState) {
              return const TherapistSkeleton();
            }

            // 2. Failure/Error State with Retry Action
            if (state is TherapistFailureState) {
              return Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFEBEE),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: const Color(0xFFEF5350),
                            width: 1.5,
                          ),
                        ),
                        child: const Icon(
                          Icons.error_outline_rounded,
                          color: Color(0xFFC62828),
                          size: 40,
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'Connection Failed',
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w900,
                          color: AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        state.error,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textMuted,
                          height: 1.35,
                        ),
                      ),
                      const SizedBox(height: 28),
                      AppButton(
                        text: 'Retry Connection',
                        onPressed: () {
                          context.read<TherapistBloc>().add(FetchTherapistDetailsEvent());
                        },
                      ),
                    ],
                  ),
                ),
              );
            }

            // 3. Success State (extract doctor details)
            DoctorModel? doctor;
            if (state is TherapistSuccessState) {
              doctor = state.doctor;
            }

            // Default warm fallback profile images if URL is missing
            final avatarUrl = (doctor?.profilePhotoUrl != null && doctor!.profilePhotoUrl!.isNotEmpty)
                ? doctor.profilePhotoUrl!
                : 'https://images.unsplash.com/photo-1559839734-2b71ea197ec2?w=200'; // premium doctor illustration

            return SingleChildScrollView(
              padding: AppLayout.getResponsiveScreenPadding(context),
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 8),
                  
                  // Top stepper indicator row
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
                      
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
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
                          const SizedBox(width: 5),
                          _buildInactiveStepDot(),
                        ],
                      ),
                      const SizedBox(width: 44),
                    ],
                  ),
                  
                  SizedBox(height: AppLayout.getResponsiveSpacing(context, 28)),
                  
                  // Headline Text block
                  const Text(
                    'Connect to your therapist',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                      color: AppColors.textDark,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'We received an invite from this provider. Confirm to continue.',
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textMuted,
                      height: 1.35,
                    ),
                  ),
                  
                  SizedBox(height: AppLayout.getResponsiveSpacing(context, 24)),
                  
                  // Therapist Detail Card
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: Colors.grey.shade200.withOpacity(0.8),
                        width: 1.2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.02),
                          blurRadius: 15,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Stack(
                              clipBehavior: Clip.none,
                              children: [
                                Container(
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Colors.white,
                                      width: 2.0,
                                    ),
                                  ),
                                  child: CircleAvatar(
                                    radius: 36,
                                    backgroundImage: NetworkImage(avatarUrl),
                                    backgroundColor: Colors.grey.shade100,
                                  ),
                                ),
                                Positioned(
                                  bottom: 0,
                                  right: 0,
                                  child: Container(
                                    width: 22,
                                    height: 22,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF2E7D32),
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: Colors.white,
                                        width: 2.0,
                                      ),
                                    ),
                                    child: const Center(
                                      child: Icon(
                                        Icons.check_rounded,
                                        color: Colors.white,
                                        size: 13,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    doctor?.name ?? 'Dr. Rhea Iyer',
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.textDark,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    '${doctor?.speciality ?? 'Clinical Psychologist'} • ${doctor?.qualifications ?? 'PsyD'}',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    doctor != null
                                        ? '${doctor.department} • Consulting: ${doctor.consultingDays}'
                                        : 'Aster Meadows • Bengaluru',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.textLight,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        
                        const SizedBox(height: 16),
                        
                        // Tag row
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            _buildTherapistTag('Anxiety'),
                            _buildTherapistTag('CBT'),
                            _buildTherapistTag('Adolescents'),
                            _buildTherapistTag('Trauma-informed'),
                          ],
                        ),
                        
                        const SizedBox(height: 18),
                        
                        // Verified invite banner
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF9F7F5),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(top: 5),
                                child: Container(
                                  width: 6,
                                  height: 6,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFFF2A33A),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              const Expanded(
                                child: Text.rich(
                                  TextSpan(
                                    children: [
                                      TextSpan(
                                        text: 'Invite verified. ',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w800,
                                          color: AppColors.textDark,
                                        ),
                                      ),
                                      TextSpan(
                                        text: 'This link was sent on May 18, 2026 and is valid until May 25.',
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
                      ],
                    ),
                  ),
                  
                  SizedBox(height: AppLayout.getResponsiveSpacing(context, 24)),
                  
                  // "OR" Divider
                  Row(
                    children: [
                      Expanded(
                        child: Divider(
                          color: Colors.grey.shade200,
                          thickness: 1.2,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Text(
                          'OR',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textLight.withOpacity(0.8),
                            letterSpacing: 1.1,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Divider(
                          color: Colors.grey.shade200,
                          thickness: 1.2,
                        ),
                      ),
                    ],
                  ),
                  
                  SizedBox(height: AppLayout.getResponsiveSpacing(context, 24)),
                  
                  // Manual code entry row
                  InkWell(
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Verification code entry tapped.')),
                      );
                    },
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: Colors.grey.shade200,
                          width: 1.2,
                        ),
                      ),
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.check_circle_outline_rounded,
                            color: AppColors.textDark,
                            size: 20,
                          ),
                          const SizedBox(width: 12),
                          const Text(
                            'Enter a 6-character code',
                            style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textDark,
                            ),
                          ),
                          const Spacer(),
                          Icon(
                            Icons.chevron_right_rounded,
                            color: Colors.grey.shade400,
                            size: 22,
                          ),
                        ],
                      ),
                    ),
                  ),
                  
                  // Extra spacer to make room for bottom action bar buttons
                  const SizedBox(height: 32),
                ],
              ),
            );
          },
        ),
      ),
      bottomNavigationBar: BlocBuilder<TherapistBloc, TherapistState>(
        builder: (context, state) {
          if (state is TherapistSuccessState) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AppButton(
                      text: 'This Is The Right Person',
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const WhatBringsScreen(),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 16),
                    GestureDetector(
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Support contact link tapped.')),
                        );
                      },
                      child: const Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: 'Not your therapist? ',
                              style: TextStyle(
                                color: AppColors.textMuted,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            TextSpan(
                              text: 'Tell us',
                              style: TextStyle(
                                color: AppColors.buttonColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }
          return const SizedBox.shrink();
        },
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

  Widget _buildTherapistTag(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFFF6F4F2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          color: AppColors.textMuted,
        ),
      ),
    );
  }
}

// Premium animated pulsing skeleton loader mimicking the Therapist Connect layout
class TherapistSkeleton extends StatelessWidget {
  const TherapistSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: AppLayout.getResponsiveScreenPadding(context),
      physics: const NeverScrollableScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 8),
          
          // Top stepper indicator row mockup
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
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
                    color: Colors.grey,
                    size: 16,
                  ),
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 20,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.buttonColor.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  const SizedBox(width: 5),
                  Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      color: Colors.grey,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 5),
                  Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      color: Colors.grey,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 5),
                  Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      color: Colors.grey,
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 44),
            ],
          ),
          
          SizedBox(height: AppLayout.getResponsiveSpacing(context, 28)),
          
          // Headline Text block mockups
          const PulsingSkeleton(width: 220, height: 26),
          const SizedBox(height: 12),
          const PulsingSkeleton(width: double.infinity, height: 14),
          const SizedBox(height: 6),
          const PulsingSkeleton(width: 180, height: 14),
          
          SizedBox(height: AppLayout.getResponsiveSpacing(context, 24)),
          
          // Therapist Detail Card Mockup
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: Colors.grey.shade200.withOpacity(0.8),
                width: 1.2,
              ),
            ),
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const PulsingSkeleton(
                      width: 72,
                      height: 72,
                      borderRadius: BorderRadius.all(Radius.circular(36)),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          PulsingSkeleton(width: 150, height: 18),
                          SizedBox(height: 8),
                          PulsingSkeleton(width: 180, height: 13),
                          SizedBox(height: 6),
                          PulsingSkeleton(width: 130, height: 13),
                        ],
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 24),
                const Divider(height: 1, color: Colors.black12),
                const SizedBox(height: 24),
                
                // Bio / Quote
                const PulsingSkeleton(width: 100, height: 12),
                const SizedBox(height: 12),
                const PulsingSkeleton(width: double.infinity, height: 14),
                const SizedBox(height: 6),
                const PulsingSkeleton(width: double.infinity, height: 14),
                const SizedBox(height: 6),
                const PulsingSkeleton(width: 200, height: 14),
                
                const SizedBox(height: 24),
                
                // Specialities tags mockup
                const PulsingSkeleton(width: 100, height: 12),
                const SizedBox(height: 12),
                Row(
                  children: const [
                    PulsingSkeleton(width: 80, height: 26, borderRadius: BorderRadius.all(Radius.circular(20))),
                    SizedBox(width: 8),
                    PulsingSkeleton(width: 90, height: 26, borderRadius: BorderRadius.all(Radius.circular(20))),
                    SizedBox(width: 8),
                    PulsingSkeleton(width: 70, height: 26, borderRadius: BorderRadius.all(Radius.circular(20))),
                  ],
                ),
              ],
            ),
          ),
          
          SizedBox(height: AppLayout.getResponsiveSpacing(context, 40)),
          
          // Action Buttons mockup
          const PulsingSkeleton(
            width: double.infinity,
            height: 52,
            borderRadius: BorderRadius.all(Radius.circular(26)),
          ),
          const SizedBox(height: 12),
          const Center(
            child: PulsingSkeleton(width: 120, height: 14),
          ),
        ],
      ),
    );
  }
}
