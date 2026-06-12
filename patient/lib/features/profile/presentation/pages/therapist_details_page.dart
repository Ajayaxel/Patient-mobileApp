// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:patient/core/theme/app_colors.dart';

class TherapistDetailsPage extends StatefulWidget {
  const TherapistDetailsPage({super.key});

  @override
  State<TherapistDetailsPage> createState() => _TherapistDetailsPageState();
}

class _TherapistDetailsPageState extends State<TherapistDetailsPage> {
  bool _isPaused = false;
  int _switchStep = 1; // Multi-step switch wizard: 1, 2, 3
  bool _transferRecords = true;
  String _switchReason = 'Clinical specialization';
  final TextEditingController _otherReasonController = TextEditingController();

  void _showPauseDialog() {
    String selectedReason = 'Taking a break';
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              title: const Text(
                'Pause Sessions',
                style: TextStyle(fontFamily: 'Georgia', fontWeight: FontWeight.bold, fontSize: 18),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Why are you pausing your sessions? This will be shared with Dr. Iyer.',
                    style: TextStyle(fontSize: 13, color: AppColors.textMuted, height: 1.4),
                  ),
                  const SizedBox(height: 14),
                  ...['Taking a break', 'Travel plans', 'Work commitments', 'Financial constraints', 'Other'].map((reason) {
                    final isSelected = selectedReason == reason;
                    return GestureDetector(
                      onTap: () {
                        setDialogState(() {
                          selectedReason = reason;
                        });
                      },
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: isSelected ? AppColors.primary.withOpacity(0.06) : Colors.grey.shade50,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected ? AppColors.primary : Colors.grey.shade200,
                            width: 1.2,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              reason,
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                                color: isSelected ? AppColors.primary : AppColors.textDark,
                              ),
                            ),
                            if (isSelected)
                              const Icon(Icons.check_circle_rounded, color: AppColors.primary, size: 18),
                          ],
                        ),
                      ),
                    );
                  }),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel', style: TextStyle(color: AppColors.textLight, fontWeight: FontWeight.bold)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () {
                    Navigator.pop(context);
                    setState(() {
                      _isPaused = true;
                    });
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Sessions paused. We have notified Dr. Rhea Iyer.'),
                        backgroundColor: AppColors.primary,
                      ),
                    );
                  },
                  child: const Text('Confirm Pause', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showSwitchWizard() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 14,
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 38,
                      height: 4.5,
                      decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Switch Therapist (Step $_switchStep of 3)',
                        style: const TextStyle(fontFamily: 'Georgia', fontSize: 16.5, fontWeight: FontWeight.bold, color: AppColors.textDark),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded, color: AppColors.textLight, size: 20),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  if (_switchStep == 1) ...[
                    const Text(
                      'Clinical Records Transfer',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.textDark),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'To help your new therapist understand your background, choose if you want to transfer your clinical history from Dr. Iyer.',
                      style: TextStyle(fontSize: 12.5, color: AppColors.textMuted, height: 1.4),
                    ),
                    const SizedBox(height: 14),
                    SwitchListTile(
                      activeColor: AppColors.primary,
                      title: const Text('Transfer worksheets & assignments', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold)),
                      subtitle: const Text('Share worksheets completed with Dr. Iyer.', style: TextStyle(fontSize: 11.5)),
                      value: _transferRecords,
                      onChanged: (val) => setSheetState(() => _transferRecords = val),
                    ),
                  ] else if (_switchStep == 2) ...[
                    const Text(
                      'Reason for switching',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.textDark),
                    ),
                    const SizedBox(height: 10),
                    ...['Clinical specialization', 'Schedule availability', 'Communication style fit', 'Other'].map((reason) {
                      return RadioListTile<String>(
                        activeColor: AppColors.primary,
                        title: Text(reason, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
                        value: reason,
                        groupValue: _switchReason,
                        onChanged: (val) => setSheetState(() => _switchReason = val!),
                      );
                    }),
                  ] else if (_switchStep == 3) ...[
                    const Text(
                      'Match Consultation',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.textDark),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Our Care team will review your records transfer and reason details to match you with a specialist. Anything else you want to tell us?',
                      style: TextStyle(fontSize: 12.5, color: AppColors.textMuted, height: 1.4),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _otherReasonController,
                      maxLines: 3,
                      decoration: InputDecoration(
                        hintText: 'e.g. Prefer evening slot timings, specialization in anxiety...',
                        hintStyle: const TextStyle(fontSize: 12.5, color: AppColors.textLight),
                        fillColor: const Color(0xFFF3F0EC),
                        filled: true,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      if (_switchStep > 1)
                        TextButton(
                          onPressed: () => setSheetState(() => _switchStep--),
                          child: const Text('Back', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
                        )
                      else
                        const SizedBox.shrink(),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                        ),
                        onPressed: () {
                          if (_switchStep < 3) {
                            setSheetState(() => _switchStep++);
                          } else {
                            Navigator.pop(context);
                            showDialog(
                              context: context,
                              builder: (context) => AlertDialog(
                                backgroundColor: Colors.white,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                                title: const Text('Request Submitted', style: TextStyle(fontFamily: 'Georgia', fontWeight: FontWeight.bold)),
                                content: const Text('Switch therapist request is successfully submitted. A Care coordinator will contact you in 24 hours to match your preferences.'),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(context),
                                    child: const Text('OK', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary)),
                                  ),
                                ],
                              ),
                            );
                            setSheetState(() => _switchStep = 1);
                          }
                        },
                        child: Text(
                          _switchStep == 3 ? 'Submit Request' : 'Continue',
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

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
          'Therapist Settings',
          style: TextStyle(fontFamily: 'Georgia', fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textDark),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Therapist Profile Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.grey.shade100, width: 1.2),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.01), blurRadius: 10, offset: const Offset(0, 4)),
                ],
              ),
              child: Column(
                children: [
                  const CircleAvatar(
                    radius: 44,
                    backgroundImage: NetworkImage('https://images.unsplash.com/photo-1559839734-2b71ea197ec2?w=200'),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Dr. Rhea Iyer',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.textDark),
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    'Clinical Psychologist · PhD, M.Phil',
                    style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.textMuted),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'BMN Connect Clinic, Bangalore',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textLight),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Contact Email Icon
                      _buildContactIcon(Icons.mail_outline_rounded, () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Opening email: rhea.iyer@bmnconnect.com')),
                        );
                      }),
                      const SizedBox(width: 14),
                      // Contact Call Icon
                      _buildContactIcon(Icons.phone_outlined, () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Dialing contact: +91 80 4123 9999')),
                        );
                      }),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Therapy details section
            const Text('THERAPY PLAN DETAILS', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: AppColors.textLight, letterSpacing: 0.8)),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.grey.shade100),
              ),
              child: Column(
                children: [
                  _buildDetailRow(Icons.calendar_today_outlined, 'Session Frequency', 'Weekly (Wednesdays, 6:30 PM)'),
                  const Divider(height: 24, thickness: 0.8),
                  _buildDetailRow(Icons.receipt_long_outlined, 'Billing Arrangement', 'Direct-Billing (Clinic-Paid Corporate Plan)'),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Actions section
            const Text('SETTINGS & CONTROLS', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: AppColors.textLight, letterSpacing: 0.8)),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.grey.shade100),
              ),
              child: Column(
                children: [
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(_isPaused ? Icons.play_arrow_outlined : Icons.pause_circle_outline, color: AppColors.primary),
                    title: Text(_isPaused ? 'Resume Sessions' : 'Pause Sessions', style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold)),
                    subtitle: Text(_isPaused ? 'Sessions are currently paused' : 'Temporarily halt sessions with reason', style: const TextStyle(fontSize: 11.5)),
                    trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textLight),
                    onTap: () {
                      if (_isPaused) {
                        setState(() {
                          _isPaused = false;
                        });
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Sessions resumed successfully.')),
                        );
                      } else {
                        _showPauseDialog();
                      }
                    },
                  ),
                  const Divider(height: 12, thickness: 0.8),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.swap_horiz_rounded, color: Color(0xFFE53935)),
                    title: const Text('End / Switch Therapist', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold, color: Color(0xFFE53935))),
                    subtitle: const Text('Request switch and records transfer', style: TextStyle(fontSize: 11.5)),
                    trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textLight),
                    onTap: _showSwitchWizard,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContactIcon(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: const Color(0xFFF3F0EC),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Icon(icon, color: AppColors.textDark, size: 18),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String title, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppColors.primary, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textDark),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textMuted),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
