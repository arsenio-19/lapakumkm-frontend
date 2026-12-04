class OrderItemModel {
  final int id;
  final int productId;
  final String productName;
  final String? image;
  final int quantity;
  final double price;
  final double subtotal;
  final String? sellerStatus;

  OrderItemModel({
    required this.id,
    required this.productId,
    required this.productName,
    this.image,
    required this.quantity,
    required this.price,
    required this.subtotal,
    this.sellerStatus,
  });

  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    return OrderItemModel(
      id: _parseInt(json['id'] ?? json['order_item_id']),
      productId: _parseInt(json['product_id']),
      productName: (
        json['product_name'] ??
        json['name'] ??
        'Produk'
      ).toString(),
      image: (
        json['product_image'] ?? json['image']
      )?.toString(),
      quantity: _parseInt(json['quantity']),
      price: _parseDouble(json['price']),
      subtotal: _parseDouble(json['subtotal']),
      sellerStatus: json['seller_status']?.toString(),
    );
  }
}

class OrderModel {
  final int id;
  final int buyerId;
  final String? buyerName;
  final double totalPrice;
  final String status;
  final String shippingAddress;
  final DateTime createdAt;
  final int totalItems;
  final int totalQuantity;
  final String? paymentMethod;
  final String? paymentStatus;
  final List<OrderItemModel> items;

  OrderModel({
    required this.id,
    required this.buyerId,
    this.buyerName,
    required this.totalPrice,
    required this.status,
    required this.shippingAddress,
    required this.createdAt,
    required this.totalItems,
    this.totalQuantity = 0,
    this.paymentMethod,
    this.paymentStatus,
    this.items = const [],
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];

    return OrderModel(
      id: _parseInt(json['id']),
      buyerId: _parseInt(json['buyer_id']),
      buyerName: json['buyer_name']?.toString(),
      totalPrice: _parseDouble(json['total_price']),
      status: (json['status'] ?? 'pending').toString(),
      shippingAddress:
          (json['shipping_address'] ?? '').toString(),
      createdAt: _parseDate(json['created_at']),
      totalItems: _parseInt(json['total_items']),
      totalQuantity: _parseInt(json['total_quantity']),
      paymentMethod: json['payment_method']?.toString(),
      paymentStatus: json['payment_status']?.toString(),
      items: rawItems is List
          ? rawItems
              .whereType<Map>()
              .map(
                (item) => OrderItemModel.fromJson(
                  Map<String, dynamic>.from(item),
                ),
              )
              .toList()
          : [],
    );
  }
}

int _parseInt(dynamic value) {
  if (value == null) return 0;

  if (value is int) return value;

  if (value is num) return value.toInt();

  return int.tryParse(value.toString()) ?? 0;
}

double _parseDouble(dynamic value) {
  if (value == null) return 0.0;

  if (value is num) return value.toDouble();

  return double.tryParse(value.toString()) ?? 0.0;
}

DateTime _parseDate(dynamic value) {
  if (value == null) return DateTime.now();

  return DateTime.tryParse(value.toString()) ?? DateTime.now();
}