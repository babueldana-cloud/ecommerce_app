import 'package:flutter/material.dart';

import '../services/api_service.dart';
import '../services/storage_service.dart';

class AuthProvider with ChangeNotifier {
  final ApiService _apiService;
  final StorageService _storageService;

  bool _isLoading = false;
  String? _errorMessage;
  String? _token;

  AuthProvider({
    required ApiService apiService,
    required StorageService storageService,
  })  : _apiService = apiService,
        _storageService = storageService;

  bool get isLoading => _isLoading;

  String? get errorMessage => _errorMessage;

  String? get token => _token;

  bool get isAuthenticated {
    return _token != null && _token!.isNotEmpty;
  }

  Future<bool> checkAuthStatus() async {
    _isLoading = true;
    _errorMessage = null;

    notifyListeners();

    try {
      _token = await _storageService.getToken();

      return isAuthenticated;
    } catch (e) {
      _token = null;
      _errorMessage = e.toString().replaceFirst(
        'Exception: ',
        '',
      );

      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> login(
    String username,
    String password,
  ) async {
    _isLoading = true;
    _errorMessage = null;

    notifyListeners();

    try {
      final token = await _apiService.login(
        username,
        password,
      );

      _token = token;

      await _storageService.saveToken(token);

      return true;
    } catch (e) {
      _token = null;

      _errorMessage = e.toString().replaceFirst(
        'Exception: ',
        '',
      );

      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    _isLoading = true;

    notifyListeners();

    await _storageService.removeToken();

    _token = null;
    _errorMessage = null;

    _isLoading = false;

    notifyListeners();
  }
}