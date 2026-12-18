// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/utils/app_background_scafold.dart';
import '../../core/utils/responsive.dart';
import '../../routes/app_routes.dart';

/// Privacy Policy screen detailing data collection and security for Customers and Merchants.
class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  static const Color _navy = Color(0xFF0A2240);
  static const Color _primaryRed = Color(0xFFE30613);
  static const Color _green = Color(0xFF1E8E3E);

  @override
  Widget build(BuildContext context) {
    final horizontalPad = Responsive.horizontalPadding(context);
    const sections = [
      (
        icon: Icons.person_outline_rounded,
        title: '1. Information We Collect',
        body:
            'We collect your mobile number for OTP login, profile name, city/pincode, and for Merchants: store name, category, business address, and settlement account details.',
      ),
      (
        icon: Icons.location_on_outlined,
        title: '2. Location & Camera Permissions',
        body:
            'Location is used to discover nearby Discount India partner stores and delivery distances. Camera access is used only when scanning store/customer QR codes or product barcodes.',
      ),
      (
        icon: Icons.account_balance_wallet_outlined,
        title: '3. Wallet, Bills & Payout Data',
        body:
            'Digital receipts, cashback rewards, family wallet transfers, and merchant settlement records are stored securely to process transactions and prevent fraud.',
      ),
      (
        icon: Icons.shield_outlined,
        title: '4. Data Security & Encryption',
        body:
            'All API requests are transmitted over encrypted HTTPS connections. Access tokens and bank/UPI payout details are protected and never sold to third parties.',
      ),
      (
        icon: Icons.manage_accounts_outlined,
        title: '5. Your Rights & Support',
        body:
            'You can update your Customer or Store profile at any time, or contact our support team at support@discountindia.in for data correction or account deletion requests.',
      ),
    ];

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
                    'Privacy Policy',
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
                  children: [
                    // Hero Card
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(Responsive.w(16)),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE6F7EA),
                        borderRadius: BorderRadius.circular(Responsive.r(18)),
                        border: Border.all(color: const Color(0xFFB7E4C7)),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: Responsive.r(24),
                            backgroundColor: _green,
                            child: Icon(
                              Icons.verified_user_rounded,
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
                                  'Your Privacy Matters',
                                  style: TextStyle(
                                    fontSize: Responsive.sp(16.5),
                                    fontWeight: FontWeight.w800,
                                    color: _navy,
                                  ),
                                ),
                                SizedBox(height: Responsive.h(2)),
                                Text(
                                  'Applies to Customer & Merchant Apps • Dec 2026',
                                  style: TextStyle(
                                    fontSize: Responsive.sp(12),
                                    color: const Color(0xFF1F5E38),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: Responsive.h(16)),

                    ...sections.map((section) {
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
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CircleAvatar(
                              radius: Responsive.r(18),
                              backgroundColor: _primaryRed.withValues(
                                alpha: 0.1,
                              ),
                              child: Icon(
                                section.icon,
                                color: _primaryRed,
                                size: Responsive.sp(19),
                              ),
                            ),
                            SizedBox(width: Responsive.w(12)),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    section.title,
                                    style: TextStyle(
                                      fontSize: Responsive.sp(15.5),
                                      fontWeight: FontWeight.w800,
                                      color: _navy,
                                    ),
                                  ),
                                  SizedBox(height: Responsive.h(6)),
                                  Text(
                                    section.body,
                                    style: TextStyle(
                                      fontSize: Responsive.sp(13.5),
                                      color: const Color(0xFF4A5D73),
                                      height: 1.45,
                                    ),
                                  ),
                                ],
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
                        onPressed: () => Get.offNamed(AppRoutes.termsOfUse),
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
                        icon: const Icon(Icons.description_outlined, size: 20),
                        label: Text(
                          'Read Terms of Use',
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
