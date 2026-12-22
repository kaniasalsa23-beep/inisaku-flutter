import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import '../services/storage_service.dart';

class AuthProvider extends ChangeNotifier {
  final StorageService _storage;

  UserModel? _currentUser;
  bool _isLoading = true;
  String? _errorMessage;

  AuthProvider(this._storage);

  UserModel? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadSession() async {
    _isLoading = true;
    notifyListeners();

    await _storage.seedInitialDataIfNeeded();
    final users = await _storage.getUsers();
    final activeEmail = await _storage.getActiveUserEmail();

    if (activeEmail != null && activeEmail.isNotEmpty) {
      final matched = users.where(
        (u) => u.email.toLowerCase() == activeEmail.toLowerCase(),
      );
      if (matched.isNotEmpty) {
        _currentUser = matched.first;
      }
    }

    _isLoading = false;
    notifyListeners();
  }

  void clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      notifyListeners();
    }
  }

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _errorMessage = null;
    final cleanEmail = email.trim().toLowerCase();
    await _storage.seedInitialDataIfNeeded();
    final users = await _storage.getUsers();

    final matched = users.where(
      (u) => u.email.toLowerCase() == cleanEmail && u.password == password,
    );

    if (matched.isEmpty) {
      _errorMessage = 'Email atau password tidak sesuai.';
      notifyListeners();
      return false;
    }

    _currentUser = matched.first;
    await _storage.setActiveUserEmail(_currentUser!.email);
    notifyListeners();
    return true;
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
  }) async {
    _errorMessage = null;
    final cleanName = name.trim();
    final cleanEmail = email.trim().toLowerCase();
    final users = await _storage.getUsers();

    final exists = users.any((u) => u.email.toLowerCase() == cleanEmail);
    if (exists) {
      _errorMessage = 'Email sudah terdaftar. Silakan masuk.';
      notifyListeners();
      return false;
    }

    final newUser = UserModel(
      name: cleanName,
      email: cleanEmail,
      password: password,
    );
    final updated = [...users, newUser];
    await _storage.saveUsers(updated);
    await _storage.setActiveUserEmail(newUser.email);
    _currentUser = newUser;
    notifyListeners();
    return true;
  }

  Future<void> logout() async {
    _currentUser = null;
    _errorMessage = null;
    await _storage.setActiveUserEmail(null);
    notifyListeners();
  }
}
