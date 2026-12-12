import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_responsive.dart';
import '../../../core/widgets/custom_text_field.dart';

/// Screen 9 (Merchant): Merchant Bill History (Green Theme).
class MerchantBillHistoryView extends StatefulWidget {
  const MerchantBillHistoryView({super.key});

  @override
  State<MerchantBillHistoryView> createState() =>
      _MerchantBillHistoryViewState();
}

class _MerchantBillHistoryViewState extends State<MerchantBillHistoryView> {
  String _query = '';

  static const _bills = [
    ('#BIL1256', '12 Nov, 2026 • 11:24 AM', '₹120', 'Paid'),
    ('#BIL1255', '11 Nov, 2026 • 07:15 PM', '₹85', 'Paid'),
    ('#BIL1254', '10 Nov, 2026 • 02:30 PM', '₹210', 'Paid'),
    ('#BIL1253', '09 Nov, 2026 • 06:20 PM', '₹95', 'Paid'),
    ('#BIL1252', '08 Nov, 2026 • 05:10 PM', '₹320', 'Paid'),
  ];

  @override
  Widget build(BuildContext context) {
    final r = AppResponsive.of(context);
    final filtered = _bills
        .where(
          (b) =>
              _query.trim().isEmpty ||
              b.$1.toLowerCase().contains(_query.trim().toLowerCase()),
        )
        .toList();

    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: r.maxContentWidth + 120),
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(
                  r.horizontalPadding,
                  r.h(14),
                  r.horizontalPadding,
                  r.h(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Bill History',
                      style: TextStyle(
                        fontSize: r.sp(22),
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    SizedBox(height: r.h(12)),
                    CustomTextField(
                      hintText: 'Search by Bill No. or Customer...',
                      prefixIcon: const Icon(
                        Icons.search_rounded,
                        color: AppColors.textMuted,
                        size: 20,
                      ),
                      onChanged: (v) => setState(() => _query = v),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.separated(
                  padding: EdgeInsets.symmetric(
                    horizontal: r.horizontalPadding,
                    vertical: 4,
                  ),
                  itemCount: filtered.length,
                  separatorBuilder: (_, _) => SizedBox(height: r.h(10)),
                  itemBuilder: (context, index) {
                    final (id, date, amount, status) = filtered[index];
                    return Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppColors.merchantCardStart,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.receipt_long_rounded,
                              color: AppColors.merchantGreen,
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  id,
                                  style: const TextStyle(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  date,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            amount,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFDCFCE7),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              status,
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.merchantGreen,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
