import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_responsive.dart';
import '../../../core/widgets/custom_button.dart';
import '../auth/merchant_login_view.dart';
import '../data/merchant_mock_data.dart';
import '../merchant_controller.dart';

/// Screen 15: Order Details & Update Delivery Status (Blue Theme).
class MerchantOrderDetailView extends StatefulWidget {
  const MerchantOrderDetailView({super.key});

  @override
  State<MerchantOrderDetailView> createState() =>
      _MerchantOrderDetailViewState();
}

class _MerchantOrderDetailViewState extends State<MerchantOrderDetailView> {
  late final DeliveryOrder _order;
  late String _selectedStatus;

  static const _steps = [
    'Order Placed',
    'Preparing',
    'Out for Delivery',
    'Delivered',
  ];

  @override
  void initState() {
    super.initState();
    _order = (Get.arguments as DeliveryOrder?) ?? MerchantMockData.orders[1];
    _selectedStatus = _order.status;
  }

  int get _activeStepIndex => switch (_selectedStatus) {
    'Delivered' => 3,
    'Out for Delivery' => 2,
    _ => 1,
  };

  @override
  Widget build(BuildContext context) {
    final r = AppResponsive.of(context);
    final controller = Get.find<MerchantController>();

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        title: const Text(
          'Order Details',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: r.maxContentWidth + 120),
          child: SingleChildScrollView(
            padding: EdgeInsets.all(r.horizontalPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Text(
                      _order.id,
                      style: TextStyle(
                        fontSize: r.sp(20),
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFDCFCE7),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        _selectedStatus,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.merchantGreen,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: r.h(10)),
                Text(
                  'Customer: ${_order.customerName}',
                  style: TextStyle(
                    fontSize: r.sp(14.5),
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(height: r.h(6)),
                Row(
                  children: [
                    const Icon(
                      Icons.phone_outlined,
                      size: 17,
                      color: AppColors.merchantGreen,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _order.phone,
                      style: TextStyle(
                        fontSize: r.sp(13.5),
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: r.h(22)),

                // 4-step Delivery Progress Stepper
                Row(
                  children: List.generate(_steps.length, (i) {
                    final done = i <= _activeStepIndex;
                    return Expanded(
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Container(
                                  height: 2.5,
                                  color: i == 0
                                      ? Colors.transparent
                                      : (done
                                          ? AppColors.success
                                          : AppColors.border),
                                ),
                              ),
                              Container(
                                width: 24,
                                height: 24,
                                decoration: BoxDecoration(
                                  color: done
                                      ? AppColors.success
                                      : AppColors.surfaceSubtle,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: done
                                        ? AppColors.success
                                        : AppColors.border,
                                  ),
                                ),
                                child: Icon(
                                  Icons.check_rounded,
                                  size: 14,
                                  color: done
                                      ? Colors.white
                                      : AppColors.textMuted,
                                ),
                              ),
                              Expanded(
                                child: Container(
                                  height: 2.5,
                                  color: i == _steps.length - 1
                                      ? Colors.transparent
                                      : (i < _activeStepIndex
                                          ? AppColors.success
                                          : AppColors.border),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            _steps[i],
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: done
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: done
                                  ? AppColors.textPrimary
                                  : AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ),
                SizedBox(height: r.h(22)),

                Text(
                  'Delivery Address',
                  style: TextStyle(
                    fontSize: r.sp(14.5),
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(height: r.h(8)),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.scaffoldBg,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.location_on_rounded,
                        color: AppColors.merchantGreen,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _order.address,
                          style: TextStyle(
                            fontSize: r.sp(13.5),
                            color: AppColors.textSecondary,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: r.h(18)),

                Text(
                  'Update Status',
                  style: TextStyle(
                    fontSize: r.sp(14.5),
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(height: r.h(8)),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border, width: 1.2),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _selectedStatus,
                      isExpanded: true,
                      items: MerchantMockData.orderStatuses
                          .map(
                            (s) => DropdownMenuItem(
                              value: s,
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.delivery_dining_rounded,
                                    color: AppColors.merchantGreen,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    s,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _selectedStatus = v);
                      },
                    ),
                  ),
                ),
                SizedBox(height: r.h(26)),

                CustomButton(
                  label: 'Update Status',
                  gradient: merchantGreenGradient,
                  onPressed: () {
                    controller.updateOrderStatus(_order.id, _selectedStatus);
                    Get.back();
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
