// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:patient/core/theme/app_colors.dart';

class PrivacyDataPage extends StatefulWidget {
  const PrivacyDataPage({super.key});

  @override
  State<PrivacyDataPage> createState() => _PrivacyDataPageState();
}

class _PrivacyDataPageState extends State<PrivacyDataPage> {
  bool _journalPrivate = true;
  bool _moodShared = true;
  bool _prepShared = true;
  bool _isExporting = false;
  int _deleteStep = 1;
  final TextEditingController _deleteConfirmController = TextEditingController();

  void _triggerDataExport() {
    setState(() {
      _isExporting = true;
    });

    Future.delayed(const Duration(seconds: 2), () {
      if (!mounted) return;
      setState(() {
        _isExporting = false;
      });
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('Export Complete', style: TextStyle(fontFamily: 'Georgia', fontWeight: FontWeight.bold)),
          content: const Text('Your clinical logs, journal notes, and mood check-in history have been compiled into a secure ZIP file and saved to your Downloads folder.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      );
    });
  }

  void _showDeleteWizard() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              title: Text(
                _deleteStep == 1 ? 'Delete Account?' : 'Confirm Deletion',
                style: const TextStyle(fontFamily: 'Georgia', fontWeight: FontWeight.bold, color: Color(0xFFE53935)),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_deleteStep == 1) ...[
                    const Text(
                      'Warning: This action is permanent and cannot be undone.',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5, color: AppColors.textDark),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'All your session history, worksheets, worksheets completed, shared journal notes, and mood records will be permanently erased. Clinic compliance records will be archived securely as required by medical legislation.',
                      style: TextStyle(fontSize: 12, color: AppColors.textMuted, height: 1.4),
                    ),
                  ] else ...[
                    const Text(
                      'Please type the word "DELETE" in the input field below to confirm your account erasure request:',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.textDark, height: 1.3),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _deleteConfirmController,
                      style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFE53935)),
                      decoration: InputDecoration(
                        hintText: 'DELETE',
                        fillColor: const Color(0xFFF3F0EC),
                        filled: true,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                      ),
                      onChanged: (_) {
                        setDialogState(() {}); // rebuild buttons to evaluate text
                      },
                    ),
                  ],
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    _deleteConfirmController.clear();
                    setDialogState(() => _deleteStep = 1);
                    Navigator.pop(context);
                  },
                  child: const Text('Cancel', style: TextStyle(color: AppColors.textLight, fontWeight: FontWeight.bold)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFE53935),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () {
                    if (_deleteStep == 1) {
                      setDialogState(() => _deleteStep = 2);
                    } else {
                      if (_deleteConfirmController.text.trim() == 'DELETE') {
                        _deleteConfirmController.clear();
                        setDialogState(() => _deleteStep = 1);
                        Navigator.pop(context);
                        
                        // Force logout / Account deleted
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Account successfully deleted. Returning to splash.'),
                            backgroundColor: Color(0xFFE53935),
                          ),
                        );
                        // Redirect to splash by popping all routes
                        Navigator.of(context).popUntil((route) => route.isFirst);
                      }
                    }
                  },
                  child: Text(
                    _deleteStep == 1 ? 'Understand & Continue' : 'Permanently Delete',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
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
          'Privacy & Data Controls',
          style: TextStyle(fontFamily: 'Georgia', fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textDark),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Default sharing section
            const Text('DEFAULT DATA SHARING', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: AppColors.textLight, letterSpacing: 0.8)),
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
                    title: const Text('Journal notes private', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold)),
                    subtitle: const Text('Only you can view entries in your journal.', style: TextStyle(fontSize: 11.5)),
                    value: _journalPrivate,
                    onChanged: (val) => setState(() => _journalPrivate = val),
                  ),
                  const Divider(height: 16, thickness: 0.8),
                  SwitchListTile(
                    activeColor: AppColors.primary,
                    title: const Text('Share mood check-ins', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold)),
                    subtitle: const Text('Allow Dr. Iyer to review weekly mood logs.', style: TextStyle(fontSize: 11.5)),
                    value: _moodShared,
                    onChanged: (val) => setState(() => _moodShared = val),
                  ),
                  const Divider(height: 16, thickness: 0.8),
                  SwitchListTile(
                    activeColor: AppColors.primary,
                    title: const Text('Auto-share preparation prep', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold)),
                    subtitle: const Text('Session prep is shared 1 hour before meeting.', style: TextStyle(fontSize: 11.5)),
                    value: _prepShared,
                    onChanged: (val) => setState(() => _prepShared = val),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Per entry override warning info card
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFEFF3F8), // Soft clinical blue-grey
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Icon(Icons.info_outline_rounded, color: AppColors.primary, size: 18),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Per-entry Override: You can change the visibility of individual journal reflections or prep checklists when creating them. The default sharing set above applies as base preferences.',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textMuted, height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Export and delete section
            const Text('ACCOUNT DATA & RETENTION', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: AppColors.textLight, letterSpacing: 0.8)),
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
                    leading: const Icon(Icons.download_rounded, color: AppColors.primary),
                    title: const Text('Export My Data (ZIP)', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold)),
                    subtitle: const Text('Download journal, tasks, and mood history', style: TextStyle(fontSize: 11.5)),
                    trailing: _isExporting
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2.0, color: AppColors.primary),
                          )
                        : const Icon(Icons.chevron_right_rounded, color: AppColors.textLight),
                    onTap: _isExporting ? null : _triggerDataExport,
                  ),
                  const Divider(height: 12, thickness: 0.8),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.delete_outline_rounded, color: Color(0xFFE53935)),
                    title: const Text('Delete Account', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold, color: Color(0xFFE53935))),
                    subtitle: const Text('Permanently wipe clinical log and account', style: TextStyle(fontSize: 11.5)),
                    trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textLight),
                    onTap: _showDeleteWizard,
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
