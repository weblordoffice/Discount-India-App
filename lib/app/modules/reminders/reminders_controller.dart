// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/services/auth_api_service.dart';
import '../../data/services/reminder_api_service.dart';

class RemindersController extends GetxController {
  final isLoading = false.obs;
  final isSaving = false.obs;
  final errorMessage = ''.obs;
  final selectedFilter = 'All'.obs;
  final reminders = <Map<String, dynamic>>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadReminders();
  }

  int get activeCount => reminders.where((r) => r['active'] == true).length;
  int get pausedCount => reminders.where((r) => r['active'] == false).length;

  List<Map<String, dynamic>> get filteredReminders {
    final filter = selectedFilter.value;
    if (filter == 'Active') {
      return reminders.where((r) => r['active'] == true).toList();
    }
    if (filter == 'Paused') {
      return reminders.where((r) => r['active'] == false).toList();
    }
    return reminders.toList();
  }

  Future<void> loadReminders() async {
    if (!Get.isRegistered<ReminderApiService>()) return;
    isLoading.value = true;
    errorMessage.value = '';
    try {
      final res = await Get.find<ReminderApiService>().getReminders();
      final list = _extractList(res.data);
      reminders.assignAll(list.map(_normalizeReminder));
    } catch (_) {
      errorMessage.value = 'Unable to load reminders';
      reminders.clear();
    } finally {
      isLoading.value = false;
    }
  }

  void setFilter(String filter) {
    selectedFilter.value = filter;
  }

  Future<void> toggleReminder(int index, bool value) async {
    if (index < 0 || index >= reminders.length) return;
    final item = Map<String, dynamic>.from(reminders[index]);
    item['active'] = value;
    reminders[index] = item;

    final id = (item['id'] ?? '').toString();
    final loggedIn = Get.isRegistered<AuthApiService>() &&
        Get.find<AuthApiService>().isLoggedIn;
    if (value &&
        loggedIn &&
        id.isNotEmpty &&
        Get.isRegistered<ReminderApiService>()) {
      try {
        await Get.find<ReminderApiService>().markRestocked(reminderId: id);
      } catch (_) {}
    }
  }

  Future<Map<String, dynamic>> createReminder({
    required String itemName,
    required int threshold,
    required int intervalDays,
  }) async {
    isSaving.value = true;
    final newItem = <String, dynamic>{
      'id': 'r_${DateTime.now().millisecondsSinceEpoch}',
      'title': itemName,
      'subtitle': 'Restock when quantity falls below $threshold',
      'date': 'Every $intervalDays Days',
      'active': true,
      'icon': Icons.local_drink_rounded,
      'color': const Color(0xFF1976D2),
    };

    final loggedIn = Get.isRegistered<AuthApiService>() &&
        Get.find<AuthApiService>().isLoggedIn;
    if (loggedIn && Get.isRegistered<ReminderApiService>()) {
      try {
        await Get.find<ReminderApiService>().createReminder(
          itemName: itemName,
          intervalDays: intervalDays,
        );
      } catch (_) {
        // Offline / guest mode: still save the reminder locally.
      }
    }
    reminders.add(newItem);
    isSaving.value = false;
    return newItem;
  }

  List<dynamic> _extractList(dynamic raw) {
    if (raw is List) return raw;
    if (raw is Map<String, dynamic>) {
      final data = raw['data'];
      if (data is List) return data;
      if (data is Map<String, dynamic>) {
        final inner = data['reminders'] ?? data['items'];
        if (inner is List) return inner;
      }
      final direct = raw['reminders'] ?? raw['items'];
      if (direct is List) return direct;
    }
    return const [];
  }

  Map<String, dynamic> _normalizeReminder(dynamic raw) {
    final map = raw is Map<String, dynamic> ? raw : <String, dynamic>{};
    final title = (map['itemName'] ?? map['title'] ?? 'Reminder').toString();
    final interval = map['intervalDays'] ?? 7;
    final status = (map['status'] ?? '').toString().toLowerCase();
    final isActive = map['active'] is bool
        ? map['active'] as bool
        : status != 'paused';

    return {
      'id': (map['_id'] ?? map['id'] ?? '').toString(),
      'title': title,
      'subtitle': (map['subtitle'] ?? 'Restock every $interval days').toString(),
      'date': (map['nextReminderDate'] ?? map['date'] ?? 'Every $interval Days')
          .toString(),
      'active': isActive,
      'icon': Icons.notifications_active_rounded,
      'color': const Color(0xFF1976D2),
    };
  }
}
