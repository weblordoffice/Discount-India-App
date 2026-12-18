// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/utils/app_background_scafold.dart';
import '../../core/utils/responsive.dart';
import 'reminders_controller.dart';

class AddReminderScreen extends StatefulWidget {
  const AddReminderScreen({super.key});

  @override
  State<AddReminderScreen> createState() => _AddReminderScreenState();
}

class _AddReminderScreenState extends State<AddReminderScreen> {
  static const Color _navy = Color(0xFF0A2240);
  static const Color _primaryRed = Color(0xFFE30613);

  String _productName = 'Milk (500ml)';
  int _threshold = 2;
  String _frequency = 'Every 7 Days';

  final List<String> _frequencies = const [
    'Every 3 Days',
    'Every 7 Days',
    'Every 15 Days',
    'Every 30 Days',
  ];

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
              Responsive.h(10),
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
                    'Add Reminder',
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
                6,
                Responsive.w(20),
                Responsive.h(28),
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 640),
                  child: Column(
                    children: [
                      // 2. Selected Product Card
                      Container(
                        padding: EdgeInsets.all(Responsive.w(14)),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(Responsive.r(18)),
                          boxShadow: [
                            BoxShadow(
                              color: _navy.withValues(alpha: 0.07),
                              blurRadius: 14,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: Responsive.w(66),
                              height: Responsive.h(74),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE3F2FD),
                                borderRadius:
                                    BorderRadius.circular(Responsive.r(14)),
                              ),
                              child: Icon(
                                Icons.local_drink_rounded,
                                color: const Color(0xFF1976D2),
                                size: Responsive.w(38),
                              ),
                            ),
                            SizedBox(width: Responsive.w(14)),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _productName,
                                    style: TextStyle(
                                      fontSize: Responsive.sp(17),
                                      fontWeight: FontWeight.w800,
                                      color: _navy,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Fresh & Healthy',
                                    style: TextStyle(
                                      fontSize: Responsive.sp(13.5),
                                      color: const Color(0xFF6B7B8C),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  SizedBox(
                                    height: 32,
                                    child: ElevatedButton(
                                      onPressed: () {
                                        setState(() {
                                          _productName =
                                              _productName == 'Milk (500ml)'
                                                  ? 'Curd (400g)'
                                                  : 'Milk (500ml)';
                                        });
                                      },
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor:
                                            const Color(0xFF2166C9),
                                        foregroundColor: Colors.white,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 18,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(16),
                                        ),
                                      ),
                                      child: Text(
                                        'Change',
                                        style: TextStyle(
                                          fontSize: Responsive.sp(12.5),
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: Responsive.h(16)),

                      // 3. Threshold & Frequency Form Card
                      Container(
                        padding: EdgeInsets.all(Responsive.w(18)),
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
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Quantity Threshold',
                              style: TextStyle(
                                fontSize: Responsive.sp(15),
                                fontWeight: FontWeight.w800,
                                color: _navy,
                              ),
                            ),
                            SizedBox(height: Responsive.h(10)),

                            // - [2] + Stepper Box
                            Container(
                              height: Responsive.h(50),
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 12),
                              decoration: BoxDecoration(
                                borderRadius:
                                    BorderRadius.circular(Responsive.r(12)),
                                border:
                                    Border.all(color: const Color(0xFFD0D7DE)),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  IconButton(
                                    onPressed: () {
                                      if (_threshold > 1) {
                                        setState(() => _threshold--);
                                      }
                                    },
                                    icon: const Icon(
                                      Icons.remove_circle_outline_rounded,
                                      color: Color(0xFF7A8B9C),
                                    ),
                                  ),
                                  Text(
                                    '$_threshold',
                                    style: TextStyle(
                                      fontSize: Responsive.sp(18),
                                      fontWeight: FontWeight.w900,
                                      color: _navy,
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: () =>
                                        setState(() => _threshold++),
                                    icon: const Icon(
                                      Icons.add_circle_outline_rounded,
                                      color: Color(0xFF7A8B9C),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            SizedBox(height: Responsive.h(16)),

                            Text(
                              'Remind Me',
                              style: TextStyle(
                                fontSize: Responsive.sp(15),
                                fontWeight: FontWeight.w800,
                                color: _navy,
                              ),
                            ),
                            SizedBox(height: Responsive.h(10)),

                            // Frequency Dropdown
                            Container(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 12),
                              decoration: BoxDecoration(
                                borderRadius:
                                    BorderRadius.circular(Responsive.r(12)),
                                border:
                                    Border.all(color: const Color(0xFFD0D7DE)),
                              ),
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton<String>(
                                  value: _frequency,
                                  isExpanded: true,
                                  icon: const Icon(
                                    Icons.keyboard_arrow_down_rounded,
                                    color: _navy,
                                  ),
                                  items: _frequencies.map((f) {
                                    return DropdownMenuItem(
                                      value: f,
                                      child: Row(
                                        children: [
                                          const Icon(
                                            Icons.calendar_today_rounded,
                                            size: 18,
                                            color: Color(0xFF2166C9),
                                          ),
                                          const SizedBox(width: 10),
                                          Expanded(
                                            child: Text(
                                              f,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: Responsive.sp(15),
                                                fontWeight: FontWeight.w700,
                                                color: _navy,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  }).toList(),
                                  onChanged: (val) {
                                    if (val != null) {
                                      setState(() => _frequency = val);
                                    }
                                  },
                                ),
                              ),
                            ),

                            SizedBox(height: Responsive.h(16)),

                            // Blue Alert Info Box
                            Container(
                              width: double.infinity,
                              padding: EdgeInsets.all(Responsive.w(14)),
                              decoration: BoxDecoration(
                                color: const Color(0xFFEAF3FD),
                                borderRadius:
                                    BorderRadius.circular(Responsive.r(14)),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.notifications_active_rounded,
                                    color: Color(0xFF2166C9),
                                    size: 22,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      'You will get a reminder when quantity falls below $_threshold.',
                                      style: TextStyle(
                                        fontSize: Responsive.sp(13.5),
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

                      SizedBox(height: Responsive.h(20)),

                      // 4. Save Reminder Button
                      SizedBox(
                        width: double.infinity,
                        height: Responsive.h(52),
                        child: ElevatedButton.icon(
                          onPressed: () async {
                            final controller =
                                Get.isRegistered<RemindersController>()
                                    ? Get.find<RemindersController>()
                                    : Get.put(RemindersController());
                            final days = int.tryParse(
                                  _frequency.replaceAll(
                                    RegExp(r'[^0-9]'),
                                    '',
                                  ),
                                ) ??
                                7;
                            final created = await controller.createReminder(
                              itemName: _productName,
                              threshold: _threshold,
                              intervalDays: days,
                            );
                            Get.back<Map<String, dynamic>>(result: created);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _primaryRed,
                            foregroundColor: Colors.white,
                            elevation: 4,
                            shadowColor: _primaryRed.withValues(alpha: 0.35),
                            shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(Responsive.r(14)),
                            ),
                          ),
                          icon: const Icon(
                            Icons.notifications_rounded,
                            size: 20,
                          ),
                          label: Text(
                            'Save Reminder',
                            style: TextStyle(
                              fontSize: Responsive.sp(16.5),
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 10),

                      // 5. Cancel Button
                      SizedBox(
                        width: double.infinity,
                        height: Responsive.h(50),
                        child: OutlinedButton(
                          onPressed: () => Get.back<void>(),
                          style: OutlinedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: _primaryRed,
                            side:
                                const BorderSide(color: _primaryRed, width: 1.5),
                            shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(Responsive.r(14)),
                            ),
                          ),
                          child: Text(
                            'Cancel',
                            style: TextStyle(
                              fontSize: Responsive.sp(16),
                              fontWeight: FontWeight.w700,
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
