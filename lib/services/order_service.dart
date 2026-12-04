import '../models/order_model.dart';
import 'api_service.dart';

class OrderService {
  final ApiService _apiService;

  OrderService({ApiService? apiService})
      : _apiService = apiService ?? ApiService();

  // Memastikan respons API berbentuk Map.
  Map<String, dynamic> _asMap(dynamic value) {
    if (value is Map<String, dynamic>) {
      return value;
    }

    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }

    throw Exception('Format respons server tidak valid.');
  }

  // Memeriksa keberhasilan respons API.
  void _checkResponse(
    Map<String, dynamic> response,
    String defaultMessage,
  ) {
    if (response['success'] != true) {
      throw Exception(response['message'] ?? defaultMessage);
    }
  }

  // Membuat pesanan melalui checkout.
  Future<Map<String, dynamic>> checkout({
    required String shippingAddress,
    String paymentMethod = 'bank_transfer',
  }) async {
    final response = _asMap(
      await _apiService.post('/orders/checkout', {
        'shipping_address': shippingAddress,
        'payment_method': paymentMethod,
      }),
    );

    _checkResponse(response, 'Gagal membuat pesanan.');

    final data = _asMap(response['data']);
    final order = data['order'] ?? data;

    return _asMap(order);
  }

  // Memproses pembayaran simulasi.
  Future<Map<String, dynamic>> payOrder(int orderId) async {
    final response = _asMap(
      await _apiService.post(
        '/orders/$orderId/pay',
        {},
      ),
    );

    _checkResponse(response, 'Gagal memproses pembayaran.');

    final data = _asMap(response['data']);
    final order = data['order'] ?? data;

    return _asMap(order);
  }

  // Mengambil seluruh riwayat pesanan buyer.
  Future<List<OrderModel>> getOrders() async {
    final response = _asMap(
      await _apiService.get('/orders'),
    );

    _checkResponse(
      response,
      'Gagal mengambil riwayat pesanan.',
    );

    final data = response['data'];

    dynamic orders;

    if (data is List) {
      orders = data;
    } else if (data is Map) {
      orders = data['orders'];
    }

    if (orders is! List) {
      throw Exception('Data riwayat pesanan tidak ditemukan.');
    }

    return orders.map((item) {
      return OrderModel.fromJson(_asMap(item));
    }).toList();
  }

  // Mengambil detail pesanan buyer berdasarkan ID.
  Future<OrderModel> getOrderById(int orderId) async {
    final response = _asMap(
      await _apiService.get('/orders/$orderId'),
    );

    _checkResponse(
      response,
      'Gagal mengambil detail pesanan.',
    );

    final data = _asMap(response['data']);

    final order = _asMap(
      data['order'] ?? data,
    );

    // Menggabungkan items dari respons backend.
    if (data['items'] is List) {
      order['items'] = data['items'];
    }

    return OrderModel.fromJson(order);
  }

 // SELLER: Mengambil seluruh pesanan masuk.
Future<List<OrderModel>> getSellerOrders() async {
  final response = _asMap(
    await _apiService.get('/orders/seller/orders'),
  );

  _checkResponse(
    response,
    'Gagal mengambil pesanan masuk.',
  );

  final data = response['data'];

  dynamic orders;

  if (data is List) {
    orders = data;
  } else if (data is Map) {
    orders = data['orders'];
  }

  if (orders is! List) {
    throw Exception('Data pesanan seller tidak ditemukan.');
  }

  return orders.map((item) {
    return OrderModel.fromJson(_asMap(item));
  }).toList();
}

  // SELLER: Mengambil detail pesanan berdasarkan ID.
  Future<OrderModel> getSellerOrderById(int orderId) async {
    final response = _asMap(
      await _apiService.get(
        '/orders/seller/orders/$orderId',
      ),
    );

    _checkResponse(
      response,
      'Gagal mengambil detail pesanan seller.',
    );

    final data = _asMap(response['data']);

    final order = _asMap(
      data['order'] ?? data,
    );

    // Menggabungkan items dari respons backend.
    if (data['items'] is List) {
      order['items'] = data['items'];
    }

    return OrderModel.fromJson(order);
  }

  // SELLER: Memperbarui status produk dalam pesanan.
  Future<bool> updateSellerOrderItemStatus({
    required int itemId,
    required String status,
  }) async {
    const allowedStatuses = [
      'processed',
      'shipped',
    ];

    if (!allowedStatuses.contains(status)) {
      throw Exception('Status pesanan tidak valid.');
    }

    final response = _asMap(
      await _apiService.patch(
        '/orders/seller/order-items/$itemId/status',
        {
          'status': status,
        },
      ),
    );

    _checkResponse(
      response,
      'Gagal memperbarui status pesanan.',
    );

    return true;
  }
}