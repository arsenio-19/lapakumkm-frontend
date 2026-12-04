import 'package:shared_preferences/shared_preferences.dart';

import 'api_service.dart';
import '../config/api_config.dart';

class AuthService {
  final ApiService _apiService;

  AuthService({ApiService? apiService})
      : _apiService = apiService ?? ApiService();

  // REGISTER
  Future<dynamic> register({
    required String name,
    required String email,
    required String password,
    String role = 'buyer',
  }) async {
    return await _apiService.post(
      '${ApiConfig.authEndpoint}/register',
      {
        'name': name,
        'email': email,
        'password': password,
        'role': role,
      },
    );
  }

  // LOGIN
  Future<dynamic> login({
    required String email,
    required String password,
  }) async {
    final response = await _apiService.post(
      '${ApiConfig.authEndpoint}/login',
      {
        'email': email,
        'password': password,
      },
    );

    if (response is Map) {
      final data = response['data'];
      final token = response['token'] ??
          (data is Map ? data['token'] : null);

      if (token != null && token.toString().isNotEmpty) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('auth_token', token.toString());
      }
    }

    return response;
  }

  // GET PROFILE
  Future<dynamic> getProfile() async {
    return await _apiService.get(
      '${ApiConfig.authEndpoint}/me',
    );
  }

  // UPDATE PROFILE
  Future<dynamic> updateProfile({
    required String name,
    required String phone,
    required String address,
  }) async {
    return await _apiService.put(
      '${ApiConfig.authEndpoint}/me',
      {
        'name': name,
        'phone': phone,
        'address': address,
      },
    );
  }

  // ACTIVATE ROLE
  Future<dynamic> activateRole({
    required String role,
  }) async {
    return await _apiService.post(
      '${ApiConfig.authEndpoint}/activate-role',
      {
        'role': role,
      },
    );
  }

  // GET ACTIVE MODE
  Future<String?> getActiveMode() async {
    final prefs = await SharedPreferences.getInstance();

    return prefs.getString('active_mode');
  }

  // SET ACTIVE MODE
  Future<void> setActiveMode(String mode) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString('active_mode', mode);
  }

  // LOGOUT
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove('auth_token');
    await prefs.remove('active_mode');
  }

  // CHECK LOGIN STATUS
  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');

    return token != null && token.isNotEmpty;
  }
}