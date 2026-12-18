import 'dart:convert';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/services/permission_service.dart';
import '../../core/utils/app_background_scafold.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/app_network_image.dart';
import 'merchant_dashboard_controller.dart';

/// Merchant store QR standee screen for customer payments and cashback scans.
class MyStoreQrScreen extends StatefulWidget {
  const MyStoreQrScreen({super.key});

  @override
  State<MyStoreQrScreen> createState() => _MyStoreQrScreenState();
}

class _MyStoreQrScreenState extends State<MyStoreQrScreen> {
  static const Color _navy = Color(0xFF0A2240);
  static const Color _primaryRed = Color(0xFFE30613);

  late final MerchantDashboardController _controller;

  @override
  void initState() {
    super.initState();
    _controller = Get.isRegistered<MerchantDashboardController>()
        ? Get.find<MerchantDashboardController>()
        : Get.put(MerchantDashboardController());
    _controller.loadStoreQr();
  }

  void _shareQr() {
    final name = _controller.storeName.value;
    final id = _controller.storeId.value.isNotEmpty
        ? _controller.storeId.value
        : 'N/A';
    final qr = _controller.qrCodeData.value;
    final shareText = qr.isNotEmpty
        ? 'Pay & earn cashback at $name (Store ID: $id) on Discount India!\nQR: $qr'
        : 'Pay & earn cashback at $name (Store ID: $id) on Discount India!';
    SharePlus.instance.share(ShareParams(text: shareText));
  }

  Widget _buildQrVisual(String qrData, bool isLoading) {
    if (isLoading && qrData.isEmpty) {
      return SizedBox(
        width: Responsive.w(200),
        height: Responsive.w(200),
        child: const Center(
          child: CircularProgressIndicator(color: _primaryRed),
        ),
      );
    }

    if (qrData.startsWith('data:image') && qrData.contains(',')) {
      try {
        final base64Str = qrData.split(',').last;
        final bytes = base64Decode(base64Str);
        return Image.memory(
          bytes,
          width: Responsive.w(200),
          height: Responsive.w(200),
          fit: BoxFit.contain,
        );
      } catch (_) {}
    }

    if (qrData.startsWith('http://') || qrData.startsWith('https://')) {
      return AppNetworkImage(
        imageUrl: qrData,
        width: Responsive.w(200),
        height: Responsive.w(200),
        fit: BoxFit.contain,
        fallbackIcon: Icons.qr_code_2_rounded,
        fallbackColor: Colors.black,
      );
    }

    return Stack(
      alignment: Alignment.center,
      children: [
        Icon(
          Icons.qr_code_2_rounded,
          size: Responsive.w(200),
          color: Colors.black,
        ),
        Container(
          width: Responsive.w(46),
          height: Responsive.w(46),
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            boxShadow: const [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 6,
              ),
            ],
          ),
          child: Image.asset(
            'assets/images/app_logo.png',
            fit: BoxFit.contain,
          ),
        ),
      ],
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
              Responsive.w(12),
              Responsive.h(10),
              Responsive.w(12),
              Responsive.h(6),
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
                    'My Store QR',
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
                IconButton(
                  onPressed: _shareQr,
                  icon: Icon(
                    Icons.share_outlined,
                    color: _navy,
                    size: Responsive.sp(22),
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: RefreshIndicator(
              onRefresh: _controller.loadStoreQr,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.fromLTRB(
                  horizontalPad,
                  Responsive.h(6),
                  horizontalPad,
                  Responsive.h(28),
                ),
                child: ResponsiveContainer(
                  child: Obx(() {
                    final sName = _controller.storeName.value;
                    final sId = _controller.storeId.value.isNotEmpty
                        ? _controller.storeId.value
                        : 'Pending';
                    final owner = _controller.ownerName.value;
                    final category = _controller.storeCategory.value;
                    final subtitle = category.isNotEmpty
                        ? '$owner • $category'
                        : owner;
                    final qrData = _controller.qrCodeData.value;
                    final isLoading = _controller.isLoadingQr.value;

                    return Column(
                      children: [
                        // 2. Storefront Badge & Name
                        Icon(
                          Icons.storefront_rounded,
                          color: _primaryRed,
                          size: Responsive.sp(58),
                        ),
                        SizedBox(height: Responsive.h(8)),
                        Text(
                          sName,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: Responsive.sp(21),
                            fontWeight: FontWeight.w800,
                            color: _navy,
                          ),
                        ),
                        SizedBox(height: Responsive.h(4)),
                        Text(
                          'Store ID: $sId',
                          style: TextStyle(
                            fontSize: Responsive.sp(13.5),
                            fontWeight: FontWeight.w700,
                            color: _navy,
                          ),
                        ),
                        SizedBox(height: Responsive.h(2)),
                        Text(
                          subtitle,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: Responsive.sp(13),
                            color: const Color(0xFF5A6B7C),
                          ),
                        ),

                        SizedBox(height: Responsive.h(18)),

                        // 3. White QR Standee Card
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.all(Responsive.w(20)),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(
                              Responsive.r(22),
                            ),
                            border: Border.all(
                              color: _primaryRed.withValues(alpha: 0.25),
                              width: 1.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: _navy.withValues(alpha: 0.08),
                                blurRadius: 18,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              _buildQrVisual(qrData, isLoading),
                              if (qrData.isNotEmpty &&
                                  !qrData.startsWith('http') &&
                                  !qrData.startsWith('data:image')) ...[
                                SizedBox(height: Responsive.h(6)),
                                SelectableText(
                                  qrData,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: Responsive.sp(12),
                                    color: const Color(0xFF5A6B7C),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                              SizedBox(height: Responsive.h(10)),
                              Text(
                                sName,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: Responsive.sp(16),
                                  fontWeight: FontWeight.w800,
                                  color: _navy,
                                ),
                              ),
                              SizedBox(height: Responsive.h(4)),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.verified_rounded,
                                    color: _controller.isVerified.value
                                        ? const Color(0xFF1976D2)
                                        : const Color(0xFF607D8B),
                                    size: Responsive.sp(16),
                                  ),
                                  SizedBox(width: Responsive.w(5)),
                                  Flexible(
                                    child: Text(
                                      _controller.isVerified.value
                                          ? 'Merchant verified'
                                          : 'Discount India Merchant',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: Responsive.sp(12.5),
                                        color: const Color(0xFF5A6B7C),
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        SizedBox(height: Responsive.h(16)),

                        // 4. Soft Pink Info Banner
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.all(Responsive.w(14)),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFEFF0),
                            borderRadius: BorderRadius.circular(
                              Responsive.r(14),
                            ),
                            border: Border.all(color: const Color(0xFFF6C6CA)),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.qr_code_scanner_rounded,
                                color: _navy,
                                size: Responsive.sp(26),
                              ),
                              SizedBox(width: Responsive.w(12)),
                              Expanded(
                                child: Text(
                                  'Ask customers to scan this QR at store to pay & earn cashback',
                                  style: TextStyle(
                                    fontSize: Responsive.sp(13.5),
                                    fontWeight: FontWeight.w600,
                                    color: _navy,
                                    height: 1.3,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        SizedBox(height: Responsive.h(18)),

                        // 5. Download QR Code CTA
                        SizedBox(
                          width: double.infinity,
                          height: Responsive.h(52),
                          child: ElevatedButton.icon(
                            onPressed: () async {
                              if (Get.isRegistered<PermissionService>()) {
                                await Get.find<PermissionService>()
                                    .requestPhotosPermission();
                              }
                              if (qrData.isNotEmpty) {
                                await Clipboard.setData(
                                  ClipboardData(text: qrData),
                                );
                              }
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Store QR saved & code copied to clipboard!',
                                  ),
                                  backgroundColor: Color(0xFF1E8E3E),
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _primaryRed,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  Responsive.r(14),
                                ),
                              ),
                            ),
                            icon: const Icon(Icons.download_rounded),
                            label: Text(
                              'Download QR Code',
                              style: TextStyle(
                                fontSize: Responsive.sp(16),
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),

                        SizedBox(height: Responsive.h(10)),

                        // 6. Share QR Code Button
                        SizedBox(
                          width: double.infinity,
                          height: Responsive.h(50),
                          child: OutlinedButton.icon(
                            onPressed: _shareQr,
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
                            icon: const Icon(Icons.share_outlined, size: 20),
                            label: Text(
                              'Share QR Code',
                              style: TextStyle(
                                fontSize: Responsive.sp(15.5),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  }),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
