import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../constants/storage_keys.dart';

/// Global GPS & manual delivery location service powered by Geolocator + Geocoding.
class LocationService extends GetxService {
  final latitude = 12.9716.obs;
  final longitude = 77.5946.obs;
  final city = 'Bengaluru'.obs;
  final areaOrAddress = 'Select location'.obs;
  final pincode = ''.obs;
  final isDetecting = false.obs;
  final locationError = ''.obs;

  static const List<Map<String, dynamic>> popularCities = [
    {'city': 'Bengaluru', 'pincode': '560001', 'lat': 12.9716, 'lng': 77.5946},
    {'city': 'Mumbai', 'pincode': '400001', 'lat': 19.0760, 'lng': 72.8777},
    {'city': 'Delhi', 'pincode': '110001', 'lat': 28.6139, 'lng': 77.2090},
    {'city': 'Hyderabad', 'pincode': '500001', 'lat': 17.3850, 'lng': 78.4867},
    {'city': 'Pune', 'pincode': '411001', 'lat': 18.5204, 'lng': 73.8567},
    {'city': 'Jaipur', 'pincode': '302001', 'lat': 26.9124, 'lng': 75.7873},
  ];

  bool get hasSavedLocation {
    if (!Get.isRegistered<GetStorage>()) return false;
    return Get.find<GetStorage>().read<dynamic>(StorageKeys.selectedLocation) !=
        null;
  }

  String get headerTitle => city.value;

  @override
  void onInit() {
    super.onInit();
    _restoreSavedLocation();
  }

  void _restoreSavedLocation() {
    if (!Get.isRegistered<GetStorage>()) return;
    final raw = Get.find<GetStorage>().read<dynamic>(
      StorageKeys.selectedLocation,
    );
    if (raw is Map) {
      final savedCity = raw['city']?.toString().trim() ?? '';
      if (savedCity.isNotEmpty) city.value = savedCity;
      pincode.value = raw['pincode']?.toString().trim() ?? '';
      areaOrAddress.value =
          raw['areaOrAddress']?.toString().trim() ?? 'Selected area';
      final lat = raw['latitude'];
      final lng = raw['longitude'];
      if (lat is num) latitude.value = lat.toDouble();
      if (lng is num) longitude.value = lng.toDouble();
    }
  }

  /// Detects current GPS coordinates via Geolocator and reverse-geocodes city & pincode.
  Future<bool> detectCurrentLocation({bool requestPermissionIfDenied = true}) async {
    if (kIsWeb) return false;
    isDetecting.value = true;
    locationError.value = '';
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        locationError.value = 'Location services (GPS) are turned off.';
        return false;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied && requestPermissionIfDenied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        locationError.value = permission == LocationPermission.deniedForever
            ? 'Location permission permanently denied. Enable it in Settings.'
            : 'Location permission denied.';
        return false;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 10),
        ),
      );

      latitude.value = position.latitude;
      longitude.value = position.longitude;

      await _reverseGeocode(position.latitude, position.longitude);
      await _persistLocation();
      return true;
    } on MissingPluginException {
      return false;
    } on PlatformException catch (e) {
      locationError.value = e.message ?? 'Unable to detect GPS location.';
      return false;
    } on TimeoutException {
      locationError.value = 'GPS request timed out. Try again or enter pincode.';
      return false;
    } on UnimplementedError {
      return false;
    } catch (e) {
      locationError.value = 'Could not fetch current location.';
      return false;
    } finally {
      isDetecting.value = false;
    }
  }

  Future<void> _reverseGeocode(double lat, double lng) async {
    try {
      final placemarks = await Geocoding().placemarkFromCoordinates(lat, lng);
      if (placemarks.isNotEmpty) {
        final place = placemarks.first;
        final resolvedCity = (place.locality?.trim().isNotEmpty == true)
            ? place.locality!.trim()
            : (place.subAdministrativeArea?.trim().isNotEmpty == true
                ? place.subAdministrativeArea!.trim()
                : city.value);

        final parts = <String>[
          if (place.subLocality?.trim().isNotEmpty == true)
            place.subLocality!.trim(),
          if (place.thoroughfare?.trim().isNotEmpty == true &&
              place.thoroughfare!.trim() != place.subLocality?.trim())
            place.thoroughfare!.trim(),
          if (resolvedCity.isNotEmpty &&
              resolvedCity != place.subLocality?.trim())
            resolvedCity,
          if (place.administrativeArea?.trim().isNotEmpty == true)
            place.administrativeArea!.trim(),
        ];

        city.value = resolvedCity;
        pincode.value = '';
        areaOrAddress.value = parts.isNotEmpty
            ? parts.join(', ')
            : resolvedCity;
      }
    } catch (_) {
      areaOrAddress.value = city.value;
    }
  }

  /// Resolves an Indian 6-digit pincode via geocoding or updates manually.
  Future<bool> applyPincode(String inputPincode) async {
    final pin = inputPincode.trim();
    if (pin.length != 6) return false;

    isDetecting.value = true;
    locationError.value = '';
    try {
      pincode.value = pin;
      if (!kIsWeb) {
        try {
          final locations = await Geocoding().locationFromAddress('$pin, India');
          if (locations.isNotEmpty) {
            final loc = locations.first;
            latitude.value = loc.latitude;
            longitude.value = loc.longitude;
            await _reverseGeocode(loc.latitude, loc.longitude);
            pincode.value = pin;
            await _persistLocation();
            return true;
          }
        } catch (_) {
          // Fallback if geocoding fails offline
        }
      }
      areaOrAddress.value = 'Pincode $pin';
      await _persistLocation();
      return true;
    } finally {
      isDetecting.value = false;
    }
  }

  /// Applies a selected city preset and persists it.
  Future<void> setManualLocation({
    required String selectedCity,
    String? selectedPincode,
    String? area,
    double? lat,
    double? lng,
  }) async {
    city.value = selectedCity;
    pincode.value = selectedPincode ?? '';
    areaOrAddress.value = area ?? '$selectedCity City';
    if (lat != null) latitude.value = lat;
    if (lng != null) longitude.value = lng;
    await _persistLocation();
  }

  Future<void> _persistLocation() async {
    if (!Get.isRegistered<GetStorage>()) return;
    await Get.find<GetStorage>().write(StorageKeys.selectedLocation, {
      'city': city.value,
      'pincode': pincode.value,
      'areaOrAddress': areaOrAddress.value,
      'latitude': latitude.value,
      'longitude': longitude.value,
    });
  }
}
