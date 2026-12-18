// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/utils/app_background_scafold.dart';
import '../../core/utils/responsive.dart';
import 'wallet_controller.dart';

class AddFamilyMemberScreen extends StatefulWidget {
  const AddFamilyMemberScreen({super.key});

  @override
  State<AddFamilyMemberScreen> createState() =>
      _AddFamilyMemberScreenState();
}

class _AddFamilyMemberScreenState extends State<AddFamilyMemberScreen> {
  static const Color _navy = Color(0xFF0A2240);
  static const Color _primaryRed = Color(0xFFE30613);

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  static const List<String> _relationships = [
    'Spouse',
    'Child',
    'Parent',
    'Sibling',
    'Other',
  ];
  String _selectedRelationship = 'Spouse';

  WalletController get _controller => Get.isRegistered<WalletController>()
      ? Get.find<WalletController>()
      : Get.put(WalletController());

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _sendInvitation() async {
    if (!_formKey.currentState!.validate()) return;
    final name = _nameController.text.trim();
    final phone = _phoneController.text.trim();
    final ok = await _controller.addMember(
      name: name,
      phone: phone,
      relationship: _selectedRelationship,
    );
    if (ok) {
      Get.back<Map<String, String>>(
        result: {'name': name, 'phone': phone, 'status': 'Invited'},
      );
    } else {
      Get.snackbar(
        'Failed',
        'Could not add family member. Please check details and try again.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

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
              8,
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
                    'Add Family Member',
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
                Responsive.w(22),
                Responsive.h(16),
                Responsive.w(22),
                Responsive.h(28),
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 640),
                  child: Column(
                    children: [
                      // 2. Blue User+ Avatar Circle
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          const CircleAvatar(
                            radius: 54,
                            backgroundColor: Color(0xFFDCEAFB),
                            child: Icon(
                              Icons.person_rounded,
                              size: 62,
                              color: Color(0xFF205493),
                            ),
                          ),
                          Positioned(
                            right: 0,
                            bottom: 0,
                            child: Container(
                              width: 34,
                              height: 34,
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black12,
                                    blurRadius: 8,
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.add_rounded,
                                color: Color(0xFF205493),
                                size: 22,
                              ),
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: Responsive.h(18)),

                      Text(
                        'Enter Member Details',
                        style: TextStyle(
                          fontSize: Responsive.sp(19),
                          fontWeight: FontWeight.w800,
                          color: _navy,
                        ),
                      ),

                      SizedBox(height: Responsive.h(18)),

                      // 3. White Form Card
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
                        child: Form(
                          key: _formKey,
                          child: Column(
                            children: [
                              _boxedField(
                                controller: _nameController,
                                label: 'Full Name',
                                icon: Icons.person_outline_rounded,
                                validator: (v) =>
                                    (v == null || v.trim().isEmpty)
                                        ? 'Enter member name'
                                        : null,
                              ),
                              SizedBox(height: Responsive.h(14)),
                              _boxedField(
                                controller: _phoneController,
                                label: 'Mobile Number',
                                icon: Icons.phone_outlined,
                                keyboardType: TextInputType.phone,
                                validator: (v) =>
                                    (v == null || v.trim().length < 10)
                                        ? 'Enter valid mobile number'
                                        : null,
                              ),
                              SizedBox(height: Responsive.h(14)),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  borderRadius:
                                      BorderRadius.circular(Responsive.r(14)),
                                  border: Border.all(
                                    color: const Color(0xFFD0D7DE),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 44,
                                      height: 44,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFF3F6F9),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: const Icon(
                                        Icons.family_restroom_rounded,
                                        color: _navy,
                                        size: 22,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: DropdownButtonFormField<String>(
                                        initialValue: _selectedRelationship,
                                        decoration: InputDecoration(
                                          labelText: 'Relationship',
                                          labelStyle: TextStyle(
                                            fontSize: Responsive.sp(13),
                                            color: const Color(0xFF6B7B8C),
                                          ),
                                          border: InputBorder.none,
                                          enabledBorder: InputBorder.none,
                                          focusedBorder: InputBorder.none,
                                          isDense: true,
                                        ),
                                        items: _relationships
                                            .map(
                                              (r) => DropdownMenuItem(
                                                value: r,
                                                child: Text(
                                                  r,
                                                  style: TextStyle(
                                                    fontSize: Responsive.sp(15.5),
                                                    fontWeight: FontWeight.w700,
                                                    color: _navy,
                                                  ),
                                                ),
                                              ),
                                            )
                                            .toList(),
                                        onChanged: (val) {
                                          if (val != null) {
                                            setState(
                                              () => _selectedRelationship = val,
                                            );
                                          }
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      SizedBox(height: Responsive.h(22)),

                      // 4. Send Invitation Button
                      SizedBox(
                        width: double.infinity,
                        height: Responsive.h(54),
                        child: ElevatedButton(
                          onPressed: _sendInvitation,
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
                            'Send Invitation',
                            style: TextStyle(
                              fontSize: Responsive.sp(16.5),
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),

                      SizedBox(height: Responsive.h(18)),

                      // 5. Blue Info Banner
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(Responsive.w(16)),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEAF3FD),
                          borderRadius: BorderRadius.circular(Responsive.r(16)),
                        ),
                        child: Row(
                          children: [
                            const CircleAvatar(
                              radius: 14,
                              backgroundColor: Color(0xFF1E88E5),
                              child: Icon(
                                Icons.info_outline_rounded,
                                color: Colors.white,
                                size: 18,
                              ),
                            ),
                            SizedBox(width: Responsive.w(14)),
                            Expanded(
                              child: Text(
                                "Invitation will be sent to family member's mobile number",
                                style: TextStyle(
                                  fontSize: Responsive.sp(13.8),
                                  fontWeight: FontWeight.w600,
                                  color: _navy,
                                  height: 1.35,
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

  Widget _boxedField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Responsive.r(14)),
        border: Border.all(color: const Color(0xFFD0D7DE)),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFFF3F6F9),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: _navy, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: TextFormField(
              controller: controller,
              keyboardType: keyboardType,
              validator: validator,
              style: TextStyle(
                fontSize: Responsive.sp(16),
                fontWeight: FontWeight.w800,
                color: _navy,
              ),
              decoration: InputDecoration(
                labelText: label,
                labelStyle: TextStyle(
                  fontSize: Responsive.sp(13),
                  color: const Color(0xFF6B7B8C),
                ),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                isDense: true,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
