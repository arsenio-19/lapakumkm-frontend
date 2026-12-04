import '../config/api_config.dart';
import '../models/cart_model.dart';
import 'api_service.dart';

class CartService {
  final ApiService _apiService;

  CartService({ApiService? apiService})
      : _apiService = apiService ?? ApiService();

  Future<CartModel> getCart() async {
    final response = await _apiService.get(
      ApiConfig.cartEndpoint,
    );

    if (response['success'] != true) {
      throw Exception(
        response['message'] ?? 'Gagal mengambil keranjang.',
      );
    }

    return CartModel.fromJson(
      response['data'] as Map<String, dynamic>,
    );
  }

  Future<void> addToCart({
    required int productId,
    int quantity = 1,
  }) async {
    final response = await _apiService.post(
      '${ApiConfig.cartEndpoint}/items',
      {
        'product_id': productId,
        'quantity': quantity,
      },
    );

    if (response['success'] != true) {
      throw Exception(
        response['message'] ?? 'Gagal menambahkan produk.',
      );
    }
  }

  Future<void> updateCartItem({
    required int cartItemId,
    required int quantity,
  }) async {
    final response = await _apiService.put(
      '${ApiConfig.cartEndpoint}/items/$cartItemId',
      {
        'quantity': quantity,
      },
    );

    if (response['success'] != true) {
      throw Exception(
        response['message'] ?? 'Gagal memperbarui keranjang.',
      );
    }
  }

  Future<void> removeCartItem(int cartItemId) async {
    final response = await _apiService.delete(
      '${ApiConfig.cartEndpoint}/items/$cartItemId',
    );

    if (response['success'] != true) {
      throw Exception(
        response['message'] ?? 'Gagal menghapus produk.',
      );
    }
  }
}