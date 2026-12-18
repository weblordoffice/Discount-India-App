// ignore: deprecated_member_use
import 'package:flutter/foundation.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

/// Renders live GoogleMap on Android/iOS and a clean stylized fallback on desktop/tests.
class AppStoreMap extends StatelessWidget {
  final double latitude;
  final double longitude;
  final Set<Marker> markers;
  final Widget fallbackBuilder;

  const AppStoreMap({
    super.key,
    required this.latitude,
    required this.longitude,
    this.markers = const {},
    required this.fallbackBuilder,
  });

  bool get _supportsLiveGoogleMap {
    if (kIsWeb) return false;
    final bindingName = WidgetsBinding.instance.runtimeType.toString();
    if (bindingName.contains('Test')) return false;
    return defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS;
  }

  @override
  Widget build(BuildContext context) {
    if (!_supportsLiveGoogleMap) {
      return fallbackBuilder;
    }

    return GoogleMap(
      initialCameraPosition: CameraPosition(
        target: LatLng(latitude, longitude),
        zoom: 13.8,
      ),
      myLocationEnabled: true,
      myLocationButtonEnabled: false,
      zoomControlsEnabled: false,
      mapToolbarEnabled: false,
      markers: markers,
    );
  }
}
