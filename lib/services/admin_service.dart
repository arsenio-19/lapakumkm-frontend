import '../config/api_config.dart';
import 'api_service.dart';

class AdminService {
  final ApiService _apiService;

  AdminService({ApiService? apiService})
      : _apiService = apiService ?? ApiService();

  // Mengambil statistik dashboard admin
  Future<Map<String, dynamic>> getDashboard() async {
    try {
      final response = await _apiService.get(
        '${ApiConfig.adminEndpoint}/dashboard',
      );

      if (response is! Map<String, dynamic> ||
          response['success'] != true) {
        throw Exception(
          response is Map
              ? response['message'] ?? 'Gagal mengambil dashboard.'
              : 'Format respons server tidak valid.',
        );
      }

      final data = response['data'];

      if (data is! Map) {
        throw Exception('Data dashboard tidak valid.');
      }

      return Map<String, dynamic>.from(data);
    } catch (e) {
      throw Exception('Gagal mengambil dashboard admin: $e');
    }
  }

  // Mengambil seluruh pengguna
  Future<List<Map<String, dynamic>>> getAllUsers() async {
    try {
      final response = await _apiService.get(
        '${ApiConfig.adminEndpoint}/users',
      );

      if (response is! Map<String, dynamic> ||
          response['success'] != true) {
        throw Exception(
          response is Map
              ? response['message'] ?? 'Gagal mengambil pengguna.'
              : 'Format respons server tidak valid.',
        );
      }

      final data = response['data'];

      if (data is! List) {
        throw Exception('Data pengguna tidak valid.');
      }

      return data
          .map((item) => Map<String, dynamic>.from(item))
          .toList();
    } catch (e) {
      throw Exception('Gagal mengambil pengguna: $e');
    }
  }

  // Mengambil detail pengguna
  Future<Map<String, dynamic>> getUserById(int id) async {
    try {
      final response = await _apiService.get(
        '${ApiConfig.adminEndpoint}/users/$id',
      );

      if (response is! Map<String, dynamic> ||
          response['success'] != true) {
        throw Exception(
          response is Map
              ? response['message'] ?? 'Pengguna tidak ditemukan.'
              : 'Format respons server tidak valid.',
        );
      }

      final data = response['data'];

      if (data is! Map) {
        throw Exception('Data pengguna tidak valid.');
      }

      return Map<String, dynamic>.from(data);
    } catch (e) {
      throw Exception('Gagal mengambil detail pengguna: $e');
    }
  }

  // Memperbarui data pengguna
  Future<Map<String, dynamic>> updateUser({
    required int id,
    required String name,
    required String email,
    String? phone,
    String? address,
  }) async {
    try {
      final response = await _apiService.put(
        '${ApiConfig.adminEndpoint}/users/$id',
        {
          'name': name,
          'email': email,
          'phone': phone,
          'address': address,
        },
      );

      if (response is! Map<String, dynamic> ||
          response['success'] != true) {
        throw Exception(
          response is Map
              ? response['message'] ?? 'Gagal memperbarui pengguna.'
              : 'Format respons server tidak valid.',
        );
      }

      final data = response['data'];

      if (data is! Map) {
        throw Exception('Data pengguna tidak valid.');
      }

      return Map<String, dynamic>.from(data);
    } catch (e) {
      throw Exception('Gagal memperbarui pengguna: $e');
    }
  }

  // Menghapus pengguna
  Future<void> deleteUser(int id) async {
    try {
      final response = await _apiService.delete(
        '${ApiConfig.adminEndpoint}/users/$id',
      );

      if (response is! Map<String, dynamic> ||
          response['success'] != true) {
        throw Exception(
          response is Map
              ? response['message'] ?? 'Gagal menghapus pengguna.'
              : 'Format respons server tidak valid.',
        );
      }
    } catch (e) {
      throw Exception('Gagal menghapus pengguna: $e');
    }
  }
}