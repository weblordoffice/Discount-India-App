// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../services/location_service.dart';
import '../utils/responsive.dart';

/// Flipkart-style delivery location bottom sheet with GPS auto-detect, pincode entry, and popular cities.
Future<void> showFlipkartLocationSheet({
  required BuildContext context,
  VoidCallback? onLocationUpdated,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _FlipkartLocationSheetBody(
      onLocationUpdated: onLocationUpdated,
    ),
  );
}

class _FlipkartLocationSheetBody extends StatefulWidget {
  final VoidCallback? onLocationUpdated;

  const _FlipkartLocationSheetBody({this.onLocationUpdated});

  @override
  State<_FlipkartLocationSheetBody> createState() =>
      _FlipkartLocationSheetBodyState();
}

class _FlipkartLocationSheetBodyState
    extends State<_FlipkartLocationSheetBody> {
  static const Color _navy = Color(0xFF0A2240);
  static const Color _primaryRed = Color(0xFFE30613);
  static const Color _green = Color(0xFF138808);

  final TextEditingController _pincodeController = TextEditingController();
  String? _pincodeError;

  LocationService get _locationService => Get.isRegistered<LocationService>()
      ? Get.find<LocationService>()
      : Get.put(LocationService(), permanent: true);

  @override
  void initState() {
    super.initState();
    if (_locationService.pincode.value.isNotEmpty) {
      _pincodeController.text = _locationService.pincode.value;
    }
  }

  @override
  void dispose() {
    _pincodeController.dispose();
    super.dispose();
  }

  Future<void> _onUseCurrentGps() async {
    final success = await _locationService.detectCurrentLocation(
      requestPermissionIfDenied: true,
    );
    if (!mounted) return;
    if (success) {
      widget.onLocationUpdated?.call();
      Get.back<void>();
      return;
    }
    final err = _locationService.locationError.value;
    if (err.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(err),
          backgroundColor: _primaryRed,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _onApplyPincode() async {
    final pin = _pincodeController.text.trim();
    if (pin.length != 6) {
      setState(() => _pincodeError = 'Enter a valid 6-digit pincode');
      return;
    }
    setState(() => _pincodeError = null);
    final ok = await _locationService.applyPincode(pin);
    if (!mounted) return;
    if (ok) {
      widget.onLocationUpdated?.call();
      Get.back<void>();
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          Responsive.w(18),
          Responsive.h(12),
          Responsive.w(18),
          Responsive.h(20) + bottomInset,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 4,
                  margin: EdgeInsets.only(bottom: Responsive.h(14)),
                  decoration: BoxDecoration(
                    color: const Color(0xFFD5DCE3),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Select Delivery Location',
                      style: TextStyle(
                        fontSize: Responsive.sp(18.5),
                        fontWeight: FontWeight.w800,
                        color: _navy,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Get.back<void>(),
                    icon: const Icon(Icons.close_rounded, color: _navy),
                  ),
                ],
              ),
              SizedBox(height: Responsive.h(6)),

              // 1. Pincode input + Apply CTA (Flipkart style)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextField(
                      controller: _pincodeController,
                      keyboardType: TextInputType.number,
                      maxLength: 6,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      style: TextStyle(
                        fontSize: Responsive.sp(15),
                        fontWeight: FontWeight.w700,
                        color: _navy,
                      ),
                      decoration: InputDecoration(
                        counterText: '',
                        hintText: 'Enter 6-digit Pincode',
                        errorText: _pincodeError,
                        filled: true,
                        fillColor: const Color(0xFFF3F6F9),
                        prefixIcon: const Icon(
                          Icons.pin_drop_outlined,
                          color: _navy,
                        ),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: Responsive.w(12),
                          vertical: Responsive.h(13),
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Color(0xFFD5DEE7),
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Color(0xFFD5DEE7),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: _primaryRed,
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: Responsive.w(10)),
                  SizedBox(
                    height: Responsive.h(48),
                    child: ElevatedButton(
                      onPressed: _onApplyPincode,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _primaryRed,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        'Apply',
                        style: TextStyle(
                          fontSize: Responsive.sp(14),
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              SizedBox(height: Responsive.h(14)),

              // 2. Use Current Location (GPS) Card
              Obx(
                () => InkWell(
                  onTap: _locationService.isDetecting.value
                      ? null
                      : _onUseCurrentGps,
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    padding: EdgeInsets.all(Responsive.w(14)),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEAF3FD),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFC5DCF8)),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: Responsive.r(18),
                          backgroundColor: const Color(0xFF1976D2),
                          child: _locationService.isDetecting.value
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(
                                  Icons.my_location_rounded,
                                  color: Colors.white,
                                  size: 20,
                                ),
                        ),
                        SizedBox(width: Responsive.w(12)),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Use Current Location',
                                style: TextStyle(
                                  fontSize: Responsive.sp(15),
                                  fontWeight: FontWeight.w800,
                                  color: const Color(0xFF1565C0),
                                ),
                              ),
                              Text(
                                _locationService.isDetecting.value
                                    ? 'Detecting GPS location...'
                                    : 'Detect automatically using GPS',
                                style: TextStyle(
                                  fontSize: Responsive.sp(12),
                                  color: const Color(0xFF4A5D73),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.chevron_right_rounded,
                          color: Color(0xFF1565C0),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              SizedBox(height: Responsive.h(16)),

              // 3. Popular Cities Grid
              Text(
                'Popular Cities',
                style: TextStyle(
                  fontSize: Responsive.sp(14.5),
                  fontWeight: FontWeight.w800,
                  color: _navy,
                ),
              ),
              SizedBox(height: Responsive.h(10)),
              Obx(() {
                final currentCity = _locationService.city.value;
                return Wrap(
                  spacing: Responsive.w(8),
                  runSpacing: Responsive.h(8),
                  children: LocationService.popularCities.map((entry) {
                    final cityName = entry['city'] as String;
                    final isSelected = currentCity == cityName;
                    return GestureDetector(
                      onTap: () async {
                        await _locationService.setManualLocation(
                          selectedCity: cityName,
                          selectedPincode: entry['pincode'] as String,
                          area: '$cityName Central',
                          lat: entry['lat'] as double,
                          lng: entry['lng'] as double,
                        );
                        widget.onLocationUpdated?.call();
                        Get.back<void>();
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 160),
                        padding: EdgeInsets.symmetric(
                          horizontal: Responsive.w(14),
                          vertical: Responsive.h(9),
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? const Color(0xFFFFEFF0)
                              : const Color(0xFFF3F6F9),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isSelected
                                ? _primaryRed
                                : const Color(0xFFD5DEE7),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              isSelected
                                  ? Icons.check_circle_rounded
                                  : Icons.location_city_rounded,
                              size: 16,
                              color: isSelected ? _green : _navy,
                            ),
                            SizedBox(width: Responsive.w(6)),
                            Text(
                              cityName,
                              style: TextStyle(
                                fontSize: Responsive.sp(13),
                                fontWeight: FontWeight.w700,
                                color: isSelected ? _primaryRed : _navy,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}
