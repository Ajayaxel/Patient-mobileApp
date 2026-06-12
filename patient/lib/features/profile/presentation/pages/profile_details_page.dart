// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:patient/core/theme/app_colors.dart';
import 'package:patient/features/profile/presentation/bloc/profile_bloc/profile_state.dart';

class ProfileDetailsPage extends StatelessWidget {
  final ProfileModel profile;

  const ProfileDetailsPage({super.key, required this.profile});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.textDark),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Profile Details',
          style: TextStyle(
            fontFamily: 'Georgia',
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.textDark,
          ),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Premium Header Profile Summary Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.grey.shade100, width: 1.2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.01),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  const CircleAvatar(
                    radius: 40,
                    backgroundImage: NetworkImage(
                      'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=150',
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    profile.name.isNotEmpty ? profile.name : '${profile.firstName} ${profile.lastName}',
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    profile.email,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Details Section Header
            const Text(
              'PERSONAL INFORMATION',
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w800,
                color: AppColors.textLight,
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(height: 8),

            // Content Card
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.grey.shade100, width: 1.2),
              ),
              padding: const EdgeInsets.all(16),
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFFAF8F5),
                  borderRadius: BorderRadius.circular(20),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Column(
                  children: [
                    _buildDetailItem(
                      const Icon(Icons.person_outline_rounded, color: AppColors.textDark, size: 20),
                      'Full Name',
                      profile.name.isNotEmpty ? profile.name : '${profile.firstName} ${profile.lastName}',
                    ),
                    _buildDetailItem(
                      const Icon(Icons.mail_outline_rounded, color: AppColors.textDark, size: 18),
                      'Email Address',
                      profile.email,
                    ),
                    _buildDetailItem(
                      const Icon(Icons.phone_android_outlined, color: AppColors.textDark, size: 19),
                      'Mobile Number',
                      profile.mobile.isNotEmpty ? profile.mobile : 'Not Provided',
                    ),
                    _buildDetailItem(
                      const Icon(Icons.wc_rounded, color: AppColors.textDark, size: 20),
                      'Gender',
                      profile.gender.isNotEmpty ? (profile.gender[0].toUpperCase() + profile.gender.substring(1)) : 'Not Specified',
                    ),
                    _buildDetailItem(
                      const Icon(Icons.business_outlined, color: AppColors.textDark, size: 20),
                      'Organization',
                      profile.organizationName.isNotEmpty ? profile.organizationName : 'Not Associated',
                    ),
                    _buildDetailItem(
                      const Padding(
                        padding: EdgeInsets.only(left: 2),
                        child: Text(
                          'SOS',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                            color: AppColors.textDark,
                            letterSpacing: -0.2,
                          ),
                        ),
                      ),
                      'SOS Enabled',
                      profile.sosEnabled ? 'Yes' : 'No',
                    ),
                    _buildDetailItem(
                      const Icon(Icons.fingerprint_rounded, color: AppColors.textDark, size: 20),
                      'Account ID',
                      profile.id,
                      showDivider: false,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailItem(Widget iconWidget, String label, String value, {bool showDivider = true}) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(
                width: 24,
                child: Center(child: iconWidget),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade500,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      value,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textDark,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (showDivider)
          Divider(
            height: 1,
            thickness: 0.6,
            color: Colors.grey.shade200,
          ),
      ],
    );
  }
}
