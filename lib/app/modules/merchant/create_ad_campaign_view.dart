// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/utils/app_background_scafold.dart';
import '../../core/utils/responsive.dart';
import 'merchant_ads_controller.dart';

/// Merchant screen to configure and launch a promotional ad campaign.
class CreateAdCampaignScreen extends StatefulWidget {
  const CreateAdCampaignScreen({super.key});

  @override
  State<CreateAdCampaignScreen> createState() => _CreateAdCampaignScreenState();
}

class _CreateAdCampaignScreenState extends State<CreateAdCampaignScreen> {
  static const Color _navy = Color(0xFF0A2240);
  static const Color _primaryRed = Color(0xFFE30613);

  late final MerchantAdsController _controller;
  final _titleController = TextEditingController();
  final _detailsController = TextEditingController();
  DateTime _validTillDate = DateTime.now().add(const Duration(days: 30));
  late String _validTill;

  @override
  void initState() {
    super.initState();
    _controller = Get.isRegistered<MerchantAdsController>()
        ? Get.find<MerchantAdsController>()
        : Get.put(MerchantAdsController());
    _validTill = _formatDate(_validTillDate);
  }

  String _formatDate(DateTime dt) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
  }

  @override
  void dispose() {
    _titleController.dispose();
    _detailsController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _validTillDate,
      firstDate: now,
      lastDate: DateTime(now.year + 3, 12, 31),
    );
    if (picked != null) {
      setState(() {
        _validTillDate = picked;
        _validTill = _formatDate(picked);
      });
    }
  }

  Future<void> _onSubmit() async {
    final title = _titleController.text.trim();
    final details = _detailsController.text.trim();
    if (title.isEmpty || details.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter campaign title and offer details'),
        ),
      );
      return;
    }
    await _controller.createCampaign(
      title: title,
      description: details,
      validTill: _validTillDate,
    );
  }

  @override
  Widget build(BuildContext context) {
    final horizontalPad = Responsive.horizontalPadding(context);

    return AppBackgroundScaffold(
      overlayOpacity: 0.2,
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
                    'Create Ad Campaign',
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: Responsive.sp(20.5),
                      fontWeight: FontWeight.w800,
                      color: _navy,
                    ),
                  ),
                ),
                SizedBox(width: Responsive.w(38)),
              ],
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                horizontalPad,
                Responsive.h(6),
                horizontalPad,
                Responsive.h(28),
              ),
              child: ResponsiveContainer(
                child: Column(
                  children: [
                    // 2. Live Campaign Preview Banner
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.fromLTRB(
                        Responsive.w(18),
                        Responsive.h(14),
                        Responsive.w(18),
                        Responsive.h(22),
                      ),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF311B92), Color(0xFF7B1FA2)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(Responsive.r(20)),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF4A148C).withValues(alpha: 0.3),
                            blurRadius: 16,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Align(
                            alignment: Alignment.topRight,
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: Responsive.w(10),
                                vertical: Responsive.h(4),
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.18),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                'Campaign Preview',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: Responsive.sp(11),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(height: Responsive.h(6)),
                          Text(
                            _titleController.text.isEmpty
                                ? 'Campaign Title'
                                : _titleController.text,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: Responsive.sp(24),
                              fontWeight: FontWeight.w900,
                              color: const Color(0xFFFFD54F),
                            ),
                          ),
                          SizedBox(height: Responsive.h(4)),
                          Text(
                            _detailsController.text.isEmpty
                                ? 'Offer details preview'
                                : _detailsController.text,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: Responsive.sp(17),
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(height: Responsive.h(12)),
                          Icon(
                            Icons.card_giftcard_rounded,
                            color: const Color(0xFFFFCA28),
                            size: Responsive.sp(42),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: Responsive.h(18)),

                    // 3. Campaign Form White Card
                    Container(
                      padding: EdgeInsets.all(Responsive.w(18)),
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
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _label('Campaign Title'),
                          TextField(
                            controller: _titleController,
                            onChanged: (_) => setState(() {}),
                            style: TextStyle(
                              fontSize: Responsive.sp(15),
                              fontWeight: FontWeight.w600,
                              color: _navy,
                            ),
                            decoration: _inputDecoration(),
                          ),
                          SizedBox(height: Responsive.h(16)),
                          _label('Offer Details'),
                          TextField(
                            controller: _detailsController,
                            onChanged: (_) => setState(() {}),
                            style: TextStyle(
                              fontSize: Responsive.sp(15),
                              fontWeight: FontWeight.w600,
                              color: _navy,
                            ),
                            decoration: _inputDecoration(),
                          ),
                          SizedBox(height: Responsive.h(16)),
                          _label('Valid Till'),
                          InkWell(
                            onTap: _pickDate,
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              height: Responsive.h(50),
                              padding: EdgeInsets.symmetric(
                                horizontal: Responsive.w(14),
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF7F9FC),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: const Color(0xFFD0D7DE),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.calendar_today_outlined,
                                    color: _navy,
                                    size: Responsive.sp(20),
                                  ),
                                  SizedBox(width: Responsive.w(12)),
                                  Expanded(
                                    child: Text(
                                      _validTill,
                                      style: TextStyle(
                                        fontSize: Responsive.sp(15.5),
                                        fontWeight: FontWeight.w700,
                                        color: _navy,
                                      ),
                                    ),
                                  ),
                                  const Icon(
                                    Icons.keyboard_arrow_down_rounded,
                                    color: _navy,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: Responsive.h(24)),

                    // 4. Create Campaign CTA Button
                    SizedBox(
                      width: double.infinity,
                      height: Responsive.h(54),
                      child: Obx(
                        () => ElevatedButton(
                          onPressed:
                              _controller.isCreating.value ? null : _onSubmit,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _primaryRed,
                            foregroundColor: Colors.white,
                            elevation: 5,
                            shadowColor: _primaryRed.withValues(alpha: 0.35),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                Responsive.r(14),
                              ),
                            ),
                          ),
                          child: _controller.isCreating.value
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                    color: Colors.white,
                                  ),
                                )
                              : Text(
                                  'Create Campaign',
                                  style: TextStyle(
                                    fontSize: Responsive.sp(17),
                                    fontWeight: FontWeight.w800,
                                  ),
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

  Widget _label(String text) {
    return Padding(
      padding: EdgeInsets.only(bottom: Responsive.h(8)),
      child: Text(
        text,
        style: TextStyle(
          fontSize: Responsive.sp(15),
          fontWeight: FontWeight.w800,
          color: _navy,
        ),
      ),
    );
  }

  InputDecoration _inputDecoration() {
    return InputDecoration(
      filled: true,
      fillColor: const Color(0xFFF7F9FC),
      contentPadding: EdgeInsets.symmetric(
        horizontal: Responsive.w(14),
        vertical: Responsive.h(14),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFD0D7DE)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _primaryRed, width: 1.5),
      ),
    );
  }
}
