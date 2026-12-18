import 'package:dio/dio.dart';
import 'package:get/get.dart' hide Response;

import '../../core/constants/api_constants.dart';
import '../../core/network/dio_client.dart';

/// Module 08 (Master Product Catalog & Barcode Scanner) & Module 15 (Wishlist & Reviews).
class ProductApiService extends GetxService {
  final DioClient _client;

  ProductApiService(this._client);

  /// GET /api/v1/products
  Future<Response<dynamic>> getProducts({
    String? query,
    String? category,
    String? brand,
    String? tag,
    int? page,
    int? limit,
  }) {
    return _client.get(
      ApiConstants.products,
      queryParameters: {
        if (query != null && query.isNotEmpty) 'q': query,
        if (category != null && category.isNotEmpty) 'category': category,
        if (brand != null && brand.isNotEmpty) 'brand': brand,
        if (tag != null && tag.isNotEmpty) 'tag': tag,
        'page': ?page,
        'limit': ?limit,
      },
    );
  }

  /// GET /api/v1/products/barcode/:barcode
  Future<Response<dynamic>> getProductByBarcode({required String barcode}) {
    return _client.get(ApiConstants.productByBarcode(barcode));
  }

  /// GET /api/v1/products/categories
  Future<Response<dynamic>> getCategories() {
    return _client.get(ApiConstants.productCategories);
  }

  /// POST /api/v1/products/:id/wishlist
  Future<Response<dynamic>> addToWishlist({required String productId}) {
    return _client.post(ApiConstants.productWishlist(productId));
  }

  /// GET /api/v1/products/wishlist
  Future<Response<dynamic>> getWishlist() {
    return _client.get(ApiConstants.wishlist);
  }

  /// POST /api/v1/products/:id/reviews
  Future<Response<dynamic>> submitReview({
    required String productId,
    required int rating,
    required String comment,
  }) {
    return _client.post(
      ApiConstants.productReviews(productId),
      data: {'rating': rating, 'comment': comment},
    );
  }

  /// GET /api/v1/products/:id/reviews
  Future<Response<dynamic>> getReviews({required String productId}) {
    return _client.get(ApiConstants.productReviews(productId));
  }
}
