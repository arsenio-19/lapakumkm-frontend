import 'dart:typed_data';

import '../config/api_config.dart';
import '../models/product_model.dart';
import 'api_service.dart';

class ProductService {
  final ApiService _apiService;

  ProductService({ApiService? apiService})
      : _apiService = apiService ?? ApiService();

  // Mengambil seluruh produk
  Future<List<ProductModel>> getProducts() async {
    try {
      final response = await _apiService.get(
        ApiConfig.productEndpoint,
      );

      if (response is! Map<String, dynamic>) {
        throw Exception('Format respons server tidak valid.');
      }

      if (response['success'] != true) {
        throw Exception(
          response['message'] ?? 'Gagal mengambil produk.',
        );
      }

      final data = response['data'];

      if (data is! List) {
        throw Exception('Data produk tidak valid.');
      }

      return data
          .map(
            (item) => ProductModel.fromJson(
              Map<String, dynamic>.from(item),
            ),
          )
          .toList();
    } catch (e) {
      throw Exception('Gagal mengambil produk: $e');
    }
  }

  // Mengambil produk berdasarkan ID
  Future<ProductModel> getProductById(int id) async {
    try {
      final response = await _apiService.get(
        '${ApiConfig.productEndpoint}/$id',
      );

      if (response is! Map<String, dynamic> ||
          response['success'] != true) {
        throw Exception('Produk tidak ditemukan.');
      }

      final data = response['data'];

      if (data is! Map) {
        throw Exception('Data produk tidak valid.');
      }

      return ProductModel.fromJson(
        Map<String, dynamic>.from(data),
      );
    } catch (e) {
      throw Exception('Gagal mengambil detail produk: $e');
    }
  }

  // Mengambil produk milik seller yang sedang login
  Future<List<ProductModel>> getMyProducts() async {
    try {
      final response = await _apiService.get(
        '${ApiConfig.productEndpoint}/mine',
      );

      if (response is! Map<String, dynamic>) {
        throw Exception('Format respons server tidak valid.');
      }

      if (response['success'] != true) {
        throw Exception(
          response['message'] ??
              'Gagal mengambil produk milik sendiri.',
        );
      }

      final data = response['data'];

      if (data is! List) {
        throw Exception('Data produk seller tidak valid.');
      }

      return data
          .map(
            (item) => ProductModel.fromJson(
              Map<String, dynamic>.from(item),
            ),
          )
          .toList();
    } catch (e) {
      throw Exception('Gagal mengambil produk seller: $e');
    }
  }

  // Menambahkan produk baru
  Future<ProductModel> createProduct({
    required int categoryId,
    required String name,
    required String description,
    required double price,
    required int stock,
    String? imagePath,
    Uint8List? imageBytes,
    String? imageName,
  }) async {
    try {
      final response = await _apiService.postMultipart(
        ApiConfig.productEndpoint,
        fields: {
          'category_id': categoryId.toString(),
          'name': name,
          'description': description,
          'price': price.toString(),
          'stock': stock.toString(),
        },
        filePath: imagePath,
        fileBytes: imageBytes,
        fileName: imageName,
        fileFieldName: 'image',
      );

      return _extractProduct(response);
    } catch (e) {
      throw Exception('Gagal menambahkan produk: $e');
    }
  }

  // Memperbarui produk
  Future<ProductModel> updateProduct({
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
    try {
      final response = await _apiService.putMultipart(
        '${ApiConfig.productEndpoint}/$id',
        fields: {
          'category_id': categoryId.toString(),
          'name': name,
          'description': description,
          'price': price.toString(),
          'stock': stock.toString(),
        },
        filePath: imagePath,
        fileBytes: imageBytes,
        fileName: imageName,
        fileFieldName: 'image',
      );

      return _extractProduct(response);
    } catch (e) {
      throw Exception('Gagal memperbarui produk: $e');
    }
  }

  // Menghapus produk
  Future<void> deleteProduct(int id) async {
    try {
      final response = await _apiService.delete(
        '${ApiConfig.productEndpoint}/$id',
      );

      if (response is! Map<String, dynamic> ||
          response['success'] != true) {
        throw Exception(
          response is Map
              ? response['message'] ?? 'Gagal menghapus produk.'
              : 'Respons server tidak valid.',
        );
      }
    } catch (e) {
      throw Exception('Gagal menghapus produk: $e');
    }
  }

  // Membaca data produk dari respons tambah/edit
  ProductModel _extractProduct(dynamic response) {
    if (response is! Map<String, dynamic> ||
        response['success'] != true) {
      throw Exception(
        response is Map
            ? response['message'] ?? 'Operasi produk gagal.'
            : 'Format respons server tidak valid.',
      );
    }

    final data = response['data'];

    final productData = data is Map && data['product'] is Map
        ? data['product']
        : data;

    if (productData is! Map) {
      throw Exception('Data produk tidak valid.');
    }

    return ProductModel.fromJson(
      Map<String, dynamic>.from(productData),
    );
  }
}