class CartItemModel {
  final int id;
  final int productId;
  final String name;
  final String description;
  final double price;
  final String? image;
  final int stock;
  final int quantity;
  final double subtotal;

  CartItemModel({
    required this.id,
    required this.productId,
    required this.name,
    required this.description,
    required this.price,
    this.image,
    required this.stock,
    required this.quantity,
    required this.subtotal,
  });

  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    return CartItemModel(
      id: json['id'] ?? 0,
      productId: json['product_id'] ?? 0,
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      price: double.tryParse(json['price']?.toString() ?? '0') ?? 0,
      image: json['image'],
      stock: json['stock'] ?? 0,
      quantity: json['quantity'] ?? 0,
      subtotal: double.tryParse(
            json['subtotal']?.toString() ?? '0',
          ) ??
          0,
    );
  }
}

class CartModel {
  final List<CartItemModel> items;
  final int totalItems;
  final double totalPrice;

  CartModel({
    required this.items,
    required this.totalItems,
    required this.totalPrice,
  });

  factory CartModel.fromJson(Map<String, dynamic> json) {
    return CartModel(
      items: (json['items'] as List<dynamic>? ?? [])
          .map(
            (item) => CartItemModel.fromJson(
              item as Map<String, dynamic>,
            ),
          )
          .toList(),
      totalItems: json['total_items'] ?? 0,
      totalPrice: double.tryParse(
            json['total_price']?.toString() ?? '0',
          ) ??
          0,
    );
  }
}
