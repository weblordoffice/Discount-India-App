import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_responsive.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../auth/merchant_login_view.dart';
import '../merchant_controller.dart';

/// Screen 17: Create Ad Campaign (Blue & Festive Gradient Theme).
class MerchantCreateCampaignView extends StatefulWidget {
  const MerchantCreateCampaignView({super.key});

  @override
  State<MerchantCreateCampaignView> createState() =>
      _MerchantCreateCampaignViewState();
}

class _MerchantCreateCampaignViewState
    extends State<MerchantCreateCampaignView> {
  final _titleController = TextEditingController(text: 'Diwali Special Offer');
  final _offerController = TextEditingController(
    text: 'Get up to 70% OFF on top brands!',
  );
  final _validTillController = TextEditingController(text: '31 Dec 2026');

  @override
  void dispose() {
    _titleController.dispose();
    _offerController.dispose();
    _validTillController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final r = AppResponsive.of(context);
    final controller = Get.find<MerchantController>();

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        title: const Text(
          'Create Ad Campaign',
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
                // Preview Banner (Deep Royal Blue + Gold Accent)
                Container(
                  height: r.h(140),
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF064E3B), AppColors.merchantGreen],
                    ),
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.merchantGreen.withValues(alpha: 0.24),
                        blurRadius: 16,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Diwali Special',
                              style: TextStyle(
                                fontSize: r.sp(20),
                                fontWeight: FontWeight.w800,
                                color: const Color(0xFFFDE047),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Up to 70% OFF',
                              style: TextStyle(
                                fontSize: r.sp(15),
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.14),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.card_giftcard_rounded,
                          color: Color(0xFFFBBF24),
                          size: 36,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: r.h(20)),

                CustomTextField(
                  controller: _titleController,
                  label: 'Campaign Title',
                  hintText: 'Enter campaign title',
                ),
                SizedBox(height: r.h(14)),

                CustomTextField(
                  controller: _offerController,
                  label: 'Offer Details',
                  hintText: 'Enter offer details',
                  maxLines: 2,
                ),
                SizedBox(height: r.h(14)),

                CustomTextField(
                  controller: _validTillController,
                  label: 'Valid Till',
                  hintText: 'DD MMM YYYY',
                  prefixIcon: const Icon(
                    Icons.calendar_today_rounded,
                    size: 18,
                    color: AppColors.merchantGreen,
                  ),
                ),
                SizedBox(height: r.h(26)),

                CustomButton(
                  label: 'Create Campaign',
                  gradient: merchantGreenGradient,
                  onPressed: () {
                    controller.createCampaign(
                      _titleController.text.trim(),
                      _offerController.text.trim(),
                    );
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
