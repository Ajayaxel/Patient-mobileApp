// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:patient/core/theme/app_colors.dart';

class BillingPage extends StatefulWidget {
  const BillingPage({super.key});

  @override
  State<BillingPage> createState() => _BillingPageState();
}

class _BillingPageState extends State<BillingPage> {
  // Mock invoice class
  final List<Map<String, dynamic>> _invoices = [
    {'id': 'INV-1092', 'date': '28 May 2026', 'amount': '₹1,500', 'isDownloading': false, 'downloaded': false},
    {'id': 'INV-1042', 'date': '21 May 2026', 'amount': '₹1,500', 'isDownloading': false, 'downloaded': false},
    {'id': 'INV-0987', 'date': '14 May 2026', 'amount': '₹1,500', 'isDownloading': false, 'downloaded': false},
    {'id': 'INV-0922', 'date': '07 May 2026', 'amount': '₹1,500', 'isDownloading': false, 'downloaded': false},
  ];

  void _downloadInvoice(int index) {
    if (_invoices[index]['downloaded']) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${_invoices[index]['id']} already downloaded!')),
      );
      return;
    }

    setState(() {
      _invoices[index]['isDownloading'] = true;
    });

    // Simulate download delay
    Future.delayed(const Duration(seconds: 1), () {
      if (!mounted) return;
      setState(() {
        _invoices[index]['isDownloading'] = false;
        _invoices[index]['downloaded'] = true;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${_invoices[index]['id']} downloaded to local storage!')),
      );
    });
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
          'Billing & Subscription',
          style: TextStyle(fontFamily: 'Georgia', fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textDark),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Current Plan Box
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF1B223C), // Navy/Midnight
                    Color(0xFF38251C), // Deep Chocolate
                  ],
                ),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 15, offset: const Offset(0, 8)),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'CURRENT ARRANGEMENT',
                        style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Color(0xFFEADBCE), letterSpacing: 1.0),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          'CLINIC-PAID',
                          style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Corporate Care Plan',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Colors.white),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Fully covered by BMN Healthcare Partners. Zero session co-pay or fees.',
                    style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500, color: Colors.white60, height: 1.4),
                  ),
                  const SizedBox(height: 16),
                  const Divider(color: Colors.white12, height: 1),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: const [
                      Text('Renewal date: 15 Aug 2026', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: Colors.white60)),
                      Text('4 sessions/month', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: Color(0xFFEADBCE))),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Payment Methods
            const Text('PAYMENT METHODS', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: AppColors.textLight, letterSpacing: 0.8)),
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
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF3F8),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text('VISA', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary, fontSize: 13)),
                      ),
                      const SizedBox(width: 14),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Visa ending in 4242', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold, color: AppColors.textDark)),
                            SizedBox(height: 2),
                            Text('Expiry 08/29 · Default payment method', style: TextStyle(fontSize: 11, color: AppColors.textLight)),
                          ],
                        ),
                      ),
                      const Icon(Icons.check_circle_rounded, color: AppColors.primary, size: 18),
                    ],
                  ),
                  const Divider(height: 24, thickness: 0.8),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF3F8),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text('UPI', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary, fontSize: 13)),
                      ),
                      const SizedBox(width: 14),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('aanya@upi', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold, color: AppColors.textDark)),
                            SizedBox(height: 2),
                            Text('Unified Payments Interface', style: TextStyle(fontSize: 11, color: AppColors.textLight)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 24, thickness: 0.8),
                  GestureDetector(
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Add Payment Method flow triggered.')),
                      );
                    },
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Icon(Icons.add_rounded, color: AppColors.primary, size: 18),
                        SizedBox(width: 6),
                        Text(
                          'Add Card, UPI or Apple Pay',
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.primary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Invoices History List
            const Text('INVOICES HISTORY', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: AppColors.textLight, letterSpacing: 0.8)),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.grey.shade100),
              ),
              child: ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _invoices.length,
                separatorBuilder: (context, index) => const Divider(height: 1, thickness: 0.8),
                itemBuilder: (context, index) {
                  final inv = _invoices[index];
                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    title: Text(inv['id'], style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold)),
                    subtitle: Text(inv['date'], style: const TextStyle(fontSize: 11, color: AppColors.textLight)),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(inv['amount'], style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textDark)),
                        const SizedBox(width: 14),
                        inv['isDownloading']
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(strokeWidth: 2.0, color: AppColors.primary),
                              )
                            : GestureDetector(
                                onTap: () => _downloadInvoice(index),
                                child: Icon(
                                  inv['downloaded'] ? Icons.check_circle_outline_rounded : Icons.download_for_offline_outlined,
                                  color: inv['downloaded'] ? const Color(0xFF4CAF50) : AppColors.primary,
                                  size: 20,
                                ),
                              ),
                      ],
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 20),

            // GST / VAT Registration details
            const Text('TAX & REGISTRATION DETAILS', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: AppColors.textLight, letterSpacing: 0.8)),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.grey.shade100),
              ),
              child: Row(
                children: const [
                  Icon(Icons.business_center_outlined, color: AppColors.primary, size: 20),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'BMN Healthcare GSTIN',
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textDark),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'GSTIN: 29AAAAA1111A1Z1\nEntity: BMN Connect Services LLP',
                          style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: AppColors.textMuted, height: 1.3),
                        ),
                      ],
                    ),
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
