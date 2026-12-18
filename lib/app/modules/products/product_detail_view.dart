// ignore: deprecated_member_use
import 'dart:async';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/utils/app_background_scafold.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/app_network_image.dart';
import '../../routes/app_routes.dart';
import 'products_controller.dart';

class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({super.key});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  int _quantity = 1;
  bool _inWishlist = false;
  int _currentImageIndex = 0;
  late Map<String, dynamic> _product;
  late List<String> _imageUrls;
  final PageController _pageController = PageController();
  Timer? _autoSlideTimer;

  static const Color _navy = Color(0xFF0A2240);
  static const Color _primaryRed = Color(0xFFE30613);

  ProductsController get _controller => Get.isRegistered<ProductsController>()
      ? Get.find<ProductsController>()
      : Get.put(ProductsController());

  @override
  void initState() {
    super.initState();
    _product = Get.arguments is Map<String, dynamic>
        ? Map<String, dynamic>.from(Get.arguments as Map<String, dynamic>)
        : <String, dynamic>{};
    _imageUrls = _resolveImageUrls();
    if (_imageUrls.length > 1) {
      _autoSlideTimer = Timer.periodic(const Duration(seconds: 3), (_) {
        if (!mounted || !_pageController.hasClients) return;
        final next = (_currentImageIndex + 1) % _imageUrls.length;
        _pageController.animateToPage(
          next,
          duration: const Duration(milliseconds: 450),
          curve: Curves.easeInOut,
        );
      });
    }
  }

  @override
  void dispose() {
    _autoSlideTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  List<String> _resolveImageUrls() {
    final urls = <String>[];
    final passedList = _product['imageUrls'];
    if (passedList is List) {
      for (final item in passedList) {
        final s = item?.toString().trim() ?? '';
        if (s.startsWith('http') && !urls.contains(s)) urls.add(s);
      }
    }
    final single = (_product['imageUrl'] ?? '').toString().trim();
    if (single.startsWith('http') && !urls.contains(single)) {
      urls.add(single);
    }
    final raw = _product['raw'];
    if (raw is Map<String, dynamic>) {
      for (final u in AppNetworkImage.extractUrls(raw)) {
        if (!urls.contains(u)) urls.add(u);
      }
    }
    return urls;
  }

  String get _productId => (_product['id'] ?? '').toString();
  String get _productName => (_product['name'] ?? 'Product Details').toString();
  String get _productWeight => (_product['weight'] ?? '').toString();
  String get _productPrice {
    final p = (_product['price'] ?? '').toString().trim();
    if (p.isNotEmpty) return p;
    return (_product['mrp'] ?? '').toString().trim();
  }

  String get _productMrp {
    final p = (_product['price'] ?? '').toString().trim();
    final m = (_product['mrp'] ?? '').toString().trim();
    return (p.isNotEmpty && m.isNotEmpty && p != m) ? m : '';
  }

  String get _productOff => (_product['off'] ?? '').toString().trim();
  String get _productDescription {
    final desc = (_product['description'] ?? '').toString().trim();
    if (desc.isNotEmpty) return desc;
    if (_productWeight.isNotEmpty) return '$_productName ($_productWeight)';
    return _productName;
  }

  @override
  Widget build(BuildContext context) {
    return AppBackgroundScaffold(
      overlayOpacity: 0.0,
      useSafeArea: false,
      body: Column(
        children: [
          // 1. Top Product Showcase Area (Full Width & Height + Auto-Slide)
          Expanded(
            flex: 5,
            child: Stack(
              children: [
                Positioned.fill(
                  child: _imageUrls.isNotEmpty
                      ? PageView.builder(
                          controller: _pageController,
                          itemCount: _imageUrls.length,
                          onPageChanged: (idx) =>
                              setState(() => _currentImageIndex = idx),
                          itemBuilder: (context, idx) => AppNetworkImage(
                            imageUrl: _imageUrls[idx],
                            fallbackIcon: Icons.shopping_bag_rounded,
                            fallbackColor: Colors.white,
                            iconSize: Responsive.w(64),
                            width: double.infinity,
                            height: double.infinity,
                            fit: BoxFit.cover,
                          ),
                        )
                      : Container(
                          width: double.infinity,
                          height: double.infinity,
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Color(0xFFE50914), Color(0xFFC6000B)],
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                            ),
                          ),
                          child: SafeArea(
                            bottom: false,
                            child: Center(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 24,
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.shopping_bag_rounded,
                                      color: Colors.white,
                                      size: Responsive.w(64),
                                    ),
                                    SizedBox(height: Responsive.h(10)),
                                    Text(
                                      _productName,
                                      textAlign: TextAlign.center,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: Responsive.sp(22),
                                        fontWeight: FontWeight.w900,
                                        color: Colors.white,
                                        height: 1.1,
                                      ),
                                    ),
                                    if (_productWeight.isNotEmpty) ...[
                                      SizedBox(height: Responsive.h(6)),
                                      Text(
                                        _productWeight,
                                        style: TextStyle(
                                          color: const Color(0xFFFFEBEE),
                                          fontSize: Responsive.sp(13),
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                ),

                if (_imageUrls.length > 1)
                  Positioned(
                    bottom: 14,
                    left: 0,
                    right: 0,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(_imageUrls.length, (idx) {
                        final active = idx == _currentImageIndex;
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          width: active ? 18 : 7,
                          height: 7,
                          decoration: BoxDecoration(
                            color: active
                                ? _primaryRed
                                : Colors.white.withValues(alpha: 0.75),
                            borderRadius: BorderRadius.circular(6),
                          ),
                        );
                      }),
                    ),
                  ),

                // Top Back, Heart, Share Buttons
                SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _circleIconBtn(
                          icon: Icons.arrow_back_ios_new_rounded,
                          onTap: () => Get.back<void>(),
                        ),
                        Row(
                          children: [
                            _circleIconBtn(
                              icon: _inWishlist
                                  ? Icons.favorite_rounded
                                  : Icons.favorite_border_rounded,
                              iconColor: _inWishlist ? _primaryRed : _navy,
                              onTap: () async {
                                setState(() => _inWishlist = !_inWishlist);
                                await _controller.toggleWishlist(_productId);
                              },
                            ),
                            const SizedBox(width: 10),
                            _circleIconBtn(
                              icon: Icons.share_outlined,
                              onTap: () {
                                final pricePart = _productPrice.isNotEmpty
                                    ? ' at $_productPrice'
                                    : '';
                                final link = _productId.isNotEmpty
                                    ? 'https://discount.webvisionsoftech.tech/products/$_productId'
                                    : 'https://discount.webvisionsoftech.tech';
                                SharePlus.instance.share(
                                  ShareParams(
                                    text:
                                        'Check out $_productName$pricePart on Discount India!\n$link',
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // 2. Bottom White Rounded Product Details Sheet
          Expanded(
            flex: 6,
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(Responsive.r(28)),
                ),
                boxShadow: [
                  BoxShadow(
                    color: _navy.withValues(alpha: 0.08),
                    blurRadius: 20,
                    offset: const Offset(0, -6),
                  ),
                ],
              ),
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  Responsive.w(22),
                  Responsive.h(22),
                  Responsive.w(22),
                  Responsive.h(18),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _productName,
                      style: TextStyle(
                        fontSize: Responsive.sp(22),
                        fontWeight: FontWeight.w800,
                        color: _navy,
                      ),
                    ),
                    SizedBox(height: Responsive.h(8)),

                    // Rating Row (Tap -> Customer Reviews)
                    GestureDetector(
                      onTap: () => Get.toNamed(
                        AppRoutes.productReviews,
                        arguments: {'productId': _productId},
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.star_rounded,
                            color: Color(0xFFFFB300),
                            size: 20,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            '4.5',
                            style: TextStyle(
                              fontSize: Responsive.sp(15),
                              fontWeight: FontWeight.w800,
                              color: _navy,
                            ),
                          ),
                          const SizedBox(width: 5),
                          Text(
                            '(12k reviews)',
                            style: TextStyle(
                              fontSize: Responsive.sp(14.5),
                              color: const Color(0xFF5A6B7C),
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: Responsive.h(14)),

                    // Price + MRP + Discount Badge + Compare AI Link
                    Row(
                      children: [
                        Expanded(
                          child: Wrap(
                            spacing: 8,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              if (_productPrice.isNotEmpty)
                                Text(
                                  _productPrice,
                                  style: TextStyle(
                                    fontSize: Responsive.sp(25),
                                    fontWeight: FontWeight.w900,
                                    color: _primaryRed,
                                  ),
                                ),
                              if (_productMrp.isNotEmpty)
                                Text(
                                  _productMrp,
                                  style: TextStyle(
                                    fontSize: Responsive.sp(15.5),
                                    color: const Color(0xFF8C9AA8),
                                    decoration: TextDecoration.lineThrough,
                                  ),
                                ),
                              if (_productOff.isNotEmpty)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFFEBEE),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    _productOff,
                                    style: TextStyle(
                                      color: _primaryRed,
                                      fontSize: Responsive.sp(12),
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        TextButton.icon(
                          onPressed: () => Get.toNamed(AppRoutes.compare),
                          icon: const Icon(Icons.auto_awesome_rounded, size: 16),
                          label: const Text('Compare'),
                          style: TextButton.styleFrom(
                            foregroundColor: const Color(0xFF5C4DFF),
                            textStyle: const TextStyle(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: Responsive.h(14)),

                    Text(
                      'About Product',
                      style: TextStyle(
                        fontSize: Responsive.sp(16.5),
                        fontWeight: FontWeight.w800,
                        color: _navy,
                      ),
                    ),
                    SizedBox(height: Responsive.h(6)),
                    Text(
                      _productDescription,
                      style: TextStyle(
                        fontSize: Responsive.sp(14.5),
                        color: const Color(0xFF5A6B7C),
                        height: 1.4,
                      ),
                    ),

                    SizedBox(height: Responsive.h(20)),

                    // Quantity Stepper + Add to Wishlist Row
                    Row(
                      children: [
                        Container(
                          height: Responsive.h(46),
                          decoration: BoxDecoration(
                            border: Border.all(color: const Color(0xFFD0D7DE)),
                            borderRadius:
                                BorderRadius.circular(Responsive.r(12)),
                          ),
                          child: Row(
                            children: [
                              IconButton(
                                onPressed: () {
                                  if (_quantity > 1) {
                                    setState(() => _quantity--);
                                  }
                                },
                                icon: const Icon(Icons.remove_rounded, size: 19),
                                color: _navy,
                              ),
                              Text(
                                '$_quantity',
                                style: TextStyle(
                                  fontSize: Responsive.sp(16),
                                  fontWeight: FontWeight.w800,
                                  color: _navy,
                                ),
                              ),
                              IconButton(
                                onPressed: () => setState(() => _quantity++),
                                icon: const Icon(Icons.add_rounded, size: 19),
                                color: _navy,
                              ),
                            ],
                          ),
                        ),
                        SizedBox(width: Responsive.w(12)),
                        Expanded(
                          child: SizedBox(
                            height: Responsive.h(46),
                            child: TextButton.icon(
                              onPressed: () =>
                                  setState(() => _inWishlist = !_inWishlist),
                              style: TextButton.styleFrom(
                                backgroundColor: const Color(0xFFFFF0F1),
                                foregroundColor: _primaryRed,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(
                                    Responsive.r(12),
                                  ),
                                ),
                              ),
                              icon: Icon(
                                _inWishlist
                                    ? Icons.favorite_rounded
                                    : Icons.favorite_border_rounded,
                                size: 20,
                              ),
                              label: Text(
                                _inWishlist ? 'Wishlisted' : 'Add to Wishlist',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: Responsive.sp(14),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: Responsive.h(14)),

                    // Add to Cart Red CTA Button
                    SizedBox(
                      width: double.infinity,
                      height: Responsive.h(54),
                      child: ElevatedButton.icon(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Added $_quantity x Amul Taaza Milk to Cart',
                              ),
                              backgroundColor: const Color(0xFF138808),
                            ),
                          );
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
                        icon: const Icon(Icons.shopping_cart_rounded),
                        label: Text(
                          'Add to Cart',
                          style: TextStyle(
                            fontSize: Responsive.sp(16.5),
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _circleIconBtn({
    required IconData icon,
    required VoidCallback onTap,
    Color iconColor = _navy,
  }) {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(),
      elevation: 3,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Icon(icon, size: 20, color: iconColor),
        ),
      ),
    );
  }
}
