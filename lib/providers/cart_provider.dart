import 'package:flutter/material.dart';

import '../models/cart_model.dart';
import '../services/cart_service.dart';

class CartProvider extends ChangeNotifier {
  final CartService _cartService;

  CartProvider({CartService? cartService})
      : _cartService = cartService ?? CartService();

  List<CartItemModel> _items = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<CartItemModel> get items => _items;

  bool get isLoading => _isLoading;

  String? get errorMessage => _errorMessage;

  int get totalItems {
    return _items.fold(
      0,
      (total, item) => total + item.quantity,
    );
  }

  double get totalPrice {
    return _items.fold(
      0,
      (total, item) => total + item.subtotal,
    );
  }

  // Mengambil data keranjang
  Future<void> fetchCart() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final cart = await _cartService.getCart();
      _items = cart.items;
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Menambahkan produk
  Future<bool> addToCart({
    required int productId,
    int quantity = 1,
  }) async {
    try {
      _errorMessage = null;

      await _cartService.addToCart(
        productId: productId,
        quantity: quantity,
      );

      await fetchCart();

      return _errorMessage == null;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  // Mengubah jumlah produk
  Future<bool> updateQuantity({
    required int cartItemId,
    required int quantity,
  }) async {
    try {
      _errorMessage = null;

      await _cartService.updateCartItem(
        cartItemId: cartItemId,
        quantity: quantity,
      );

      await fetchCart();

      return _errorMessage == null;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  // Menghapus produk
  Future<bool> removeItem(int cartItemId) async {
    try {
      _errorMessage = null;

      await _cartService.removeCartItem(cartItemId);

      await fetchCart();

      return _errorMessage == null;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  // Mengosongkan data lokal
  void clearCart() {
    _items = [];
    _errorMessage = null;
    notifyListeners();
  }
}
