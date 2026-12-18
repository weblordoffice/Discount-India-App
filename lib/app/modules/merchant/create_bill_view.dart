// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../core/utils/app_background_scafold.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/app_state_view.dart';
import '../../routes/app_routes.dart';
import 'merchant_billing_controller.dart';

/// Merchant billing screen to select/scan a customer, add items, and generate a bill.
class CreateBillScreen extends StatefulWidget {
  const CreateBillScreen({super.key});

  @override
  State<CreateBillScreen> createState() => _CreateBillScreenState();
}

class _CreateBillScreenState extends State<CreateBillScreen> {
  static const Color _navy = Color(0xFF0A2240);
  static const Color _primaryRed = Color(0xFFE30613);
  static const Color _green = Color(0xFF1E8E3E);

  late final MerchantBillingController _controller;
  final _customerPhoneCtrl = TextEditingController();
  final _customerPhoneFocus = FocusNode();

  static const List<String> _paymentMethods = ['Cash', 'UPI', 'Wallet'];

  @override
  void initState() {
    super.initState();
    _controller = Get.isRegistered<MerchantBillingController>()
        ? Get.find<MerchantBillingController>()
        : Get.put(MerchantBillingController());
    _customerPhoneCtrl.text = _controller.customerPhone.value;
    _controller.searchCatalogProducts();
  }

  @override
  void dispose() {
    _customerPhoneCtrl.dispose();
    _customerPhoneFocus.dispose();
    super.dispose();
  }

  Future<void> _scanCustomerQr() async {
    final result = await Get.toNamed(AppRoutes.customerQrScanner);
    if (result is Map) {
      if (result['qr'] != null) {
        _controller.applyScannedCustomer(result['qr'].toString());
        _customerPhoneCtrl.text = _controller.customerPhone.value;
      } else if (result['manual'] == true) {
        _customerPhoneFocus.requestFocus();
      }
    }
  }

  void _showProductPickerSheet() {
    final searchCtrl = TextEditingController();
    _controller.searchCatalogProducts();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.72,
        maxChildSize: 0.92,
        minChildSize: 0.45,
        builder: (_, scrollCtrl) => Padding(
          padding: EdgeInsets.fromLTRB(
            18,
            16,
            18,
            MediaQuery.of(ctx).viewInsets.bottom + 16,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Add Product to Bill',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: _navy,
                      ),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () {
                      Navigator.pop(ctx);
                      _showCustomItemDialog();
                    },
                    icon: const Icon(Icons.add_circle_outline, size: 18),
                    label: const Text('Custom Item'),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                controller: searchCtrl,
                onChanged: _controller.searchCatalogProducts,
                decoration: InputDecoration(
                  hintText: 'Search catalog products...',
                  prefixIcon: const Icon(Icons.search_rounded),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  isDense: true,
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: Obx(() {
                  if (_controller.isSearchingProducts.value &&
                      _controller.catalogProducts.isEmpty) {
                    return const Center(
                      child: CircularProgressIndicator(color: _primaryRed),
                    );
                  }
                  if (_controller.catalogProducts.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            'No matching catalog products found',
                            style: TextStyle(color: Color(0xFF5A6B7C)),
                          ),
                          const SizedBox(height: 10),
                          OutlinedButton.icon(
                            onPressed: () {
                              Navigator.pop(ctx);
                              _showCustomItemDialog();
                            },
                            icon: const Icon(Icons.add),
                            label: const Text('Add Custom Item'),
                          ),
                        ],
                      ),
                    );
                  }
                  return ListView.separated(
                    controller: scrollCtrl,
                    itemCount: _controller.catalogProducts.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (_, idx) {
                      final p = _controller.catalogProducts[idx];
                      final id = (p['id'] ?? p['_id'])?.toString();
                      final name =
                          (p['name'] ?? p['title'] ?? 'Product').toString();
                      final priceNum =
                          (p['price'] ?? p['mrp'] ?? p['sellingPrice'] ?? 0)
                              as num;
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: _navy,
                          ),
                        ),
                        subtitle: Text(
                          '₹${priceNum.toStringAsFixed(priceNum % 1 == 0 ? 0 : 2)}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            color: _green,
                          ),
                        ),
                        trailing: ElevatedButton(
                          onPressed: () {
                            _controller.addProductItem(
                              productId: id,
                              name: name,
                              price: priceNum.toDouble(),
                            );
                            Navigator.pop(ctx);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _primaryRed,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                          ),
                          child: const Text('Add'),
                        ),
                      );
                    },
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showCustomItemDialog() {
    final nameCtrl = TextEditingController();
    final priceCtrl = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Custom Item'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(
                labelText: 'Item Name',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: priceCtrl,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Price (₹)',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final name = nameCtrl.text.trim();
              final price = double.tryParse(priceCtrl.text.trim()) ?? 0;
              if (name.isEmpty || price <= 0) return;
              _controller.addProductItem(name: name, price: price);
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: _primaryRed,
              foregroundColor: Colors.white,
            ),
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  String _formatMoney(double value) {
    return value % 1 == 0 ? value.toInt().toString() : value.toStringAsFixed(2);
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
                    'Create Bill',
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
                  onPressed: _scanCustomerQr,
                  icon: Icon(
                    Icons.qr_code_scanner_rounded,
                    color: _navy,
                    size: Responsive.sp(24),
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                horizontalPad,
                Responsive.h(6),
                horizontalPad,
                Responsive.h(20),
              ),
              child: ResponsiveContainer(
                child: Obx(() {
                  final subtotal = _controller.subtotal;
                  final total = _controller.totalAmount;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 2. Customer Section
                      Text(
                        'Customer Details',
                        style: TextStyle(
                          fontSize: Responsive.sp(16.5),
                          fontWeight: FontWeight.w800,
                          color: _navy,
                        ),
                      ),
                      SizedBox(height: Responsive.h(10)),
                      Container(
                        padding: EdgeInsets.all(Responsive.w(12)),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(Responsive.r(18)),
                          boxShadow: [
                            BoxShadow(
                              color: _navy.withValues(alpha: 0.06),
                              blurRadius: 14,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: Responsive.r(20),
                              backgroundColor: const Color(0xFFE8F1FC),
                              child: Icon(
                                Icons.person_outline_rounded,
                                color: _navy,
                                size: Responsive.sp(20),
                              ),
                            ),
                            SizedBox(width: Responsive.w(10)),
                            Expanded(
                              child: TextField(
                                controller: _customerPhoneCtrl,
                                focusNode: _customerPhoneFocus,
                                keyboardType: TextInputType.phone,
                                maxLength: 10,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                ],
                                onChanged: (v) =>
                                    _controller.customerPhone.value = v,
                                style: TextStyle(
                                  fontSize: Responsive.sp(14),
                                  fontWeight: FontWeight.w700,
                                  color: _navy,
                                ),
                                decoration: InputDecoration(
                                  hintText: 'Customer Mobile (10 digits)',
                                  hintStyle: TextStyle(
                                    fontSize: Responsive.sp(13),
                                    color: const Color(0xFF8C9AA8),
                                    fontWeight: FontWeight.w400,
                                  ),
                                  counterText: '',
                                  isDense: true,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: const BorderSide(
                                      color: Color(0xFFD5DEE7),
                                    ),
                                  ),
                                  contentPadding: EdgeInsets.symmetric(
                                    horizontal: Responsive.w(12),
                                    vertical: Responsive.h(10),
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(width: Responsive.w(10)),
                            InkWell(
                              onTap: _scanCustomerQr,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  CircleAvatar(
                                    radius: Responsive.r(16),
                                    backgroundColor: const Color(0xFF1976D2),
                                    child: Icon(
                                      Icons.qr_code_scanner_rounded,
                                      color: Colors.white,
                                      size: Responsive.sp(18),
                                    ),
                                  ),
                                  SizedBox(height: Responsive.h(2)),
                                  Text(
                                    'Scan QR',
                                    style: TextStyle(
                                      fontSize: Responsive.sp(10.5),
                                      fontWeight: FontWeight.w700,
                                      color: const Color(0xFF1976D2),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (_controller.customerName.value.isNotEmpty ||
                          _controller.customerQrCode.value.isNotEmpty) ...[
                        SizedBox(height: Responsive.h(6)),
                        Text(
                          'Scanned: ${_controller.customerName.value.isNotEmpty ? _controller.customerName.value : _controller.customerQrCode.value}',
                          style: TextStyle(
                            fontSize: Responsive.sp(12),
                            fontWeight: FontWeight.w700,
                            color: _green,
                          ),
                        ),
                      ],

                      SizedBox(height: Responsive.h(18)),

                      // 3. Products Header
                      Row(
                        children: [
                          Text(
                            'Products',
                            style: TextStyle(
                              fontSize: Responsive.sp(16.5),
                              fontWeight: FontWeight.w800,
                              color: _navy,
                            ),
                          ),
                          SizedBox(width: Responsive.w(8)),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: Responsive.w(10),
                              vertical: Responsive.h(3),
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE8EEF5),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '(${_controller.items.length} items)',
                              style: TextStyle(
                                fontSize: Responsive.sp(12),
                                fontWeight: FontWeight.w700,
                                color: _navy,
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: Responsive.h(10)),

                      if (_controller.items.isEmpty)
                        const Padding(
                          padding: EdgeInsets.only(bottom: 12),
                          child: AppEmptyState(
                            icon: Icons.shopping_cart_outlined,
                            title: 'No items added yet',
                            subtitle: 'Tap Add Product below to build the bill',
                          ),
                        )
                      else
                        ...List.generate(_controller.items.length, (index) {
                          final item = _controller.items[index];
                          final price =
                              (item['price'] as num?)?.toDouble() ?? 0.0;
                          final qty = (item['qty'] as num?)?.toInt() ?? 1;
                          return Container(
                            margin: EdgeInsets.only(bottom: Responsive.h(10)),
                            padding: EdgeInsets.all(Responsive.w(12)),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(
                                Responsive.r(16),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: _navy.withValues(alpha: 0.05),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: Responsive.w(44),
                                  height: Responsive.w(44),
                                  decoration: BoxDecoration(
                                    color: _primaryRed.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(
                                      Responsive.r(12),
                                    ),
                                  ),
                                  child: Icon(
                                    Icons.inventory_2_rounded,
                                    color: _primaryRed,
                                    size: Responsive.sp(22),
                                  ),
                                ),
                                SizedBox(width: Responsive.w(10)),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        (item['name'] ?? 'Item').toString(),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: Responsive.sp(14),
                                          fontWeight: FontWeight.w700,
                                          color: _navy,
                                        ),
                                      ),
                                      SizedBox(height: Responsive.h(3)),
                                      Text(
                                        '₹${_formatMoney(price)}',
                                        style: TextStyle(
                                          fontSize: Responsive.sp(15),
                                          fontWeight: FontWeight.w900,
                                          color: _navy,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  height: Responsive.h(34),
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: const Color(0xFFD5DEE7),
                                    ),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      InkWell(
                                        onTap: () =>
                                            _controller.decrementQty(index),
                                        child: Padding(
                                          padding: EdgeInsets.symmetric(
                                            horizontal: Responsive.w(7),
                                          ),
                                          child: Icon(
                                            Icons.remove_rounded,
                                            size: Responsive.sp(16),
                                            color: _navy,
                                          ),
                                        ),
                                      ),
                                      Text(
                                        '$qty',
                                        style: TextStyle(
                                          fontSize: Responsive.sp(13.5),
                                          fontWeight: FontWeight.w800,
                                          color: _navy,
                                        ),
                                      ),
                                      InkWell(
                                        onTap: () =>
                                            _controller.incrementQty(index),
                                        child: Padding(
                                          padding: EdgeInsets.symmetric(
                                            horizontal: Responsive.w(7),
                                          ),
                                          child: Icon(
                                            Icons.add_rounded,
                                            size: Responsive.sp(16),
                                            color: _navy,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(width: Responsive.w(8)),
                                InkWell(
                                  onTap: () => _controller.removeItem(index),
                                  borderRadius: BorderRadius.circular(8),
                                  child: Container(
                                    padding: EdgeInsets.all(Responsive.w(7)),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFFEBEE),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Icon(
                                      Icons.delete_outline_rounded,
                                      color: _primaryRed,
                                      size: Responsive.sp(18),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),

                      // 5. Add Product Button
                      InkWell(
                        onTap: _showProductPickerSheet,
                        borderRadius: BorderRadius.circular(Responsive.r(14)),
                        child: Container(
                          width: double.infinity,
                          height: Responsive.h(46),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.9),
                            borderRadius: BorderRadius.circular(
                              Responsive.r(14),
                            ),
                            border: Border.all(
                              color: const Color(0xFFB0BEC5),
                              width: 1.2,
                            ),
                          ),
                          padding: EdgeInsets.symmetric(
                            horizontal: Responsive.w(12),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.add_shopping_cart_rounded,
                                color: _navy,
                                size: Responsive.sp(20),
                              ),
                              SizedBox(width: Responsive.w(8)),
                              Flexible(
                                child: Text(
                                  'Add Product / Custom Item',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: Responsive.sp(14.5),
                                    fontWeight: FontWeight.w700,
                                    color: _navy,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      SizedBox(height: Responsive.h(16)),

                      // Payment Method Selector
                      Text(
                        'Payment Method',
                        style: TextStyle(
                          fontSize: Responsive.sp(15.5),
                          fontWeight: FontWeight.w800,
                          color: _navy,
                        ),
                      ),
                      SizedBox(height: Responsive.h(8)),
                      Row(
                        children: _paymentMethods.map((method) {
                          final selected =
                              _controller.paymentMethod.value == method;
                          return Expanded(
                            child: GestureDetector(
                              onTap: () =>
                                  _controller.paymentMethod.value = method,
                              child: Container(
                                height: Responsive.h(40),
                                margin: EdgeInsets.symmetric(
                                  horizontal: Responsive.w(4),
                                ),
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: selected ? _navy : Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: selected
                                        ? _navy
                                        : const Color(0xFFD5DEE7),
                                  ),
                                ),
                                child: Text(
                                  method,
                                  style: TextStyle(
                                    fontSize: Responsive.sp(13),
                                    fontWeight: FontWeight.w700,
                                    color: selected ? Colors.white : _navy,
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),

                      SizedBox(height: Responsive.h(18)),

                      // 6. Bill Summary Card
                      Container(
                        padding: EdgeInsets.all(Responsive.w(16)),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(Responsive.r(18)),
                          boxShadow: [
                            BoxShadow(
                              color: _navy.withValues(alpha: 0.06),
                              blurRadius: 14,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            _summaryRow(
                              'Subtotal',
                              '₹${_formatMoney(subtotal)}',
                            ),
                            SizedBox(height: Responsive.h(8)),
                            _summaryRow(
                              'Discount',
                              '₹${_formatMoney(_controller.discountAmount.value)}',
                            ),
                            SizedBox(height: Responsive.h(8)),
                            _summaryRow('GST / Taxes', 'Included'),
                            const Divider(height: 22),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    'Total Amount',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: Responsive.sp(17),
                                      fontWeight: FontWeight.w800,
                                      color: _navy,
                                    ),
                                  ),
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      '₹${_formatMoney(total)}',
                                      style: TextStyle(
                                        fontSize: Responsive.sp(22),
                                        fontWeight: FontWeight.w900,
                                        color: _navy,
                                      ),
                                    ),
                                    SizedBox(height: Responsive.h(3)),
                                    Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: Responsive.w(8),
                                        vertical: Responsive.h(3),
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFE6F7EA),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        'Cashback Eligible',
                                        style: TextStyle(
                                          fontSize: Responsive.sp(11),
                                          fontWeight: FontWeight.w700,
                                          color: _green,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                }),
              ),
            ),
          ),

          // 7. Sticky Bottom Generate Bill CTA
          Container(
            padding: EdgeInsets.fromLTRB(
              horizontalPad,
              Responsive.h(10),
              horizontalPad,
              Responsive.h(16),
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: _navy.withValues(alpha: 0.08),
                  blurRadius: 14,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: Obx(() {
                final total = _controller.totalAmount;
                final submitting = _controller.isSubmitting.value;
                return SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    onPressed: total <= 0 || submitting
                        ? null
                        : _controller.createBill,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _primaryRed,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(Responsive.r(14)),
                      ),
                    ),
                    child: submitting
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.white,
                            ),
                          )
                        : Column(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.receipt_long_rounded,
                                    size: Responsive.sp(18),
                                  ),
                                  SizedBox(width: Responsive.w(8)),
                                  Flexible(
                                    child: Text(
                                      'Generate Bill',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: Responsive.sp(16),
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              Text(
                                'Total ₹${_formatMoney(total)}',
                                style: TextStyle(
                                  fontSize: Responsive.sp(11.5),
                                  color: const Color(0xFFFFE5E7),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: Responsive.sp(14.5),
            color: const Color(0xFF5A6B7C),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: Responsive.sp(14.5),
            fontWeight: FontWeight.w700,
            color: _navy,
          ),
        ),
      ],
    );
  }
}
