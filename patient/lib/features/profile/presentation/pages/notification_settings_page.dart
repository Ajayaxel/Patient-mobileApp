// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:patient/core/theme/app_colors.dart';

class NotificationSettingsPage extends StatefulWidget {
  const NotificationSettingsPage({super.key});

  @override
  State<NotificationSettingsPage> createState() => _NotificationSettingsPageState();
}

class _NotificationSettingsPageState extends State<NotificationSettingsPage> {
  bool _sessionReminders = true;
  bool _repliesFromDoctor = true;
  bool _newsletterUpdates = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.textDark),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Notification Settings',
          style: TextStyle(fontFamily: 'Georgia', fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textDark),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('PREFERENCES', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: AppColors.textLight, letterSpacing: 0.8)),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.grey.shade100),
              ),
              child: Column(
                children: [
                  SwitchListTile(
                    activeColor: AppColors.primary,
                    title: const Text('Session reminders', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold)),
                    subtitle: const Text('Get notifications 24 hours and 1 hour before scheduled sessions.', style: TextStyle(fontSize: 11.5)),
                    value: _sessionReminders,
                    onChanged: (val) => setState(() => _sessionReminders = val),
                  ),
                  const Divider(height: 16, thickness: 0.8),
                  SwitchListTile(
                    activeColor: AppColors.primary,
                    title: const Text('Replies from Dr. Iyer', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold)),
                    subtitle: const Text('Get notified when your clinical psychologist sends a message.', style: TextStyle(fontSize: 11.5)),
                    value: _repliesFromDoctor,
                    onChanged: (val) => setState(() => _repliesFromDoctor = val),
                  ),
                  const Divider(height: 16, thickness: 0.8),
                  SwitchListTile(
                    activeColor: AppColors.primary,
                    title: const Text('Helpline updates & newsletters', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold)),
                    subtitle: const Text('Receive announcements about clinic resources and mental wellness topics.', style: TextStyle(fontSize: 11.5)),
                    value: _newsletterUpdates,
                    onChanged: (val) => setState(() => _newsletterUpdates = val),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
