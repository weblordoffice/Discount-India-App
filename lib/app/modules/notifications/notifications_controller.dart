// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/services/auth_api_service.dart';
import '../../data/services/notification_api_service.dart';

class NotificationsController extends GetxController {
  final isLoading = false.obs;
  final selectedTab = 'All'.obs;
  final notifications = <Map<String, dynamic>>[].obs;
  final unreadCount = 0.obs;

  @override
  void onInit() {
    super.onInit();
    refreshNotifications();
  }

  int get offersCount =>
      notifications.where((n) => n['type'] == 'Offers').length;

  int get updatesCount =>
      notifications.where((n) => n['type'] == 'Updates').length;

  List<Map<String, dynamic>> get filteredNotifications {
    final tab = selectedTab.value;
    if (tab == 'All') return notifications.toList();
    return notifications.where((n) => n['type'] == tab).toList();
  }

  void setTab(String tab) {
    selectedTab.value = tab;
  }

  /// Adds a live notification (e.g. from a foreground push message).
  void addNotification({
    required String title,
    required String sub,
    String type = 'Updates',
  }) {
    final isOffer = type == 'Offers';
    notifications.insert(0, {
      'id': '',
      'title': title,
      'sub': sub.isEmpty ? 'You have a new update.' : sub,
      'time': _formatTime(DateTime.now()),
      'type': type,
      'color': isOffer ? const Color(0xFFE30613) : const Color(0xFF1976D2),
      'icon':
          isOffer ? Icons.local_offer_rounded : Icons.campaign_rounded,
      'read': false,
    });
    _recomputeUnread();
  }

  String _formatTime(DateTime dt) {
    final hour = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final minute = dt.minute.toString().padLeft(2, '0');
    final period = dt.hour >= 12 ? 'PM' : 'AM';
    return '${dt.day}/${dt.month} $hour:$minute $period';
  }

  void _recomputeUnread() {
    unreadCount.value =
        notifications.where((n) => n['read'] != true).length;
  }

  Future<void> markAsRead(Map<String, dynamic> notification) async {
    final id = (notification['id'] ?? '').toString();
    final idx = notifications.indexOf(notification);
    if (idx != -1 && notifications[idx]['read'] != true) {
      final copy = Map<String, dynamic>.from(notifications[idx]);
      copy['read'] = true;
      notifications[idx] = copy;
      _recomputeUnread();
    }
    if (id.isNotEmpty && Get.isRegistered<NotificationApiService>()) {
      try {
        await Get.find<NotificationApiService>().markAsRead(id: id);
      } catch (_) {}
    }
  }

  Future<void> markAllRead() async {
    notifications.assignAll(
      notifications.map((n) {
        final copy = Map<String, dynamic>.from(n);
        copy['read'] = true;
        return copy;
      }).toList(),
    );
    unreadCount.value = 0;
    if (Get.isRegistered<NotificationApiService>() &&
        Get.isRegistered<AuthApiService>() &&
        Get.find<AuthApiService>().isLoggedIn) {
      try {
        await Get.find<NotificationApiService>().markAllAsRead();
      } catch (_) {}
    }
  }

  Future<void> deleteNotification(Map<String, dynamic> notification) async {
    final id = (notification['id'] ?? '').toString();
    notifications.remove(notification);
    _recomputeUnread();
    if (id.isNotEmpty &&
        Get.isRegistered<NotificationApiService>() &&
        Get.isRegistered<AuthApiService>() &&
        Get.find<AuthApiService>().isLoggedIn) {
      try {
        await Get.find<NotificationApiService>().deleteNotification(id: id);
      } catch (_) {}
    }
  }

  Future<void> clearAll() async {
    notifications.clear();
    unreadCount.value = 0;
    if (Get.isRegistered<NotificationApiService>() &&
        Get.isRegistered<AuthApiService>() &&
        Get.find<AuthApiService>().isLoggedIn) {
      try {
        await Get.find<NotificationApiService>().clearAllNotifications();
      } catch (_) {}
    }
  }

  Future<void> refreshNotifications() async {
    if (!Get.isRegistered<NotificationApiService>()) return;
    if (Get.isRegistered<AuthApiService>() &&
        !Get.find<AuthApiService>().isLoggedIn) {
      return;
    }
    isLoading.value = true;
    try {
      final res = await Get.find<NotificationApiService>().getNotifications();
      final data = res.data;
      List<dynamic> rawList = const [];
      int? serverUnread;
      if (data is List) {
        rawList = data;
      } else if (data is Map<String, dynamic>) {
        final payload = data['data'] is Map<String, dynamic>
            ? data['data'] as Map<String, dynamic>
            : data;
        if (payload['unreadCount'] is num) {
          serverUnread = (payload['unreadCount'] as num).toInt();
        }
        final candidate = payload['notifications'] ??
            payload['items'] ??
            (data['data'] is List ? data['data'] : null);
        if (candidate is List) {
          rawList = candidate;
        }
      }

      notifications.assignAll(
        rawList.whereType<Map<String, dynamic>>().map((n) {
          final rawType = (n['type'] ?? '').toString().toLowerCase();
          final type =
              (rawType.contains('offer') || rawType.contains('promo'))
                  ? 'Offers'
                  : 'Updates';
          final isOffer = type == 'Offers';
          final created = DateTime.tryParse(
            (n['createdAt'] ?? n['time'] ?? '').toString(),
          );
          return {
            'id': (n['_id'] ?? n['id'] ?? '').toString(),
            'title': (n['title'] ?? 'Discount India').toString(),
            'sub': (n['message'] ?? n['body'] ?? n['sub'] ?? '').toString(),
            'time': created != null
                ? _formatTime(created.toLocal())
                : (n['time'] ?? '').toString(),
            'type': type,
            'color':
                isOffer ? const Color(0xFFE30613) : const Color(0xFF1976D2),
            'icon':
                isOffer ? Icons.local_offer_rounded : Icons.campaign_rounded,
            'read': n['isRead'] == true || n['read'] == true,
          };
        }).toList(),
      );

      if (serverUnread != null) {
        unreadCount.value = serverUnread;
      } else {
        _recomputeUnread();
      }
    } catch (_) {
      // Keep existing notifications on transient network error
    } finally {
      isLoading.value = false;
    }
  }
}
