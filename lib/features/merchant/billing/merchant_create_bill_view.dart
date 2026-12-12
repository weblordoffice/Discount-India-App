import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_responsive.dart';
import '../../../core/widgets/custom_button.dart';
import '../auth/merchant_login_view.dart';

/// Screen 6 (Merchant): Create Bill (Green & Gradient Green Theme).
class MerchantCreateBillView extends StatefulWidget {
  const MerchantCreateBillView({super.key});

  @override
  State<MerchantCreateBillView> createState() => _MerchantCreateBillViewState();
}

class _MerchantCreateBillViewState extends State<MerchantCreateBillView> {
  String _selectedCustomer = 'Rahul Sharma (+91 98765 43210)';
  int _milkQty = 1;
  int _breadQty = 1;

  int get _subtotal => (_milkQty * 32) + (_breadQty * 24);

  @override
  Widget build(BuildContext context) {
    final r = AppResponsive.of(context);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        title: const Text(
          'Create Bill',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: r.maxContentWidth + 120),
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(r.horizontalPadding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Add Customer',
                        style: TextStyle(
                          fontSize: r.sp(15),
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      SizedBox(height: r.h(10)),
                      Row(
                        children: [
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton<String>(
                                  value: _selectedCustomer,
                                  isExpanded: true,
                                  items: const [
                                    'Rahul Sharma (+91 98765 43210)',
                                    'Priya Singh (+91 98765 12345)',
                                    'Walk-in Customer',
                                  ]
                                      .map(
                                        (e) => DropdownMenuItem(
                                          value: e,
                                          child: Text(
                                            e,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 13.5,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (v) {
                                    if (v != null) {
                                      setState(() => _selectedCustomer = v);
                                    }
                                  },
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          InkWell(
                            onTap: () => Get.toNamed(
                              AppRoutes.merchantCustomerQrScanner,
                            ),
                            borderRadius: BorderRadius.circular(24),
                            child: Container(
                              width: 44,
                              height: 44,
                              decoration: const BoxDecoration(
                                gradient: merchantGreenGradient,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.qr_code_scanner_rounded,
                                color: Colors.white,
                                size: 22,
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: r.h(20)),

                      Text(
                        'Products',
                        style: TextStyle(
                          fontSize: r.sp(15),
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      SizedBox(height: r.h(10)),

                      _BillProductCard(
                        name: 'Amul Milk (500ml)',
                        price: 32,
                        qty: _milkQty,
                        icon: Icons.local_drink_rounded,
                        onMinus: () {
                          if (_milkQty > 0) setState(() => _milkQty--);
                        },
                        onPlus: () => setState(() => _milkQty++),
                      ),
                      SizedBox(height: r.h(10)),
                      _BillProductCard(
                        name: 'Bread',
                        price: 24,
                        qty: _breadQty,
                        icon: Icons.bakery_dining_rounded,
                        onMinus: () {
                          if (_breadQty > 0) setState(() => _breadQty--);
                        },
                        onPlus: () => setState(() => _breadQty++),
                      ),
                      SizedBox(height: r.h(20)),

                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.merchantCardStart,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.merchantBorder),
                        ),
                        child: Row(
                          children: [
                            Text(
                              'Subtotal',
                              style: TextStyle(
                                fontSize: r.sp(16),
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              '₹$_subtotal',
                              style: TextStyle(
                                fontSize: r.sp(20),
                                fontWeight: FontWeight.w800,
                                color: AppColors.merchantGreen,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              Padding(
                padding: EdgeInsets.all(r.horizontalPadding),
                child: CustomButton(
                  label: 'Generate Bill',
                  gradient: merchantGreenGradient,
                  leadingIcon: const Icon(
                    Icons.receipt_long_rounded,
                    color: Colors.white,
                  ),
                  onPressed: () => Get.toNamed(
                    AppRoutes.merchantBillSuccess,
                    arguments: _subtotal,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BillProductCard extends StatelessWidget {
  const _BillProductCard({
    required this.name,
    required this.price,
    required this.qty,
    required this.icon,
    required this.onMinus,
    required this.onPlus,
  });

  final String name;
  final int price;
  final int qty;
  final IconData icon;
  final VoidCallback onMinus;
  final VoidCallback onPlus;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: AppColors.merchantCardStart,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: AppColors.merchantGreen, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '₹$price',
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.merchantGreen,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onMinus,
            icon: const Icon(Icons.remove_circle_outline_rounded, size: 20),
          ),
          Text(
            '$qty',
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
          ),
          IconButton(
            onPressed: onPlus,
            icon: const Icon(
              Icons.add_circle_outline_rounded,
              color: AppColors.merchantGreen,
              size: 20,
            ),
          ),
        ],
      ),
    );
  }
}
