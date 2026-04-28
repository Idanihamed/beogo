import 'package:flutter/material.dart';
import '../../models/user_model.dart';
import '../../models/account_model.dart';
import '../core/services/api_service.dart';
import '../core/services/storage_service.dart';
import 'package:dio/dio.dart';

enum AuthState { unknown, authenticated, unauthenticated }

class AuthProvider extends ChangeNotifier {
  final ApiService _api;
  AuthState _state = AuthState.unknown;
  UserModel? _user;
  AccountModel? _account;
  bool _isLoading = false;
  String? _error;
  int _failedAttempts = 0;

  AuthProvider(this._api);

  AuthState get state => _state;
  UserModel? get user => _user;
  UserModel? get currentUser => _user;
  AccountModel? get account => _account;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _state == AuthState.authenticated;
  int get failedAttempts => _failedAttempts;

  Future<void> initialize(StorageService storage) async {
    print('>>> AuthProvider initialization started');
    final token = storage.getAuthToken();
    if (token == null) {
      print('>>> AuthProvider: No token found. State: unauthenticated');
      _state = AuthState.unauthenticated;
      notifyListeners();
      return;
    }

    try {
      print('>>> AuthProvider: Fetching profile...');
      final response = await _api.get('/auth/profile');
      if (response.statusCode == 200) {
        final userData = response.data['user'];
        _user = UserModel.fromJson(userData);
        _account = userData['account'] != null ? AccountModel.fromJson(userData['account']) : null;
        _state = AuthState.authenticated;
        print('>>> AuthProvider: Profile loaded successfully. User: ${_user?.firstName}');
      } else {
        print('>>> AuthProvider: Profile fetch returned status ${response.statusCode}. Logging out.');
        await logout(storage);
      }
    } on DioException catch (e) {
      print('>>> AuthProvider: DioException during initialization: ${e.message}');
      if (e.response?.statusCode == 401) {
        print('>>> AuthProvider: Unauthorized (401). Clearing session.');
        await logout(storage);
      } else {
        // Network error probably. Don't force logout yet to avoid annoying redirects if server is down
        print('>>> AuthProvider: Network error or server unreachable. Keeping state as unknown/unauthenticated.');
        _state = AuthState.unauthenticated; // We still go to login but at least we know why
        _error = "Impossible de se connecter au serveur. Vérifiez votre connexion.";
      }
    } catch (e) {
      print('>>> AuthProvider: Unexpected error during initialization: $e');
      _state = AuthState.unauthenticated;
    }
    notifyListeners();
  }

  Future<bool> login({
    required String emailOrPhone,
    required String password,
    required StorageService storage,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final isEmail = emailOrPhone.contains('@');
      final response = await _api.post('/auth/login', data: {
        if (isEmail) 'email': emailOrPhone else 'phone': emailOrPhone,
        'password': password,
      });

      if (response.statusCode == 200) {
        final userData = response.data['user'];
        final token = response.data['token'];

        _user = UserModel.fromJson(userData);
        _state = AuthState.authenticated;
        _failedAttempts = 0;

        await storage.saveAuthToken(token);
        await storage.saveUserId(_user!.id);
        
        // Re-fetch profile to get account details
        await initialize(storage);
        
        _isLoading = false;
        notifyListeners();
        return true;
      }
    } on DioException catch (e) {
      _failedAttempts++;
      _error = e.response?.data['error'] ?? 'Connexion échouée';
    } catch (e) {
      _error = 'Une erreur inattendue est survenue';
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  Future<bool> register({
    required String firstName,
    required String lastName,
    required String email,
    required String phone,
    required String password,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _api.post('/auth/register', data: {
        'firstName': firstName,
        'lastName': lastName,
        'email': email,
        'phone': phone,
        'password': password,
      });

      if (response.statusCode == 201) {
        _isLoading = false;
        notifyListeners();
        return true; // Proceed to OTP verification or automatic login
      }
    } on DioException catch (e) {
      _error = e.response?.data['error'] ?? 'Inscription échouée';
    } catch (e) {
      _error = 'Une erreur inattendue est survenue';
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  Future<bool> verifyOtp(String otp, StorageService storage) async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(seconds: 1)); // Mocked as OTP backend is usually complex

    if (otp == '123456' || otp.length == 6) {
      _isLoading = false;
      notifyListeners();
      return true;
    }

    _error = 'Code OTP invalide';
    _isLoading = false;
    notifyListeners();
    return false;
  }

  Future<bool> completeRegistration(StorageService storage) async {
    // Current register flow expects immediate authentication after OTP/Completion
    // This is handled by a separate login usually or returning token in register
    _state = AuthState.authenticated;
    notifyListeners();
    return true;
  }

  Future<bool> verifyPin(String pin, StorageService storage) async {
    final savedPin = storage.getPin();
    if (savedPin == null) return true;
    return savedPin == pin;
  }

  Future<void> logout([StorageService? storage]) async {
    if (storage != null) await storage.clearAuth();
    _user = null;
    _account = null;
    _state = AuthState.unauthenticated;
    _failedAttempts = 0;
    notifyListeners();
  }

  void updateUser(UserModel user) {
    _user = user;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
