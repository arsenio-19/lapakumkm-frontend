import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../models/product_model.dart';
import '../services/product_service.dart';

class ProductProvider extends ChangeNotifier {
  final ProductService _productService;

  ProductProvider({ProductService? productService})
      : _productService = productService ?? ProductService();

  // Daftar seluruh produk
  List<ProductModel> _products = [];

  // Daftar produk milik seller
  List<ProductModel> _myProducts = [];

  bool _isLoading = false;
  bool _isSellerLoading = false;
  bool _isProcessing = false;

  String? _errorMessage;
  String? _sellerErrorMessage;

  List<ProductModel> get products => _products;
  List<ProductModel> get myProducts => _myProducts;

  bool get isLoading => _isLoading;
  bool get isSellerLoading => _isSellerLoading;
  bool get isProcessing => _isProcessing;

  String? get errorMessage => _errorMessage;
  String? get sellerErrorMessage => _sellerErrorMessage;

  // Mengambil seluruh produk
  Future<void> fetchProducts() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _products = await _productService.getProducts();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Mengambil produk milik seller
  Future<void> fetchMyProducts() async {
    _isSellerLoading = true;
    _sellerErrorMessage = null;
    notifyListeners();

    try {
      _myProducts = await _productService.getMyProducts();
    } catch (e) {
      _sellerErrorMessage = e.toString();
    } finally {
      _isSellerLoading = false;
      notifyListeners();
    }
  }

  // Refresh seluruh produk
  Future<void> refreshProducts() async {
    await fetchProducts();
  }

  // Refresh produk seller
  Future<void> refreshMyProducts() async {
    await fetchMyProducts();
  }

  // Menambahkan produk
  Future<bool> createProduct({
    required int categoryId,
    required String name,
    required String description,
    required double price,
    required int stock,
    String? imagePath,
    Uint8List? imageBytes,
    String? imageName,
  }) async {
    _isProcessing = true;
    _sellerErrorMessage = null;
    notifyListeners();

    try {
      await _productService.createProduct(
        categoryId: categoryId,
        name: name,
        description: description,
        price: price,
        stock: stock,
        imagePath: imagePath,
        imageBytes: imageBytes,
        imageName: imageName,
      );

      await fetchMyProducts();
      await fetchProducts();

      return true;
    } catch (e) {
      _sellerErrorMessage = e.toString();
      return false;
    } finally {
      _isProcessing = false;
      notifyListeners();
    }
  }

  // Mengedit produk
  Future<bool> updateProduct({
    required int id,
    required int categoryId,
    required String name,
    required String description,
    required double price,
    required int stock,
    String? imagePath,
    Uint8List? imageBytes,
    String? imageName,
  }) async {
    _isProcessing = true;
    _sellerErrorMessage = null;
    notifyListeners();

    try {
      await _productService.updateProduct(
        id: id,
        categoryId: categoryId,
        name: name,
        description: description,
        price: price,
        stock: stock,
        imagePath: imagePath,
        imageBytes: imageBytes,
        imageName: imageName,
      );

      await fetchMyProducts();
      await fetchProducts();

      return true;
    } catch (e) {
      _sellerErrorMessage = e.toString();
      return false;
    } finally {
      _isProcessing = false;
      notifyListeners();
    }
  }

  // Menghapus produk
  Future<bool> deleteProduct(int id) async {
    _isProcessing = true;
    _sellerErrorMessage = null;
    notifyListeners();

    try {
      await _productService.deleteProduct(id);

      await fetchMyProducts();
      await fetchProducts();

      return true;
    } catch (e) {
      _sellerErrorMessage = e.toString();
      return false;
    } finally {
      _isProcessing = false;
      notifyListeners();
    }
  }

  // Mencari produk berdasarkan ID
  ProductModel? getProductById(int id) {
    try {
      return _products.firstWhere(
        (product) => product.id == id,
      );
    } catch (_) {
      return null;
    }
  }

  // Mencari produk seller berdasarkan ID
  ProductModel? getMyProductById(int id) {
    try {
      return _myProducts.firstWhere(
        (product) => product.id == id,
      );
    } catch (_) {
      return null;
    }
  }

  // Menghitung jumlah produk seller
  int get totalMyProducts => _myProducts.length;

  // Menghitung total stok produk seller
  int get totalMyStock {
    return _myProducts.fold(
      0,
      (total, product) => total + product.stock,
    );
  }

  // Menghitung jumlah produk yang stoknya habis
  int get outOfStockProducts {
    return _myProducts.where(
      (product) => product.stock <= 0,
    ).length;
  }

  // Membersihkan data produk
  void clearProducts() {
    _products = [];
    _myProducts = [];
    _errorMessage = null;
    _sellerErrorMessage = null;

    notifyListeners();
  }
}