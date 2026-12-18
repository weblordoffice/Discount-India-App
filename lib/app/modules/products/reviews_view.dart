// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/utils/app_background_scafold.dart';
import '../../core/utils/responsive.dart';
import 'products_controller.dart';

class ReviewsScreen extends StatefulWidget {
  const ReviewsScreen({super.key});

  @override
  State<ReviewsScreen> createState() => _ReviewsScreenState();
}

class _ReviewsScreenState extends State<ReviewsScreen> {
  static const Color _navy = Color(0xFF0A2240);
  static const Color _primaryRed = Color(0xFFE30613);
  static const Color _orange = Color(0xFFFF8C00);

  ProductsController get _controller => Get.isRegistered<ProductsController>()
      ? Get.find<ProductsController>()
      : Get.put(ProductsController());

  String get _productId => (Get.arguments is Map &&
          Get.arguments['productId'] != null)
      ? Get.arguments['productId'].toString()
      : 'prod_amul_milk';

  @override
  void initState() {
    super.initState();
    _controller.loadReviews(_productId);
  }

  void _openWriteReviewSheet() {
    final commentController = TextEditingController();
    int selectedStars = 5;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                22,
                18,
                22,
                22 + MediaQuery.of(ctx).viewInsets.bottom,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Write a Review',
                    style: TextStyle(
                      fontSize: Responsive.sp(20),
                      fontWeight: FontWeight.w800,
                      color: _navy,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: List.generate(5, (i) {
                      return IconButton(
                        onPressed: () =>
                            setModalState(() => selectedStars = i + 1),
                        icon: Icon(
                          i < selectedStars
                              ? Icons.star_rounded
                              : Icons.star_border_rounded,
                          color: _orange,
                          size: 32,
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: commentController,
                    maxLines: 3,
                    decoration: InputDecoration(
                      hintText: 'Share your experience...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: () async {
                        final text = commentController.text.trim();
                        if (text.isEmpty) return;
                        await _controller.submitReview(
                          productId: _productId,
                          rating: selectedStars,
                          comment: text,
                        );
                        if (ctx.mounted) Navigator.pop(ctx);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _primaryRed,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Submit Review',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    const breakdown = [
      (stars: 5, pct: 0.72),
      (stars: 4, pct: 0.18),
      (stars: 3, pct: 0.06),
      (stars: 2, pct: 0.02),
      (stars: 1, pct: 0.02),
    ];

    return AppBackgroundScaffold(
      overlayOpacity: 0.25,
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
                Material(
                  color: Colors.white,
                  shape: const CircleBorder(),
                  elevation: 2,
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () => Get.back<void>(),
                    child: const Padding(
                      padding: EdgeInsets.all(8),
                      child: Icon(
                        Icons.arrow_back_ios_new_rounded,
                        color: _navy,
                        size: 18,
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    'Customer Reviews (12K)',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: Responsive.sp(19.5),
                      fontWeight: FontWeight.w800,
                      color: _navy,
                    ),
                  ),
                ),
                const SizedBox(width: 36),
              ],
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                Responsive.w(18),
                Responsive.h(8),
                Responsive.w(18),
                Responsive.h(28),
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 680),
                  child: Column(
                    children: [
                      // 2. Rating Summary White Card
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
                        child: Row(
                          children: [
                            Column(
                              children: [
                                Text(
                                  '4.5',
                                  style: TextStyle(
                                    fontSize: Responsive.sp(42),
                                    fontWeight: FontWeight.w900,
                                    color: _navy,
                                    height: 1.0,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  children: List.generate(
                                    5,
                                    (i) => Icon(
                                      i < 4
                                          ? Icons.star_rounded
                                          : Icons.star_half_rounded,
                                      color: _orange,
                                      size: 18,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'out of 5',
                                  style: TextStyle(
                                    fontSize: Responsive.sp(13.5),
                                    color: const Color(0xFF6B7B8C),
                                  ),
                                ),
                              ],
                            ),
                            Container(
                              width: 1,
                              height: 96,
                              margin:
                                  EdgeInsets.symmetric(horizontal: Responsive.w(14)),
                              color: const Color(0xFFE3E8EE),
                            ),
                            Expanded(
                              child: Column(
                                children: breakdown.map((b) {
                                  return Padding(
                                    padding:
                                        const EdgeInsets.symmetric(vertical: 3),
                                    child: Row(
                                      children: [
                                        Text(
                                          '${b.stars}',
                                          style: TextStyle(
                                            fontSize: Responsive.sp(13),
                                            fontWeight: FontWeight.w700,
                                            color: _navy,
                                          ),
                                        ),
                                        const SizedBox(width: 3),
                                        const Icon(
                                          Icons.star_rounded,
                                          color: _orange,
                                          size: 14,
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: ClipRRect(
                                            borderRadius:
                                                BorderRadius.circular(6),
                                            child: LinearProgressIndicator(
                                              value: b.pct,
                                              minHeight: 8,
                                              backgroundColor:
                                                  const Color(0xFFFFEBD6),
                                              valueColor:
                                                  const AlwaysStoppedAnimation(
                                                _orange,
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        SizedBox(
                                          width: 34,
                                          child: Text(
                                            '${(b.pct * 100).toInt()}%',
                                            textAlign: TextAlign.right,
                                            style: TextStyle(
                                              fontSize: Responsive.sp(12.5),
                                              fontWeight: FontWeight.w600,
                                              color: _navy,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                }).toList(),
                              ),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: Responsive.h(16)),

                      // 3. Write a Review CTA Button
                      SizedBox(
                        width: double.infinity,
                        height: Responsive.h(50),
                        child: ElevatedButton.icon(
                          onPressed: _openWriteReviewSheet,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _primaryRed,
                            foregroundColor: Colors.white,
                            elevation: 4,
                            shadowColor: _primaryRed.withValues(alpha: 0.35),
                            shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(Responsive.r(13)),
                            ),
                          ),
                          icon: const Icon(Icons.edit_rounded, size: 19),
                          label: Text(
                            'Write a Review',
                            style: TextStyle(
                              fontSize: Responsive.sp(16),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),

                      SizedBox(height: Responsive.h(16)),

                      // 4. Customer Review Cards
                      Obx(
                        () => Column(
                          children: _controller.reviews
                              .map((r) => _buildReviewCard(r))
                              .toList(),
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

  Widget _buildReviewCard(Map<String, dynamic> r) {
    return Container(
      margin: EdgeInsets.only(bottom: Responsive.h(14)),
      padding: EdgeInsets.all(Responsive.w(16)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(Responsive.r(18)),
        boxShadow: [
          BoxShadow(
            color: _navy.withValues(alpha: 0.06),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: const Color(0xFF2F6BC4),
                child: Text(
                  r['initial'] as String,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      r['name'] as String,
                      style: TextStyle(
                        fontSize: Responsive.sp(15.5),
                        fontWeight: FontWeight.w800,
                        color: _navy,
                      ),
                    ),
                    Text(
                      r['time'] as String,
                      style: TextStyle(
                        fontSize: Responsive.sp(12.5),
                        color: const Color(0xFF6B7B8C),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.thumb_up_alt_outlined,
                size: 17,
                color: Colors.grey.shade600,
              ),
              const SizedBox(width: 4),
              Text(
                '${r['likes']}',
                style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
              ),
              const SizedBox(width: 4),
              Icon(
                Icons.more_vert_rounded,
                size: 19,
                color: Colors.grey.shade600,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: List.generate(
              5,
              (i) => Icon(
                i < (r['rating'] as int)
                    ? Icons.star_rounded
                    : Icons.star_border_rounded,
                color: _orange,
                size: 18,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            r['comment'] as String,
            style: TextStyle(fontSize: Responsive.sp(14.5), color: _navy),
          ),
        ],
      ),
    );
  }
}
