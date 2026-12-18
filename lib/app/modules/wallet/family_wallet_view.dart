// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/utils/app_background_scafold.dart';
import '../../core/utils/responsive.dart';
import '../../routes/app_routes.dart';
import 'wallet_controller.dart';

class FamilyWalletScreen extends StatefulWidget {
  const FamilyWalletScreen({super.key});

  @override
  State<FamilyWalletScreen> createState() => _FamilyWalletScreenState();
}

class _FamilyWalletScreenState extends State<FamilyWalletScreen> {
  static const Color _navy = Color(0xFF0A2240);
  static const Color _primaryRed = Color(0xFFE30613);
  static const Color _green = Color(0xFF1E8E3E);

  WalletController get _controller => Get.isRegistered<WalletController>()
      ? Get.find<WalletController>()
      : Get.put(WalletController());

  @override
  void initState() {
    super.initState();
    _controller.loadWallet();
    _controller.loadFamilyWallet();
  }

  Future<void> _openAddMember() async {
    await Get.toNamed<dynamic>(AppRoutes.addFamilyMember);
    _controller.loadFamilyWallet();
  }

  Future<void> _confirmRemoveMember(Map<String, dynamic> member) async {
    final name = (member['name'] ?? 'Member').toString();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Remove Family Member'),
        content: Text('Remove $name from your family wallet?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              'Remove',
              style: TextStyle(color: _primaryRed),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    final ok = await _controller.removeMember(
      (member['id'] ?? '').toString(),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok ? '$name removed from family wallet.' : 'Could not remove $name.',
        ),
        backgroundColor: ok ? _green : _primaryRed,
      ),
    );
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
              6,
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
                    'Family Wallet',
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
                Responsive.w(20),
                8,
                Responsive.w(20),
                Responsive.h(28),
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 640),
                  child: Column(
                    children: [
                      // 2. Family Wallet Available Balance Card
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(Responsive.w(18)),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFFE30613), Color(0xFFC4000C)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(Responsive.r(20)),
                          boxShadow: [
                            BoxShadow(
                              color: _primaryRed.withValues(alpha: 0.28),
                              blurRadius: 16,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            const CircleAvatar(
                              radius: 26,
                              backgroundColor: Colors.white24,
                              child: Icon(
                                Icons.family_restroom_rounded,
                                color: Colors.white,
                                size: 28,
                              ),
                            ),
                            SizedBox(width: Responsive.w(14)),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Family Available Balance',
                                    style: TextStyle(
                                      fontSize: Responsive.sp(13.5),
                                      color: const Color(0xFFFFE5E7),
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Obx(
                                    () => Text(
                                      _controller.formattedFamilyBalance,
                                      style: TextStyle(
                                        fontSize: Responsive.sp(28),
                                        fontWeight: FontWeight.w900,
                                        color: Colors.white,
                                        height: 1.1,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            ElevatedButton(
                              onPressed: () async {
                                await Get.toNamed(
                                  AppRoutes.transferFamilyWallet,
                                );
                                _controller.loadFamilyWallet();
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: _primaryRed,
                                elevation: 0,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 8,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(18),
                                ),
                              ),
                              child: Text(
                                '+ Add',
                                style: TextStyle(
                                  fontSize: Responsive.sp(13),
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: Responsive.h(18)),

                      Text(
                        'Share Savings with Family',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: Responsive.sp(20),
                          fontWeight: FontWeight.w800,
                          color: _navy,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Add family members and manage shared wallet',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: Responsive.sp(13.5),
                          color: const Color(0xFF5A6B7C),
                        ),
                      ),

                      SizedBox(height: Responsive.h(16)),

                      // 3. Add Family Member CTA Button
                      SizedBox(
                        width: double.infinity,
                        height: Responsive.h(52),
                        child: ElevatedButton(
                          onPressed: _openAddMember,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _primaryRed,
                            foregroundColor: Colors.white,
                            elevation: 5,
                            shadowColor: _primaryRed.withValues(alpha: 0.35),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(26),
                            ),
                          ),
                          child: Text(
                            'Add Family Member',
                            style: TextStyle(
                              fontSize: Responsive.sp(16.5),
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),

                      SizedBox(height: Responsive.h(24)),

                      // 4. Family Members Header
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Obx(
                              () => Text(
                                'Family Members (${_controller.familyMembers.length})',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: Responsive.sp(18),
                                  fontWeight: FontWeight.w800,
                                  color: _navy,
                                ),
                              ),
                            ),
                          ),
                          GestureDetector(
                            onTap: () =>
                                Get.toNamed(AppRoutes.transferFamilyWallet),
                            child: Row(
                              children: [
                                Text(
                                  'Transfer',
                                  style: TextStyle(
                                    fontSize: Responsive.sp(14),
                                    fontWeight: FontWeight.w700,
                                    color: _primaryRed,
                                  ),
                                ),
                                Icon(
                                  Icons.chevron_right_rounded,
                                  color: _primaryRed,
                                  size: Responsive.w(20),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: Responsive.h(12)),

                      // 5. Members White Card
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(Responsive.r(20)),
                          boxShadow: [
                            BoxShadow(
                              color: _navy.withValues(alpha: 0.07),
                              blurRadius: 16,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Obx(
                          () => ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: _controller.familyMembers.length,
                            separatorBuilder: (_, _) =>
                                const Divider(height: 1),
                            itemBuilder: (context, index) {
                              final m = _controller.familyMembers[index];
                            return Material(
                              color: Colors.transparent,
                              child: ListTile(
                                onTap: () =>
                                    Get.toNamed(AppRoutes.transferFamilyWallet),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 8,
                                ),
                                leading: CircleAvatar(
                                  radius: 23,
                                  backgroundColor: index.isEven
                                      ? const Color(0xFFFFE0E2)
                                      : const Color(0xFFE3ECF5),
                                  child: Text(
                                    m['name']![0],
                                    style: TextStyle(
                                      fontSize: Responsive.sp(18),
                                      fontWeight: FontWeight.w900,
                                      color: _navy,
                                    ),
                                  ),
                                ),
                                title: Text(
                                  m['name']!,
                                  style: TextStyle(
                                    fontSize: Responsive.sp(16),
                                    fontWeight: FontWeight.w800,
                                    color: _navy,
                                  ),
                                ),
                                subtitle: Text(
                                  m['phone']!,
                                  style: TextStyle(
                                    fontSize: Responsive.sp(13.5),
                                    color: const Color(0xFF5A6B7C),
                                  ),
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFE6F7EA),
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      child: Text(
                                        m['status']!,
                                        style: TextStyle(
                                          fontSize: Responsive.sp(12.5),
                                          fontWeight: FontWeight.w800,
                                          color: _green,
                                        ),
                                      ),
                                    ),
                                    IconButton(
                                      tooltip: 'Remove member',
                                      onPressed: () => _confirmRemoveMember(m),
                                      icon: const Icon(
                                        Icons.delete_outline_rounded,
                                        color: _primaryRed,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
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
