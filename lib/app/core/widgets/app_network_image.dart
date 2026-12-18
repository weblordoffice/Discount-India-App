// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// Renders an API image URL with graceful loading and fallback icon support.
class AppNetworkImage extends StatelessWidget {
  final String? imageUrl;
  final IconData fallbackIcon;
  final Color fallbackColor;
  final double iconSize;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;

  const AppNetworkImage({
    super.key,
    required this.imageUrl,
    required this.fallbackIcon,
    required this.fallbackColor,
    this.iconSize = 32,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
  });

  /// Extracts all valid image URLs from a backend JSON map.
  static List<String> extractUrls(Map<String, dynamic>? map) {
    if (map == null || map.isEmpty) return const [];
    final urls = <String>[];
    void addUrl(dynamic candidate) {
      if (candidate is String) {
        final s = candidate.trim();
        if (s.startsWith('http') && !urls.contains(s)) {
          urls.add(s);
        }
      } else if (candidate is Map<String, dynamic>) {
        final nested = candidate['url'] ?? candidate['secure_url'] ?? candidate['src'];
        if (nested is String) {
          final s = nested.trim();
          if (s.startsWith('http') && !urls.contains(s)) {
            urls.add(s);
          }
        }
      }
    }

    const keys = [
      'imageUrl',
      'image',
      'thumbnail',
      'banner',
      'bannerUrl',
      'logo',
      'logoUrl',
      'photo',
      'avatar',
      'iconUrl',
    ];
    for (final key in keys) {
      addUrl(map[key]);
    }
    final images = map['images'];
    if (images is List) {
      for (final item in images) {
        addUrl(item);
      }
    }
    return urls;
  }

  /// Extracts the first valid image URL from a backend JSON map.
  static String extractUrl(Map<String, dynamic>? map) {
    final urls = extractUrls(map);
    return urls.isNotEmpty ? urls.first : '';
  }

  @override
  Widget build(BuildContext context) {
    final url = imageUrl?.trim() ?? '';
    final fallback = Center(
      child: Icon(
        fallbackIcon,
        color: fallbackColor,
        size: iconSize,
      ),
    );

    if (!url.startsWith('http')) {
      return SizedBox(width: width, height: height, child: fallback);
    }

    final img = Image.network(
      url,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (_, _, _) => fallback,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return fallback;
      },
    );

    if (borderRadius != null) {
      return ClipRRect(borderRadius: borderRadius!, child: img);
    }
    return img;
  }
}
