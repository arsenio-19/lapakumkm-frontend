import 'package:flutter/material.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService;

  AuthProvider({AuthService? authService})
      : _authService = authService ?? AuthService();

  bool _isLoading = false;
  bool _isAuthenticated = false;
  String? _errorMessage;
  dynamic _user;

  String? _activeMode;
  List<String> _roles = [];

  bool get isLoading => _isLoading;
  bool get isAuthenticated => _isAuthenticated;
  String? get errorMessage => _errorMessage;
  dynamic get user => _user;

  String? get activeMode => _activeMode;
  List<String> get roles => List.unmodifiable(_roles);

  bool get hasBuyerRole => _roles.contains('buyer');
  bool get hasSellerRole => _roles.contains('seller');
  bool get hasBothRoles => hasBuyerRole && hasSellerRole;

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  // LOGIN
  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    _errorMessage = null;

    try {
      final response = await _authService.login(
        email: email,
        password: password,
      );

      if (response is! Map || response['success'] != true) {
        throw Exception(
          response is Map
              ? response['message'] ?? 'Login gagal.'
              : 'Respons server tidak valid.',
        );
      }

      _isAuthenticated = await _authService.isLoggedIn();

      if (!_isAuthenticated) {
        throw Exception('Token login tidak ditemukan.');
      }

      await getProfile();

      if (_user == null) {
        throw Exception('Gagal mengambil data profil.');
      }

      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isAuthenticated = false;
      _user = null;
      _roles = [];
      _activeMode = null;

      return false;
    } finally {
      _setLoading(false);
    }
  }

  // REGISTER
  Future<bool> register({
    required String name,
    required String email,
    required String password,
    String role = 'buyer',
  }) async {
    _setLoading(true);
    _errorMessage = null;

    try {
      if (!['buyer', 'seller'].contains(role)) {
        throw Exception('Role registrasi tidak valid.');
      }

      final response = await _authService.register(
        name: name,
        email: email,
        password: password,
        role: role,
      );

      if (response is! Map || response['success'] != true) {
        throw Exception(
          response is Map
              ? response['message'] ?? 'Registrasi gagal.'
              : 'Respons server tidak valid.',
        );
      }

      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // GET PROFILE
  Future<void> getProfile() async {
    try {
      final response = await _authService.getProfile();

      if (response is! Map || response['success'] != true) {
        throw Exception(
          response is Map
              ? response['message'] ?? 'Gagal mengambil profil.'
              : 'Respons server tidak valid.',
        );
      }

      _user = response;

      final data = response['data'];

      if (data is Map) {
        final roleData = data['roles'];

        if (roleData is List) {
          _roles = roleData
              .map((role) => role.toString())
              .toList();
        } else {
          final singleRole = data['role'];

          _roles = singleRole != null
              ? [singleRole.toString()]
              : [];
        }
      }

      // AMBIL MODE YANG TERSIMPAN
      final savedMode = await _authService.getActiveMode();

      // PERTAHANKAN MODE SEBELUMNYA JIKA MASIH DIMILIKI
      if (savedMode != null && _roles.contains(savedMode)) {
        _activeMode = savedMode;
      } else if (_roles.contains('buyer')) {
        _activeMode = 'buyer';
        await _authService.setActiveMode('buyer');
      } else if (_roles.contains('seller')) {
        _activeMode = 'seller';
        await _authService.setActiveMode('seller');
      } else if (_roles.contains('admin')) {
        _activeMode = 'admin';
        await _authService.setActiveMode('admin');
      } else {
        _activeMode = null;
      }

      _errorMessage = null;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

 // ACTIVATE ROLE
Future<bool> activateRole({
  required String role,
}) async {
  _setLoading(true);
  _errorMessage = null;

  try {
    if (!['buyer', 'seller'].contains(role)) {
      throw Exception('Role yang dipilih tidak valid.');
    }

    if (_roles.contains(role)) {
      return true;
    }

    final response = await _authService.activateRole(
      role: role,
    );

    if (response is! Map || response['success'] != true) {
      throw Exception(
        response is Map
            ? response['message'] ?? 'Gagal mengaktifkan role.'
            : 'Respons server tidak valid.',
      );
    }

    await getProfile();

    if (!_roles.contains(role)) {
      throw Exception('Role belum berhasil ditambahkan.');
    }

    return true;
  } catch (e) {
    _errorMessage = e.toString();
    return false;
  } finally {
    _setLoading(false);
  }
}

  // CHANGE ACTIVE MODE
  Future<bool> setActiveMode(String mode) async {
    if (!_roles.contains(mode)) {
      _errorMessage = 'Kamu tidak memiliki akses ke mode tersebut.';
      notifyListeners();
      return false;
    }

    try {
      await _authService.setActiveMode(mode);

      _activeMode = mode;
      _errorMessage = null;

      notifyListeners();

      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  // UPDATE PROFILE
  Future<bool> updateProfile({
    required String name,
    required String phone,
    required String address,
  }) async {
    _setLoading(true);
    _errorMessage = null;

    try {
      final response = await _authService.updateProfile(
        name: name,
        phone: phone,
        address: address,
      );

      if (response is! Map || response['success'] != true) {
        throw Exception(
          response is Map
              ? response['message'] ?? 'Gagal memperbarui profil.'
              : 'Respons server tidak valid.',
        );
      }

      await getProfile();

      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // CHECK AUTH
  Future<void> checkAuth() async {
    try {
      _isAuthenticated = await _authService.isLoggedIn();

      if (_isAuthenticated) {
        await getProfile();

        if (_user == null) {
          _isAuthenticated = false;
        }
      }
    } catch (e) {
      _errorMessage = e.toString();
      _isAuthenticated = false;
    }

    notifyListeners();
  }

  // LOGOUT
  Future<void> logout() async {
    await _authService.logout();

    _isAuthenticated = false;
    _user = null;
    _roles = [];
    _activeMode = null;
    _errorMessage = null;

    notifyListeners();
  }
}