// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/utils/app_background_scafold.dart';
import '../../core/utils/responsive.dart';
import 'wallet_controller.dart';

class BankDetailsScreen extends StatefulWidget {
  const BankDetailsScreen({super.key});

  @override
  State<BankDetailsScreen> createState() => _BankDetailsScreenState();
}

class _BankDetailsScreenState extends State<BankDetailsScreen> {
  static const Color _navy = Color(0xFF0A2240);
  static const Color _primaryRed = Color(0xFFE30613);
  static const Color _green = Color(0xFF1E8E3E);

  int _selectedUpi = 0;

  WalletController get _controller => Get.isRegistered<WalletController>()
      ? Get.find<WalletController>()
      : Get.put(WalletController());
  final List<Map<String, dynamic>> _upiApps = const [
    {'name': 'G Pay', 'color': Color(0xFF1A73E8)},
    {'name': 'PhonePe', 'color': Color(0xFF5F259F)},
    {'name': 'Paytm', 'color': Color(0xFF00BAF2)},
  ];

  @override
  Widget build(BuildContext context) {
    return AppBackgroundScaffold(
      overlayOpacity: 0.2,
      body: Column(
        children: [
          // 1. Header
          Padding(
            padding: EdgeInsets.fromLTRB(
              Responsive.w(12),
              Responsive.h(10),
              Responsive.w(12),
              Responsive.h(12),
            ),
            child: Row(
              children: [
                IconButton(
                  onPressed: () => Get.back<void>(),
                  icon: Icon(
                    Icons.arrow_back_ios_new_rounded,
                    color: _navy,
                    size: Responsive.w(20),
                  ),
                ),
                Expanded(
                  child: Text(
                    'Bank Details',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: Responsive.sp(21),
                      fontWeight: FontWeight.w800,
                      color: _navy,
                    ),
                  ),
                ),
                const SizedBox(width: 48),
              ],
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                Responsive.w(20),
                4,
                Responsive.w(20),
                Responsive.h(28),
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 640),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 2. Royal-Blue Verified Bank Card
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(Responsive.w(20)),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF1976D2), Color(0xFF0D47A1)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(Responsive.r(20)),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF0D47A1)
                                  .withValues(alpha: 0.3),
                              blurRadius: 16,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.account_balance_rounded,
                                  color: Colors.white,
                                  size: Responsive.w(54),
                                ),
                                SizedBox(width: Responsive.w(18)),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'HDFC Bank',
                                        style: TextStyle(
                                          fontSize: Responsive.sp(22),
                                          fontWeight: FontWeight.w900,
                                          color: Colors.white,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        '**** 4321',
                                        style: TextStyle(
                                          fontSize: Responsive.sp(18),
                                          fontWeight: FontWeight.w600,
                                          color: const Color(0xFFE3F2FD),
                                          letterSpacing: 1.5,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Align(
                              alignment: Alignment.centerRight,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: _green,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.check_rounded,
                                      color: Colors.white,
                                      size: 16,
                                    ),
                                    const SizedBox(width: 5),
                                    Text(
                                      'Verified',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w700,
                                        fontSize: Responsive.sp(13),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: Responsive.h(18)),

                      // 3. Update Bank Details White Pill Button
                      SizedBox(
                        width: double.infinity,
                        height: Responsive.h(50),
                        child: OutlinedButton.icon(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Enter new bank details below and tap Save Bank Details',
                                ),
                              ),
                            );
                          },
                          style: OutlinedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: _navy,
                            side: const BorderSide(color: Color(0xFFD5DEE7)),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(25),
                            ),
                          ),
                          icon: const Icon(Icons.edit_outlined, size: 19),
                          label: Text(
                            'Update Bank Details',
                            style: TextStyle(
                              fontSize: Responsive.sp(15.5),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),

                      SizedBox(height: Responsive.h(24)),

                      // 4. Link UPI Account Section
                      Text(
                        'Link UPI Account',
                        style: TextStyle(
                          fontSize: Responsive.sp(18),
                          fontWeight: FontWeight.w800,
                          color: _navy,
                        ),
                      ),
                      SizedBox(height: Responsive.h(12)),

                      Row(
                        children: List.generate(_upiApps.length, (i) {
                          final app = _upiApps[i];
                          final isSelected = i == _selectedUpi;
                          return Expanded(
                            child: GestureDetector(
                              onTap: () => setState(() => _selectedUpi = i),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 180),
                                height: Responsive.h(66),
                                margin: EdgeInsets.only(
                                  left: i == 0 ? 0 : 6,
                                  right: i == _upiApps.length - 1 ? 0 : 6,
                                ),
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius:
                                      BorderRadius.circular(Responsive.r(14)),
                                  border: Border.all(
                                    color: isSelected
                                        ? _primaryRed
                                        : const Color(0xFFD5DEE7),
                                    width: isSelected ? 2 : 1.2,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: _navy.withValues(alpha: 0.05),
                                      blurRadius: 10,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Text(
                                  app['name'] as String,
                                  style: TextStyle(
                                    fontSize: Responsive.sp(16),
                                    fontWeight: FontWeight.w900,
                                    color: app['color'] as Color,
                                  ),
                                ),
                              ),
                            ),
                          );
                        }),
                      ),

                      SizedBox(height: Responsive.h(18)),

                      // 5. Link UPI Red CTA Button
                      SizedBox(
                        width: double.infinity,
                        height: Responsive.h(52),
                        child: ElevatedButton(
                          onPressed: () async {
                            final selectedName =
                                _upiApps[_selectedUpi]['name'].toString();
                            await _controller.linkUpi('$selectedName@upi');
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content:
                                    Text('Linking $selectedName account...'),
                                backgroundColor: _green,
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _primaryRed,
                            foregroundColor: Colors.white,
                            elevation: 4,
                            shadowColor: _primaryRed.withValues(alpha: 0.35),
                            shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(Responsive.r(13)),
                            ),
                          ),
                          child: Text(
                            'Link UPI',
                            style: TextStyle(
                              fontSize: Responsive.sp(16.5),
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),

                      SizedBox(height: Responsive.h(18)),

                      // 6. Security Info Banner
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.symmetric(
                          horizontal: Responsive.w(16),
                          vertical: Responsive.h(14),
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEAF3FD),
                          borderRadius: BorderRadius.circular(Responsive.r(14)),
                          border: Border.all(color: const Color(0xFFC8DFF8)),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.verified_user_rounded,
                              color: Color(0xFF1976D2),
                              size: 24,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'Your data is 100% secure and encrypted',
                                style: TextStyle(
                                  fontSize: Responsive.sp(13.5),
                                  fontWeight: FontWeight.w600,
                                  color: _navy,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
