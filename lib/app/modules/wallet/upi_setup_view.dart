// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/utils/app_background_scafold.dart';
import '../../core/utils/responsive.dart';
import 'wallet_controller.dart';

class UpiSetupScreen extends StatefulWidget {
  const UpiSetupScreen({super.key});

  @override
  State<UpiSetupScreen> createState() => _UpiSetupScreenState();
}

class _UpiSetupScreenState extends State<UpiSetupScreen> {
  static const Color _navy = Color(0xFF0A2240);
  static const Color _primaryRed = Color(0xFFE30613);

  int _selectedIndex = 0;

  WalletController get _controller => Get.isRegistered<WalletController>()
      ? Get.find<WalletController>()
      : Get.put(WalletController());

  final List<Map<String, dynamic>> _upiProviders = const [
    {
      'name': 'Google Pay',
      'badge': 'G',
      'color': Color(0xFF1A73E8),
    },
    {
      'name': 'PhonePe',
      'badge': 'पे',
      'color': Color(0xFF5F259F),
    },
    {
      'name': 'Paytm',
      'badge': 'P',
      'color': Color(0xFF00BAF2),
    },
    {
      'name': 'BHIM UPI',
      'badge': 'B',
      'color': Color(0xFFFF6D00),
    },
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
              Responsive.h(10),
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
                    'UPI Setup',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: Responsive.sp(21),
                      fontWeight: FontWeight.w800,
                      color: _navy,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () {
                    showDialog<void>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('UPI Setup Help'),
                        content: const Text(
                          'Select your preferred UPI app or enter your UPI ID (e.g. name@okaxis) for instant cashback withdrawals.',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx),
                            child: const Text('Got it'),
                          ),
                        ],
                      ),
                    );
                  },
                  icon: Icon(
                    Icons.help_outline_rounded,
                    color: _navy,
                    size: Responsive.w(24),
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                Responsive.w(22),
                Responsive.h(12),
                Responsive.w(22),
                Responsive.h(24),
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 640),
                  child: Column(
                    children: [
                      // 2. UPI Branding Header
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'UPI',
                            style: TextStyle(
                              fontSize: Responsive.sp(44),
                              fontWeight: FontWeight.w900,
                              fontStyle: FontStyle.italic,
                              color: const Color(0xFF5A6570),
                              letterSpacing: 1.5,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.play_arrow_rounded,
                            color: Color(0xFFFF6D00),
                            size: 38,
                          ),
                          const Icon(
                            Icons.play_arrow_rounded,
                            color: Color(0xFF138808),
                            size: 38,
                          ),
                        ],
                      ),
                      Text(
                        'UNIFIED PAYMENTS INTERFACE',
                        style: TextStyle(
                          fontSize: Responsive.sp(11.5),
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.1,
                          color: const Color(0xFF5A6B7C),
                        ),
                      ),

                      SizedBox(height: Responsive.h(16)),

                      Text(
                        'Set up UPI for faster\nand secure payments',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: Responsive.sp(16.5),
                          fontWeight: FontWeight.w700,
                          color: _navy,
                          height: 1.35,
                        ),
                      ),

                      SizedBox(height: Responsive.h(24)),

                      // 3. UPI App Radio Selection Card
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(Responsive.r(20)),
                          boxShadow: [
                            BoxShadow(
                              color: _navy.withValues(alpha: 0.08),
                              blurRadius: 18,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: _upiProviders.length,
                          separatorBuilder: (_, _) => const Divider(
                            height: 1,
                            color: Color(0xFFEDF1F5),
                          ),
                          itemBuilder: (context, index) {
                            final item = _upiProviders[index];
                            final isSelected = index == _selectedIndex;
                            final color = item['color'] as Color;

                            return InkWell(
                              onTap: () =>
                                  setState(() => _selectedIndex = index),
                              borderRadius: BorderRadius.circular(18),
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: Responsive.w(18),
                                  vertical: Responsive.h(16),
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? const Color(0xFFFFF5F6)
                                      : Colors.transparent,
                                  borderRadius: index == 0
                                      ? BorderRadius.vertical(
                                          top:
                                              Radius.circular(Responsive.r(20)),
                                        )
                                      : index == _upiProviders.length - 1
                                          ? BorderRadius.vertical(
                                              bottom: Radius.circular(
                                                Responsive.r(20),
                                              ),
                                            )
                                          : BorderRadius.zero,
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 24,
                                      height: 24,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: isSelected
                                              ? _primaryRed
                                              : const Color(0xFFC4CFD9),
                                          width: 2.2,
                                        ),
                                      ),
                                      child: isSelected
                                          ? Center(
                                              child: Container(
                                                width: 12,
                                                height: 12,
                                                decoration: const BoxDecoration(
                                                  color: _primaryRed,
                                                  shape: BoxShape.circle,
                                                ),
                                              ),
                                            )
                                          : null,
                                    ),
                                    SizedBox(width: Responsive.w(16)),
                                    CircleAvatar(
                                      radius: 18,
                                      backgroundColor: color,
                                      child: Text(
                                        item['badge'] as String,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w900,
                                          fontSize: 15,
                                        ),
                                      ),
                                    ),
                                    SizedBox(width: Responsive.w(14)),
                                    Text(
                                      item['name'] as String,
                                      style: TextStyle(
                                        fontSize: Responsive.sp(16.5),
                                        fontWeight: isSelected
                                            ? FontWeight.w800
                                            : FontWeight.w600,
                                        color: _navy,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),

                      SizedBox(height: Responsive.h(32)),

                      // 4. Continue CTA Button
                      SizedBox(
                        width: double.infinity,
                        height: Responsive.h(54),
                        child: ElevatedButton(
                          onPressed: () async {
                            final app = _upiProviders[_selectedIndex]['name']
                                .toString();
                            await _controller.linkUpi('$app@upi');
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Connecting $app...'),
                                backgroundColor: const Color(0xFF138808),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _primaryRed,
                            foregroundColor: Colors.white,
                            elevation: 5,
                            shadowColor: _primaryRed.withValues(alpha: 0.35),
                            shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(Responsive.r(14)),
                            ),
                          ),
                          child: Text(
                            'Continue',
                            style: TextStyle(
                              fontSize: Responsive.sp(17),
                              fontWeight: FontWeight.w800,
                            ),
                          ),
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
