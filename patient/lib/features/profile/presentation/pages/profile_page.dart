// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:patient/core/theme/app_colors.dart';
import 'package:patient/core/widgets/app_loading_indicator.dart';
import 'package:patient/core/services/local_storage_service.dart';
import 'package:patient/features/auth/presentation/bloc/auth_bloc/auth_bloc.dart';
import 'package:patient/features/auth/presentation/bloc/auth_bloc/auth_event.dart';
import 'package:patient/features/profile/presentation/bloc/profile_bloc/profile_bloc.dart';
import 'package:patient/features/profile/presentation/bloc/profile_bloc/profile_event.dart';
import 'package:patient/features/profile/presentation/bloc/profile_bloc/profile_state.dart';

import 'therapist_details_page.dart';
import 'billing_page.dart';
import 'privacy_data_page.dart';
import 'safety_plan_page.dart';
import 'help_support_page.dart';
import 'notification_settings_page.dart';
import 'profile_details_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  void _handleSignOut() async {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text(
            'Sign Out',
            style: TextStyle(
              fontFamily: 'Georgia',
              fontWeight: FontWeight.bold,
            ),
          ),
          content: const Text(
            'Are you sure you want to sign out of BMN Connect?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'Cancel',
                style: TextStyle(
                  color: AppColors.textLight,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE53935),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () async {
                final authBloc = context.read<AuthBloc>();
                Navigator.pop(context);
                await LocalStorageService.clearTokens();
                authBloc.add(CheckAuthStatusEvent());
              },
              child: const Text(
                'Sign Out',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  void initState() {
    super.initState();
    context.read<ProfileBloc>().add(FetchProfileEvent());
  }



  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProfileBloc, ProfileState>(
      builder: (context, state) {
        ProfileModel? profile;
        bool isLoading = false;

        if (state is ProfileLoadingState || state is ProfileInitialState) {
          isLoading = true;
        } else if (state is ProfileSuccessState) {
          profile = state.profile;
        }

        final String displayName = profile != null
            ? (profile.name.isNotEmpty ? profile.name : '${profile.firstName} ${profile.lastName}').trim()
            : '';
        final String emailAddress = profile?.email ?? '';

        return Scaffold(
          backgroundColor: AppColors.background,
          body: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Dashboard Header Title
                Center(
                  child: Text(
                    'Profile',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Georgia',
                      color: AppColors.textDark,
                      letterSpacing: -0.5,
                    ),
                  ),
                ),

                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 8,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // User Profile Summary card
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: Colors.grey.shade100,
                              width: 1.2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.01),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: isLoading
                              ? const SizedBox(
                                  height: 100,
                                  child: Center(
                                    child: AppLoadingIndicator(radius: 12),
                                  ),
                                )
                              : state is ProfileFailureState
                                  ? Column(
                                      children: [
                                        const Icon(
                                          Icons.error_outline_rounded,
                                          color: Colors.redAccent,
                                          size: 24,
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          state.error,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: AppColors.textMuted,
                                          ),
                                          textAlign: TextAlign.center,
                                        ),
                                        const SizedBox(height: 8),
                                        TextButton(
                                          onPressed: () {
                                            context
                                                .read<ProfileBloc>()
                                                .add(FetchProfileEvent());
                                          },
                                          child: const Text(
                                            'Retry',
                                            style: TextStyle(
                                              fontSize: 12.5,
                                              fontWeight: FontWeight.bold,
                                              color: AppColors.primary,
                                            ),
                                          ),
                                        ),
                                      ],
                                    )
                                  : Column(
                                      children: [
                                        Row(
                                          children: [
                                            // Profile Picture
                                            const CircleAvatar(
                                              radius: 30,
                                              backgroundImage: NetworkImage(
                                                'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=150',
                                              ),
                                            ),
                                            const SizedBox(width: 14),
                                            // Profile Text Details
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    displayName,
                                                    style: const TextStyle(
                                                      fontSize: 17,
                                                      fontWeight:
                                                          FontWeight.w800,
                                                      color: AppColors.textDark,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 2),
                                                  Text(
                                                    emailAddress,
                                                    style: const TextStyle(
                                                      fontSize: 12.5,
                                                      fontWeight:
                                                          FontWeight.w500,
                                                      color:
                                                          AppColors.textMuted,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 14),
                                        const Divider(
                                          height: 1,
                                          thickness: 0.8,
                                        ),
                                        const SizedBox(height: 8),
                                        GestureDetector(
                                          onTap: () {
                                            if (profile != null) {
                                              Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (_) => ProfileDetailsPage(
                                                    profile: profile!,
                                                  ),
                                                ),
                                              );
                                            }
                                          },
                                          child: const Text(
                                            'Profile Details',
                                            style: TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.bold,
                                              color: AppColors.primary,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                        ),
                        const SizedBox(height: 24),

                        // Menu Settings Section
                        const Text(
                          'PREFERENCES & SETTINGS',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textLight,
                            letterSpacing: 0.8,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.grey.shade100),
                          ),
                          child: Column(
                            children: [
                              _buildSettingsRow(
                                context,
                                Icons.psychology_outlined,
                                'Therapist',
                                'Dr. Rhea Iyer • Weekly schedule',
                                const TherapistDetailsPage(),
                              ),
                              const Divider(height: 12, thickness: 0.8),
                              _buildSettingsRow(
                                context,
                                Icons.payment_outlined,
                                'Billing',
                                'Corporate Plan • cards, invoices',
                                const BillingPage(),
                              ),
                              const Divider(height: 12, thickness: 0.8),
                              _buildSettingsRow(
                                context,
                                Icons.notifications_none_outlined,
                                'Notifications',
                                'Reminders, replies & updates',
                                const NotificationSettingsPage(),
                              ),
                              const Divider(height: 12, thickness: 0.8),
                              _buildSettingsRow(
                                context,
                                Icons.lock_outline_rounded,
                                'Privacy & data',
                                'Data sharing controls, exports & delete',
                                const PrivacyDataPage(),
                              ),
                              const Divider(height: 12, thickness: 0.8),
                              _buildSettingsRow(
                                context,
                                Icons.shield_outlined,
                                'Safety plan',
                                'Co-authored coping signs & helplines',
                                const SafetyPlanPage(),
                              ),
                              const Divider(height: 12, thickness: 0.8),
                              _buildSettingsRow(
                                context,
                                Icons.help_outline_rounded,
                                'Help & support',
                                'FAQs, contact support, system version',
                                const HelpSupportPage(),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Sign Out Button
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.grey.shade100),
                          ),
                          child: ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: const Icon(
                              Icons.logout_rounded,
                              color: Color(0xFFE53935),
                            ),
                            title: const Text(
                              'Sign Out',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFFE53935),
                              ),
                            ),
                            onTap: _handleSignOut,
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSettingsRow(
    BuildContext context,
    IconData icon,
    String title,
    String subtitle,
    Widget targetPage,
  ) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: AppColors.primary),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 13.5,
          fontWeight: FontWeight.bold,
          color: AppColors.textDark,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(fontSize: 11, color: AppColors.textLight),
      ),
      trailing: const Icon(
        Icons.chevron_right_rounded,
        color: AppColors.textLight,
        size: 20,
      ),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => targetPage),
        );
      },
    );
  }
}
