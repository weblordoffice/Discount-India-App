// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/utils/app_background_scafold.dart';
import '../../core/utils/responsive.dart';
import '../../routes/app_routes.dart';
import 'shopping_list_controller.dart';

class ShoppingListScreen extends StatefulWidget {
  const ShoppingListScreen({super.key});

  @override
  State<ShoppingListScreen> createState() => _ShoppingListScreenState();
}

class _ShoppingListScreenState extends State<ShoppingListScreen> {
  static const Color _navy = Color(0xFF0A2240);
  static const Color _primaryRed = Color(0xFFE30613);

  final TextEditingController _listNameController =
      TextEditingController(text: 'My Shopping List');

  ShoppingListController get _controller =>
      Get.isRegistered<ShoppingListController>()
          ? Get.find<ShoppingListController>()
          : Get.put(ShoppingListController());

  @override
  void dispose() {
    _listNameController.dispose();
    super.dispose();
  }

  void _showAddItemDialog() {
    final itemCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text(
          'Add Item',
          style: TextStyle(fontWeight: FontWeight.w800, color: _navy),
        ),
        content: TextField(
          controller: itemCtrl,
          autofocus: true,
          decoration: InputDecoration(
            hintText: 'e.g. Rice (5kg)',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (itemCtrl.text.trim().isNotEmpty) {
                _controller.addItem(itemCtrl.text.trim());
              }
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

  @override
  Widget build(BuildContext context) {
    return AppBackgroundScaffold(
      overlayOpacity: 0.2,
      body: Column(
        children: [
          // 1. Header Row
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
                    'Shopping List',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: Responsive.sp(21),
                      fontWeight: FontWeight.w800,
                      color: _navy,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: _showAddItemDialog,
                  icon: Icon(
                    Icons.add_rounded,
                    color: _navy,
                    size: Responsive.w(28),
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                Responsive.w(20),
                6,
                Responsive.w(20),
                Responsive.h(30),
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 640),
                  child: Column(
                    children: [
                      // 2. White Checklist Card
                      Container(
                        padding: EdgeInsets.all(Responsive.w(18)),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(Responsive.r(22)),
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
                            // Editable List Title Input
                            TextField(
                              controller: _listNameController,
                              style: TextStyle(
                                fontSize: Responsive.sp(17),
                                fontWeight: FontWeight.w800,
                                color: _navy,
                              ),
                              decoration: InputDecoration(
                                filled: true,
                                fillColor: const Color(0xFFF5F8FB),
                                suffixIcon: const Icon(
                                  Icons.edit_outlined,
                                  color: _navy,
                                  size: 20,
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 14,
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius:
                                      BorderRadius.circular(Responsive.r(14)),
                                  borderSide: const BorderSide(
                                    color: Color(0xFFD5DEE7),
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius:
                                      BorderRadius.circular(Responsive.r(14)),
                                  borderSide: const BorderSide(
                                    color: _primaryRed,
                                    width: 1.5,
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(height: 12),

                            // Checklist Rows
                            Obx(
                              () => ListView.separated(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: _controller.checklist.length,
                                separatorBuilder: (_, _) => const Divider(
                                  height: 1,
                                  color: Color(0xFFEDF1F5),
                                ),
                                itemBuilder: (context, index) {
                                  final item = _controller.checklist[index];
                                  final isChecked = item['checked'] as bool;
                                  return Material(
                                    color: Colors.transparent,
                                    child: CheckboxListTile(
                                      value: isChecked,
                                      activeColor: _primaryRed,
                                      controlAffinity:
                                          ListTileControlAffinity.leading,
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                            horizontal: 2,
                                            vertical: 2,
                                          ),
                                      checkboxShape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(5),
                                      ),
                                      side: const BorderSide(
                                        color: Color(0xFFBFC8D2),
                                        width: 1.6,
                                      ),
                                      title: Text(
                                        item['name'] as String,
                                        style: TextStyle(
                                          fontSize: Responsive.sp(16),
                                          fontWeight: FontWeight.w700,
                                          color: isChecked
                                              ? const Color(0xFF8C9AA8)
                                              : _navy,
                                          decoration: isChecked
                                              ? TextDecoration.lineThrough
                                              : TextDecoration.none,
                                        ),
                                      ),
                                      onChanged: (val) => _controller
                                          .toggleItem(index, val ?? false),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: Responsive.h(22)),

                      // 3. Save List Red Button
                      SizedBox(
                        width: double.infinity,
                        height: Responsive.h(54),
                        child: ElevatedButton(
                          onPressed: () async {
                            await _controller.saveShoppingList(
                              _listNameController.text,
                            );
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  '"${_listNameController.text.trim()}" saved!',
                                ),
                                backgroundColor: const Color(0xFF138808),
                              ),
                            );
                            Get.toNamed(AppRoutes.threeStoreComparison);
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
                            'Save List',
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
