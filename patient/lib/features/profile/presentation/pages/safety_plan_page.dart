// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:patient/core/theme/app_colors.dart';

class SafetyPlanPage extends StatefulWidget {
  const SafetyPlanPage({super.key});

  @override
  State<SafetyPlanPage> createState() => _SafetyPlanPageState();
}

class _SafetyPlanPageState extends State<SafetyPlanPage> {
  bool _shareWithTherapist = true;
  
  // Warning signs list
  final List<String> _warningSigns = [
    'Withdrawal from sleep cycles',
    'High irritability & anger spikes',
    'Constant negative self-talk patterns',
  ];

  // Coping steps list
  final List<String> _copingSteps = [
    'Listen to classical instrumental music',
    'Box breathing cycles for 5 minutes',
    'Go for a quick 10-minute walk outside',
  ];

  final TextEditingController _warningController = TextEditingController();
  final TextEditingController _copingController = TextEditingController();

  void _addWarningSign() {
    final text = _warningController.text.trim();
    if (text.isNotEmpty) {
      setState(() {
        _warningSigns.add(text);
        _warningController.clear();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Warning sign added.')),
      );
    }
  }

  void _addCopingStep() {
    final text = _copingController.text.trim();
    if (text.isNotEmpty) {
      setState(() {
        _copingSteps.add(text);
        _copingController.clear();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Coping step added.')),
      );
    }
  }

  void _dialNumber(String name, String number) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Dialing $name: $number')),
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
          'Crisis Safety Plan',
          style: TextStyle(fontFamily: 'Georgia', fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textDark),
        ),
        actions: [
          Row(
            children: [
              const Text('SYNC', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: AppColors.textLight)),
              const SizedBox(width: 4),
              Icon(
                Icons.cloud_done_outlined,
                color: _shareWithTherapist ? const Color(0xFF4CAF50) : AppColors.textLight,
                size: 18,
              ),
              const SizedBox(width: 14),
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header explanation
            const Text(
              'Co-authored safety plan. Share changes in real-time with Dr. Rhea Iyer to review during sessions.',
              style: TextStyle(fontSize: 13, color: AppColors.textMuted, height: 1.4),
            ),
            const SizedBox(height: 16),

            // Share settings toggle
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade100),
              ),
              child: SwitchListTile(
                activeColor: AppColors.primary,
                title: const Text('Share with therapist', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold)),
                subtitle: const Text('Dr. Iyer can view edits to your safety plan.', style: TextStyle(fontSize: 11.5)),
                value: _shareWithTherapist,
                onChanged: (val) => setState(() => _shareWithTherapist = val),
              ),
            ),
            const SizedBox(height: 20),

            // 1. Warning signs (Reorderable List)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('1. WARNING SIGNS', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: AppColors.textLight, letterSpacing: 0.8)),
                GestureDetector(
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        backgroundColor: Colors.white,
                        title: const Text('Add Warning Sign', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        content: TextField(
                          controller: _warningController,
                          decoration: const InputDecoration(hintText: 'e.g. Feeling restless at night...'),
                        ),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
                          TextButton(
                            onPressed: () {
                              _addWarningSign();
                              Navigator.pop(context);
                            },
                            child: const Text('Add'),
                          ),
                        ],
                      ),
                    );
                  },
                  child: const Text('ADD SIGN', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primary)),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.grey.shade100),
              ),
              child: ReorderableListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _warningSigns.length,
                onReorder: (oldIndex, newIndex) {
                  setState(() {
                    if (newIndex > oldIndex) newIndex -= 1;
                    final item = _warningSigns.removeAt(oldIndex);
                    _warningSigns.insert(newIndex, item);
                  });
                },
                itemBuilder: (context, index) {
                  final sign = _warningSigns[index];
                  return ListTile(
                    key: ValueKey(sign),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                    leading: const Icon(Icons.warning_amber_rounded, color: Color(0xFFF2A33A), size: 18),
                    title: Text(sign, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textDark)),
                    trailing: const Icon(Icons.drag_handle_rounded, color: AppColors.textLight, size: 18),
                  );
                },
              ),
            ),
            const SizedBox(height: 20),

            // 2. Coping steps alone
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('2. COPING STEPS I CAN TAKE ALONE', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: AppColors.textLight, letterSpacing: 0.8)),
                GestureDetector(
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        backgroundColor: Colors.white,
                        title: const Text('Add Coping Step', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        content: TextField(
                          controller: _copingController,
                          decoration: const InputDecoration(hintText: 'e.g. Write inside journal app...'),
                        ),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
                          TextButton(
                            onPressed: () {
                              _addCopingStep();
                              Navigator.pop(context);
                            },
                            child: const Text('Add'),
                          ),
                        ],
                      ),
                    );
                  },
                  child: const Text('ADD STEP', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primary)),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.grey.shade100),
              ),
              child: Column(
                children: List.generate(_copingSteps.length, (index) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          margin: const EdgeInsets.only(top: 2),
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(color: Color(0xFFEFF3F8), shape: BoxShape.circle),
                          child: Text('${index + 1}', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.primary)),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            _copingSteps[index],
                            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textDark, height: 1.3),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ),
            ),
            const SizedBox(height: 20),

            // 3. Contacts (People I can reach out to)
            const Text('3. PEOPLE I CAN REACH OUT TO', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: AppColors.textLight, letterSpacing: 0.8)),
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
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.person_outline_rounded, color: AppColors.primary),
                    title: const Text('Dad', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold)),
                    subtitle: const Text('+91 98765 43210 · Tap to call', style: TextStyle(fontSize: 11.5)),
                    trailing: const Icon(Icons.phone_rounded, color: Color(0xFF4CAF50), size: 18),
                    onTap: () => _dialNumber('Dad', '+91 98765 43210'),
                  ),
                  const Divider(height: 12, thickness: 0.8),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.person_outline_rounded, color: AppColors.primary),
                    title: const Text('Rohan', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold)),
                    subtitle: const Text('+91 99999 88888 · Friend', style: TextStyle(fontSize: 11.5)),
                    trailing: const Icon(Icons.phone_rounded, color: Color(0xFF4CAF50), size: 18),
                    onTap: () => _dialNumber('Rohan', '+91 99999 88888'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // 4. Professionals & Crisis Helplines
            const Text('4. PROFESSIONAL SUPPORT & CRISIS LINES', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: AppColors.textLight, letterSpacing: 0.8)),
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
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.local_hospital_outlined, color: Color(0xFFE53935)),
                    title: const Text('BMN Clinic Support helpline', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold)),
                    subtitle: const Text('+91 80 4123 4567 · Local clinic support', style: TextStyle(fontSize: 11.5)),
                    trailing: const Icon(Icons.phone_rounded, color: Color(0xFF4CAF50), size: 18),
                    onTap: () => _dialNumber('Clinic Support', '+91 80 4123 4567'),
                  ),
                  const Divider(height: 12, thickness: 0.8),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.support_agent_outlined, color: Color(0xFFE53935)),
                    title: const Text('Vandrevala Crisis Helpline', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold)),
                    subtitle: const Text('1860 2662 345 · 24/7 National Mental Health Line', style: TextStyle(fontSize: 11.5)),
                    trailing: const Icon(Icons.phone_rounded, color: Color(0xFF4CAF50), size: 18),
                    onTap: () => _dialNumber('Vandrevala Helpline', '1860 2662 345'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}
