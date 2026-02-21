import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();
  UserModel? _user;
  bool _isLoading = false;

  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _user != null;

  Future<bool> login(String phone, String password) async {
    _isLoading = true;
    notifyListeners();

    final result = await _authService.login(phone: phone, password: password);
    
    if (result['statusCode'] == 200) {
      _user = await _authService.getProfile();
      _isLoading = false;
      notifyListeners();
      return true;
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  Future<bool> register(String name, String phone, String password, String role, {String? location, double? latitude, double? longitude}) async {
    _isLoading = true;
    notifyListeners();

    final result = await _authService.register(
      name: name,
      phone: phone,
      password: password,
      role: role.toLowerCase(),
      location: location,
      latitude: latitude,
      longitude: longitude,
    );

    _isLoading = false;
    notifyListeners();
    return result['statusCode'] == 200;
  }

  Future<void> tryAutoLogin() async {
    _isLoading = true;
    notifyListeners();

    final user = await _authService.getProfile();
    if (user != null) {
      _user = user;
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> logout() async {
    await _authService.logout();
    _user = null;
    notifyListeners();
  }
}
