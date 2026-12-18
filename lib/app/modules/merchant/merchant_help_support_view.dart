      // ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/utils/app_background_scafold.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/merchant_bottom_nav_bar.dart';
import '../../routes/app_routes.dart';

/// Merchant help and support center with FAQs, ticket raising, and customer care contact.
class MerchantHelpSupportScreen extends StatelessWidget {
  const MerchantHelpSupportScreen({super.key});

  Future<void> _callSupport() async {
    final uri = Uri.parse('mailto:support@discountapp.in?subject=Merchant%20Support');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  void _showFaqSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => const Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Merchant FAQs',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
            SizedBox(height: 12),
            Text(
              '• How are settlements processed?\nSettlements are credited to your linked Bank/UPI upon withdrawal (min ₹50).',
            ),
            SizedBox(height: 10),
            Text(
              '• How do customers earn cashback?\nScan customer QR or enter their mobile number while generating a bill.',
            ),
            SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  void _showTicketDialog(BuildContext context) {
    final subjectCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Raise Support Ticket'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: subjectCtrl,
              decoration: const InputDecoration(
                labelText: 'Subject',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: descCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Describe your issue',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (subjectCtrl.text.trim().isEmpty) return;
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Support ticket submitted! We will contact you soon.'),
                  backgroundColor: Color(0xFF1E8E3E),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: _primaryRed,
              foregroundColor: Colors.white,
            ),
            child: const Text('Submit'),
          ),
        ],
      ),
    );
  }

  static const Color _navy = Color(0xFF0A2240);
  static const Color _primaryRed = Color(0xFFE30613);

  @override
  Widget build(BuildContext context) {
    final horizontalPad = Responsive.horizontalPadding(context);
    const options = [
      (
        icon: Icons.help_outline_rounded,
        color: Color(0xFF1976D2),
        title: 'FAQs',
        sub: 'Find answers to common questions',
        route: null,
      ),
      (
        icon: Icons.phone_in_talk_rounded,
        color: Color(0xFF2E7D32),
        title: 'Contact Us',
        sub: 'Call, Email or Chat',
        route: null,
      ),
      (
        icon: Icons.confirmation_number_rounded,
        color: Color(0xFFF4511E),
        title: 'Raise a Ticket',
        sub: 'Get support from our team',
        route: null,
      ),
      (
        icon: Icons.description_rounded,
        color: Color(0xFF283593),
        title: 'Terms & Conditions',
        sub: 'Read our terms',
        route: AppRoutes.termsOfUse,
      ),
      (
        icon: Icons.privacy_tip_rounded,
        color: Color(0xFF1E88E5),
        title: 'Privacy Policy',
        sub: 'Your privacy is our priority',
        route: AppRoutes.privacyPolicy,
      ),
    ];

    return AppBackgroundScaffold(
      overlayOpacity: 0.22,
      bottomNavigationBar: const MerchantBottomNavBar(currentIndex: 4),
      body: Column(
        children: [
          // 1. Header
          Padding(
            padding: EdgeInsets.fromLTRB(
              Responsive.w(16),
              Responsive.h(12),
              Responsive.w(16),
              Responsive.h(10),
            ),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => Get.back<void>(),
                  child: const CircleAvatar(
                    radius: 19,
                    backgroundColor: _navy,
                    child: Icon(
                      Icons.arrow_back_ios_new_rounded,
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    'Help & Support',
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: Responsive.sp(21),
                      fontWeight: FontWeight.w800,
                      color: _navy,
                    ),
                  ),
                ),
                const CircleAvatar(
                  radius: 19,
                  backgroundColor: _navy,
                  child: Icon(
                    Icons.headset_mic_rounded,
                    color: Colors.white,
                    size: 19,
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                horizontalPad,
                Responsive.h(4),
                horizontalPad,
                Responsive.h(24),
              ),
              child: ResponsiveContainer(
                child: Column(
                  children: [
                    // 2. Soft Blush-Red Hero Support Banner
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(Responsive.w(18)),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFEDF0),
                        borderRadius: BorderRadius.circular(Responsive.r(20)),
                        border: Border.all(color: const Color(0xFFF6C6CC)),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: Responsive.r(32),
                            backgroundColor: _primaryRed,
                            child: Icon(
                              Icons.support_agent_rounded,
                              color: Colors.white,
                              size: Responsive.sp(38),
                            ),
                          ),
                          SizedBox(width: Responsive.w(16)),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "We're Here to Help!",
                                  style: TextStyle(
                                    fontSize: Responsive.sp(18.5),
                                    fontWeight: FontWeight.w900,
                                    color: _navy,
                                  ),
                                ),
                                SizedBox(height: Responsive.h(4)),
                                Text(
                                  'Get quick support for any issue.',
                                  style: TextStyle(
                                    fontSize: Responsive.sp(13.5),
                                    color: const Color(0xFF4A5D73),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: Responsive.h(16)),

                    // 3. Support Options White Card
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(Responsive.r(20)),
                        boxShadow: [
                          BoxShadow(
                            color: _navy.withValues(alpha: 0.06),
                            blurRadius: 14,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: options.length,
                          separatorBuilder: (_, _) => const Divider(
                            height: 1,
                            indent: 70,
                            color: Color(0xFFEDF1F5),
                          ),
                          itemBuilder: (context, index) {
                            final opt = options[index];
                            return ListTile(
                              onTap: () {
                                if (opt.route != null) {
                                  Get.toNamed(opt.route!);
                                } else if (opt.title == 'FAQs') {
                                  _showFaqSheet(context);
                                } else if (opt.title == 'Contact Us') {
                                  _callSupport();
                                } else if (opt.title == 'Raise a Ticket') {
                                  _showTicketDialog(context);
                                }
                              },
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: Responsive.w(16),
                                vertical: Responsive.h(4),
                              ),
                              leading: CircleAvatar(
                                radius: Responsive.r(21),
                                backgroundColor: opt.color,
                                child: Icon(
                                  opt.icon,
                                  color: Colors.white,
                                  size: Responsive.sp(22),
                                ),
                              ),
                              title: Text(
                                opt.title,
                                style: TextStyle(
                                  fontSize: Responsive.sp(15.5),
                                  fontWeight: FontWeight.w800,
                                  color: _navy,
                                ),
                              ),
                              subtitle: Text(
                                opt.sub,
                                style: TextStyle(
                                  fontSize: Responsive.sp(12.5),
                                  color: const Color(0xFF5A6B7C),
                                ),
                              ),
                              trailing: const Icon(
                                Icons.chevron_right_rounded,
                                color: Color(0xFF8C9AA8),
                              ),
                            );
                          },
                        ),
                      ),
                    ),

                    SizedBox(height: Responsive.h(16)),

                    // 4. Customer Care Contact Card
                    InkWell(
                      onTap: _callSupport,
                      borderRadius: BorderRadius.circular(Responsive.r(18)),
                      child: Container(
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(
                        horizontal: Responsive.w(18),
                        vertical: Responsive.h(16),
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFEDF0),
                        borderRadius: BorderRadius.circular(Responsive.r(18)),
                        border: Border.all(color: const Color(0xFFF6C6CC)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.headset_mic_rounded,
                            color: _navy,
                            size: Responsive.sp(34),
                          ),
                          SizedBox(width: Responsive.w(16)),
                          Flexible(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Customer Care',
                                  style: TextStyle(
                                    fontSize: Responsive.sp(15.5),
                                    fontWeight: FontWeight.w800,
                                    color: _navy,
                                  ),
                                ),
                                SizedBox(height: Responsive.h(2)),
                                Text(
                                  'support@discountapp.in',
                                  style: TextStyle(
                                    fontSize: Responsive.sp(16),
                                    fontWeight: FontWeight.w900,
                                    color: _primaryRed,
                                  ),
                                ),
                                SizedBox(height: Responsive.h(2)),
                                Text(
                                  '(Mon - Sat, 9 AM - 9 PM)',
                                  style: TextStyle(
                                    fontSize: Responsive.sp(12.5),
                                    color: const Color(0xFF5A6B7C),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
