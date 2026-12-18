// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/utils/app_background_scafold.dart';
import '../../core/utils/responsive.dart';
import '../../routes/app_routes.dart';

/// Terms of Use screen covering both Customer and Merchant usage terms.
class TermsOfUseScreen extends StatefulWidget {
  const TermsOfUseScreen({super.key});

  @override
  State<TermsOfUseScreen> createState() => _TermsOfUseScreenState();
}

class _TermsOfUseScreenState extends State<TermsOfUseScreen> {
  static const Color _navy = Color(0xFF0A2240);
  static const Color _primaryRed = Color(0xFFE30613);
  static const Color _green = Color(0xFF1E8E3E);

  String _selectedAudience = 'All';

  final List<Map<String, String>> _sections = const [
    {
      'audience': 'All',
      'title': '1. Acceptance of Terms',
      'body':
          'By creating an account or using Discount India, you agree to comply with these Terms of Use, applicable Indian laws, and platform guidelines for fair deal discovery and billing.',
    },
    {
      'audience': 'Customer',
      'title': '2. Customer Cashback & Wallet',
      'body':
          'Cashback is credited on verified store bills generated through Discount India QR or registered mobile numbers. Wallet withdrawals are subject to minimum balance limits and valid Bank/UPI verification.',
    },
    {
      'audience': 'Customer',
      'title': '3. Reservations, Orders & Pricing',
      'body':
          'Store product prices and stock availability are maintained by partner merchants. Reserved items must be picked up within the scheduled pickup window shown on your receipt.',
    },
    {
      'audience': 'Merchant',
      'title': '4. Merchant Store & Billing Rules',
      'body':
          'Partner merchants must provide accurate store details, GST/contact information, and genuine product pricing. Bills generated via Discount India automatically calculate customer cashback and applicable 0.5% platform commission.',
    },
    {
      'audience': 'Merchant',
      'title': '5. Settlements & Payouts',
      'body':
          'Net settlement amounts after platform commission are credited to the merchant ledger and can be withdrawn to verified business Bank accounts or UPI IDs.',
    },
    {
      'audience': 'All',
      'title': '6. Prohibited Conduct & Account Suspension',
      'body':
          'Fraudulent bills, fake reviews, self-billing abuse, or misuse of promotional campaigns may result in cashback reversal and immediate suspension of Customer or Merchant accounts.',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final horizontalPad = Responsive.horizontalPadding(context);
    final filtered = _selectedAudience == 'All'
        ? _sections
        : _sections
              .where(
                (s) =>
                    s['audience'] == 'All' ||
                    s['audience'] == _selectedAudience,
              )
              .toList();

    return AppBackgroundScaffold(
      overlayOpacity: 0.22,
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              Responsive.w(12),
              Responsive.h(10),
              Responsive.w(12),
              Responsive.h(8),
            ),
            child: Row(
              children: [
                IconButton(
                  onPressed: () => Get.back<void>(),
                  icon: Icon(
                    Icons.arrow_back_ios_new_rounded,
                    color: _navy,
                    size: Responsive.sp(20),
                  ),
                ),
                Expanded(
                  child: Text(
                    'Terms of Use',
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
                SizedBox(width: Responsive.w(48)),
              ],
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                horizontalPad,
                Responsive.h(4),
                horizontalPad,
                Responsive.h(28),
              ),
              child: ResponsiveContainer(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Hero Summary Card
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(Responsive.w(16)),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF0A2240), Color(0xFF173B6B)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(Responsive.r(18)),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: Responsive.r(24),
                            backgroundColor: Colors.white.withValues(
                              alpha: 0.14,
                            ),
                            child: Icon(
                              Icons.description_rounded,
                              color: Colors.white,
                              size: Responsive.sp(24),
                            ),
                          ),
                          SizedBox(width: Responsive.w(14)),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Discount India Terms',
                                  style: TextStyle(
                                    fontSize: Responsive.sp(16.5),
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                ),
                                SizedBox(height: Responsive.h(2)),
                                Text(
                                  'Customer & Merchant Agreement • Updated Dec 2026',
                                  style: TextStyle(
                                    fontSize: Responsive.sp(12),
                                    color: Colors.white70,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: Responsive.h(14)),

                    // Audience Filter Pills
                    Row(
                      children: ['All', 'Customer', 'Merchant'].map((tab) {
                        final isSelected = _selectedAudience == tab;
                        return Expanded(
                          child: GestureDetector(
                            onTap: () =>
                                setState(() => _selectedAudience = tab),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              height: Responsive.h(38),
                              margin: EdgeInsets.symmetric(
                                horizontal: Responsive.w(4),
                              ),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: isSelected ? _primaryRed : Colors.white,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: isSelected
                                      ? _primaryRed
                                      : const Color(0xFFD5DEE7),
                                ),
                              ),
                              child: Text(
                                tab,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: Responsive.sp(13),
                                  fontWeight: FontWeight.w700,
                                  color: isSelected ? Colors.white : _navy,
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),

                    SizedBox(height: Responsive.h(16)),

                    ...filtered.map((section) {
                      final tag = section['audience']!;
                      return Container(
                        width: double.infinity,
                        margin: EdgeInsets.only(bottom: Responsive.h(12)),
                        padding: EdgeInsets.all(Responsive.w(16)),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(Responsive.r(16)),
                          boxShadow: [
                            BoxShadow(
                              color: _navy.withValues(alpha: 0.06),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    section['title']!,
                                    style: TextStyle(
                                      fontSize: Responsive.sp(15.5),
                                      fontWeight: FontWeight.w800,
                                      color: _navy,
                                    ),
                                  ),
                                ),
                                if (tag != 'All')
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: Responsive.w(8),
                                      vertical: Responsive.h(3),
                                    ),
                                    decoration: BoxDecoration(
                                      color: tag == 'Merchant'
                                          ? const Color(0xFFFFEFF0)
                                          : const Color(0xFFE6F7EA),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      tag,
                                      style: TextStyle(
                                        fontSize: Responsive.sp(11),
                                        fontWeight: FontWeight.w700,
                                        color: tag == 'Merchant'
                                            ? _primaryRed
                                            : _green,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            SizedBox(height: Responsive.h(8)),
                            Text(
                              section['body']!,
                              style: TextStyle(
                                fontSize: Responsive.sp(13.5),
                                color: const Color(0xFF4A5D73),
                                height: 1.45,
                              ),
                            ),
                          ],
                        ),
                      );
                    }),

                    SizedBox(height: Responsive.h(8)),

                    SizedBox(
                      width: double.infinity,
                      height: Responsive.h(50),
                      child: OutlinedButton.icon(
                        onPressed: () =>
                            Get.offNamed(AppRoutes.privacyPolicy),
                        style: OutlinedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: _navy,
                          side: const BorderSide(color: Color(0xFFD0D7DE)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              Responsive.r(14),
                            ),
                          ),
                        ),
                        icon: const Icon(Icons.privacy_tip_outlined, size: 20),
                        label: Text(
                          'Read Privacy Policy',
                          style: TextStyle(
                            fontSize: Responsive.sp(15),
                            fontWeight: FontWeight.w700,
                          ),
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
