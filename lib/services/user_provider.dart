import 'package:flutter/material.dart';
import '../models/user_model.dart';
import 'auth_service.dart';

class UserProvider with ChangeNotifier {
  UserModel? _user;
  final AuthService _authService = AuthService();
  bool _isLoading = false;

  UserModel? get user => _user;
  bool get isLoading => _isLoading;

  // Load user data
  Future<void> loadUserData(String uid) async {
    _isLoading = true;
    notifyListeners();

    _user = await _authService.getUserData(uid);

    _isLoading = false;
    notifyListeners();
  }

  // Clear user data on logout
  void clearUser() {
    _user = null;
    notifyListeners();
  }

  // Update user data
  void setUser(UserModel user) {
    _user = user;
    notifyListeners();
  }
}

