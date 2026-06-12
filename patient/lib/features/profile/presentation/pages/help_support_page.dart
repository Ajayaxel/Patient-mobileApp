// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:patient/core/theme/app_colors.dart';

class HelpSupportPage extends StatefulWidget {
  const HelpSupportPage({super.key});

  @override
  State<HelpSupportPage> createState() => _HelpSupportPageState();
}

class _HelpSupportPageState extends State<HelpSupportPage> {
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _subjectController = TextEditingController();
  final TextEditingController _messageController = TextEditingController();
  bool _isSending = false;

  final List<Map<String, String>> _faqs = [
    {
      'question': 'How do I reschedule a session?',
      'answer': 'Go to the Sessions tab, open your upcoming session details card, and tap the Reschedule button. You can choose a new slot up to 24 hours prior to the session start.'
    },
    {
      'question': 'Where do I find my worksheets?',
      'answer': 'All homework sheets and worksheets completed with your therapist are saved inside your shared timeline folder on the Tasks page.'
    },
    {
      'question': 'How is my privacy protected?',
      'answer': 'We encrypt all data in transit and at rest. Your journal reflections remain strictly private unless you choose to override sharing preferences.'
    },
  ];

  String _searchQuery = '';

  List<Map<String, String>> _getFilteredFaqs() {
    if (_searchQuery.trim().isEmpty) return _faqs;
    return _faqs.where((faq) {
      return faq['question']!.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          faq['answer']!.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();
  }

  void _submitSupportForm() {
    final subject = _subjectController.text.trim();
    final message = _messageController.text.trim();

    if (subject.isEmpty || message.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill in both subject and message.')),
      );
      return;
    }

    setState(() {
      _isSending = true;
    });

    // Simulate sending support ticket
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (!mounted) return;
      setState(() {
        _isSending = false;
        _subjectController.clear();
        _messageController.clear();
      });
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('Request Sent', style: TextStyle(fontFamily: 'Georgia', fontWeight: FontWeight.bold)),
          content: const Text('Your support ticket has been received. Our app support team will contact you via your registered email address within 12 hours.'),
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

  @override
  Widget build(BuildContext context) {
    final filteredFaqs = _getFilteredFaqs();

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
          'Help & Support',
          style: TextStyle(fontFamily: 'Georgia', fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textDark),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Clinical Warning Banner
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFFFFDF5),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE5E2DE)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Icon(Icons.warning_amber_rounded, color: Color(0xFFF2A33A), size: 20),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'App Support Only: This portal handles app technical support. For medical emergencies or therapy questions, please message your clinical psychologist directly.',
                      style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.textMuted, height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // FAQ Search Section
            const Text('FREQUENTLY ASKED QUESTIONS', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: AppColors.textLight, letterSpacing: 0.8)),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade100),
              ),
              child: TextField(
                controller: _searchController,
                onChanged: (val) => setState(() => _searchQuery = val),
                decoration: const InputDecoration(
                  icon: Icon(Icons.search, color: AppColors.textLight, size: 18),
                  hintText: 'Search FAQ list...',
                  hintStyle: TextStyle(fontSize: 13, color: AppColors.textLight),
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.grey.shade100),
              ),
              child: filteredFaqs.isEmpty
                  ? const Padding(
                      padding: EdgeInsets.all(24),
                      child: Center(
                        child: Text('No matching FAQs found.', style: TextStyle(fontSize: 13, color: AppColors.textMuted)),
                      ),
                    )
                  : ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: filteredFaqs.length,
                      separatorBuilder: (context, index) => const Divider(height: 1, thickness: 0.8),
                      itemBuilder: (context, index) {
                        final faq = filteredFaqs[index];
                        return ExpansionTile(
                          shape: const Border(),
                          title: Text(faq['question']!, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold, color: AppColors.textDark)),
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(left: 16, right: 16, bottom: 12),
                              child: Text(
                                faq['answer']!,
                                style: const TextStyle(fontSize: 12.5, color: AppColors.textMuted, height: 1.4),
                              ),
                            )
                          ],
                        );
                      },
                    ),
            ),
            const SizedBox(height: 20),

            // Contact Form
            const Text('CONTACT APP SUPPORT', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: AppColors.textLight, letterSpacing: 0.8)),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.grey.shade100),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: _subjectController,
                    decoration: InputDecoration(
                      labelText: 'Subject',
                      labelStyle: const TextStyle(fontSize: 13, color: AppColors.textLight),
                      fillColor: const Color(0xFFF3F0EC),
                      filled: true,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                      isDense: true,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _messageController,
                    maxLines: 4,
                    decoration: InputDecoration(
                      labelText: 'Message',
                      labelStyle: const TextStyle(fontSize: 13, color: AppColors.textLight),
                      fillColor: const Color(0xFFF3F0EC),
                      filled: true,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    onPressed: _isSending ? null : _submitSupportForm,
                    child: _isSending
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2.0, color: Colors.white),
                          )
                        : const Text('Submit Ticket', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Legal and App info section
            const Text('LEGAL & SYSTEM INFORMATION', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: AppColors.textLight, letterSpacing: 0.8)),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.grey.shade100),
              ),
              child: Column(
                children: [
                  _buildLegalRow('Terms and Conditions', () {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Opening Terms & Conditions')));
                  }),
                  const Divider(height: 12, thickness: 0.8),
                  _buildLegalRow('Privacy Policy statement', () {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Opening Privacy Policy statement')));
                  }),
                  const Divider(height: 12, thickness: 0.8),
                  _buildLegalRow('Open Source licenses', () {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Opening OSS notices')));
                  }),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Center(
              child: Text(
                'BMN Connect v1.0.0 (IN) · Language: English',
                style: TextStyle(fontSize: 11, color: AppColors.textLight, fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  Widget _buildLegalRow(String title, VoidCallback onTap) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textDark)),
      trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textLight, size: 18),
      onTap: onTap,
    );
  }
}
