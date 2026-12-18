import 'package:dio/dio.dart';
import 'package:get/get.dart' hide Response;

import '../../core/constants/api_constants.dart';
import '../../core/network/dio_client.dart';

/// Module 10: Smart 3-Store Shopping List Comparison & 1-Click Reservation.
class ShoppingListApiService extends GetxService {
  final DioClient _client;

  ShoppingListApiService(this._client);

  /// POST /api/v1/shopping-lists
  Future<Response<dynamic>> createShoppingList({
    required String title,
    required List<Map<String, dynamic>> items,
  }) {
    return _client.post(
      ApiConstants.shoppingLists,
      data: {'title': title, 'items': items},
    );
  }

  /// POST /api/v1/shopping-lists/compare-adhoc
  Future<Response<dynamic>> compareAdhoc({
    required List<Map<String, dynamic>> items,
    required double latitude,
    required double longitude,
    double radiusKm = 10,
  }) {
    return _client.post(
      ApiConstants.compareShoppingListAdhoc,
      data: {
        'items': items,
        'latitude': latitude,
        'longitude': longitude,
        'radiusKm': radiusKm,
      },
    );
  }

  /// POST /api/v1/shopping-lists/:id/reserve
  Future<Response<dynamic>> reserveShoppingList({
    required String listId,
    required String storeId,
  }) {
    return _client.post(
      ApiConstants.reserveShoppingList(listId),
      data: {'storeId': storeId},
    );
  }
}
