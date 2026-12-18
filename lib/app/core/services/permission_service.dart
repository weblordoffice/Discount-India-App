import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';

/// Centralized runtime permission manager for Android and iOS features.
class PermissionService extends GetxService {
  Future<bool> _request(Permission permission) async {
    if (kIsWeb) return true;
    try {
      final status = await permission.status;
      if (status.isGranted || status.isLimited) return true;
      final result = await permission.request();
      return result.isGranted || result.isLimited;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    } on UnimplementedError {
      return false;
    }
  }

  /// Camera permission for Barcode Scanner, Store QR, and Customer QR screens.
  Future<bool> requestCameraPermission() => _request(Permission.camera);

  /// Location permission for Nearby Stores and Delivery Tracking.
  Future<bool> requestLocationPermission() =>
      _request(Permission.locationWhenInUse);

  /// Gallery / Photos permission for saving Store QR codes and receipts.
  Future<bool> requestPhotosPermission() async {
    final photosGranted = await _request(Permission.photos);
    if (photosGranted) return true;
    return _request(Permission.storage);
  }

  /// Notification permission for Android 13+ / iOS alerts and restock reminders.
  Future<bool> requestNotificationPermission() =>
      _request(Permission.notification);

  /// Requests all core permissions needed across Customer & Merchant flows.
  Future<Map<String, bool>> requestEssentialPermissions() async {
    final location = await requestLocationPermission();
    final camera = await requestCameraPermission();
    final photos = await requestPhotosPermission();
    final notifications = await requestNotificationPermission();
    return {
      'location': location,
      'camera': camera,
      'photos': photos,
      'notifications': notifications,
    };
  }

  /// Opens OS app settings when a user permanently denies a permission.
  Future<bool> openDeviceAppSettings() async {
    if (kIsWeb) return false;
    try {
      return await openAppSettings();
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    } on UnimplementedError {
      return false;
    }
  }
}
