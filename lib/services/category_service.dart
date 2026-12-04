import '../config/api_config.dart';
import '../models/category_model.dart';
import 'api_service.dart';

class CategoryService {
  final ApiService _apiService;

  CategoryService({ApiService? apiService})
      : _apiService = apiService ?? ApiService();

  // Mengambil seluruh kategori
  Future<List<CategoryModel>> getCategories() async {
    try {
      final response = await _apiService.get(
        ApiConfig.categoryEndpoint,
      );

      if (response is! Map<String, dynamic> ||
          response['success'] != true) {
        throw Exception(
          response is Map
              ? response['message'] ?? 'Gagal mengambil kategori.'
              : 'Format respons server tidak valid.',
        );
      }

      final data = response['data'];

      if (data is! List) {
        throw Exception('Data kategori tidak valid.');
      }

      return data
          .map(
            (item) => CategoryModel.fromJson(
              Map<String, dynamic>.from(item),
            ),
          )
          .toList();
    } catch (e) {
      throw Exception('Gagal mengambil kategori: $e');
    }
  }

  // Mengambil kategori berdasarkan ID
  Future<CategoryModel> getCategoryById(int id) async {
    try {
      final response = await _apiService.get(
        '${ApiConfig.categoryEndpoint}/$id',
      );

      if (response is! Map<String, dynamic> ||
          response['success'] != true) {
        throw Exception('Kategori tidak ditemukan.');
      }

      final data = response['data'];

      if (data is! Map) {
        throw Exception('Data kategori tidak valid.');
      }

      return CategoryModel.fromJson(
        Map<String, dynamic>.from(data),
      );
    } catch (e) {
      throw Exception('Gagal mengambil detail kategori: $e');
    }
  }

  // Menambahkan kategori
  Future<CategoryModel> createCategory({
    required String name,
    String? description,
  }) async {
    try {
      final response = await _apiService.post(
        ApiConfig.categoryEndpoint,
        {
          'name': name,
          'description': description,
        },
      );

      return _extractCategory(response);
    } catch (e) {
      throw Exception('Gagal menambahkan kategori: $e');
    }
  }

  // Memperbarui kategori
  Future<CategoryModel> updateCategory({
    required int id,
    required String name,
    String? description,
  }) async {
    try {
      final response = await _apiService.put(
        '${ApiConfig.categoryEndpoint}/$id',
        {
          'name': name,
          'description': description,
        },
      );

      return _extractCategory(response);
    } catch (e) {
      throw Exception('Gagal memperbarui kategori: $e');
    }
  }

  // Menghapus kategori
  Future<void> deleteCategory(int id) async {
    try {
      final response = await _apiService.delete(
        '${ApiConfig.categoryEndpoint}/$id',
      );

      if (response is! Map<String, dynamic> ||
          response['success'] != true) {
        throw Exception(
          response is Map
              ? response['message'] ?? 'Gagal menghapus kategori.'
              : 'Format respons server tidak valid.',
        );
      }
    } catch (e) {
      throw Exception('Gagal menghapus kategori: $e');
    }
  }

  // Membaca kategori dari respons tambah/edit
  CategoryModel _extractCategory(dynamic response) {
    if (response is! Map<String, dynamic> ||
        response['success'] != true) {
      throw Exception(
        response is Map
            ? response['message'] ?? 'Operasi kategori gagal.'
            : 'Format respons server tidak valid.',
      );
    }

    final data = response['data'];

    final categoryData =
        data is Map && data['category'] is Map
            ? data['category']
            : data;

    if (categoryData is! Map) {
      throw Exception('Data kategori tidak valid.');
    }

    return CategoryModel.fromJson(
      Map<String, dynamic>.from(categoryData),
    );
  }
}