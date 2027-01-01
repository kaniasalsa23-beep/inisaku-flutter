import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import '../services/storage_service.dart';

class AuthProvider extends ChangeNotifier {
  final StorageService _storage;

  UserModel? _currentUser;
  bool _isLoading = true;
  String? _errorMessage;

  bool _pinBiometricEnabled = false;
  bool _otpWaEnabled = true;
  bool _notificationsEnabled = true;

  AuthProvider(this._storage);

  UserModel? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  bool get pinBiometricEnabled => _pinBiometricEnabled;
  bool get otpWaEnabled => _otpWaEnabled;
  bool get notificationsEnabled => _notificationsEnabled;

  /// Normalizes Indonesian WhatsApp numbers into bare local digits (e.g. `81234565678`).
  static String normalizePhone(String raw) {
    var digits = raw.replaceAll(RegExp(r'\D'), '');
    if (digits.startsWith('62')) {
      digits = digits.substring(2);
    } else if (digits.startsWith('0')) {
      digits = digits.substring(1);
    }
    return digits;
  }

  /// Formats a phone number into masked display form: `+62 812-****-5678`.
  static String maskPhone(String raw) {
    final digits = normalizePhone(raw);
    if (digits.isEmpty) return '+62 ---';
    if (digits.length <= 4) return '+62 $digits';
    final prefix = digits.length >= 3 ? digits.substring(0, 3) : digits;
    final suffix = digits.length >= 4
        ? digits.substring(digits.length - 4)
        : digits;
    return '+62 $prefix-****-$suffix';
  }

  Future<void> loadSession() async {
    _isLoading = true;
    notifyListeners();

    await _storage.seedInitialDataIfNeeded();
    final users = await _storage.getUsers();
    final activeEmail = await _storage.getActiveUserEmail();

    _pinBiometricEnabled = await _storage.getPinBiometricEnabled();
    _otpWaEnabled = await _storage.getOtpWaEnabled();
    _notificationsEnabled = await _storage.getNotificationsEnabled();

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
    required String identifier,
    required String password,
  }) async {
    _errorMessage = null;
    final cleanInput = identifier.trim();
    final cleanEmail = cleanInput.toLowerCase();
    final normalizedPhone = normalizePhone(cleanInput);
    final isEmailInput = cleanInput.contains('@');

    await _storage.seedInitialDataIfNeeded();
    final users = await _storage.getUsers();

    final matched = users.where((u) {
      if (u.password != password) return false;
      if (isEmailInput) {
        return u.email.toLowerCase() == cleanEmail;
      }
      if (normalizedPhone.length < 8) return false;
      return normalizePhone(u.phone) == normalizedPhone;
    });

    if (matched.isEmpty) {
      _errorMessage = 'Email/Nomor WhatsApp atau kata sandi tidak sesuai.';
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
    String phone = '',
    bool autoSignIn = true,
  }) async {
    _errorMessage = null;
    final cleanName = name.trim();
    final cleanEmail = email.trim().toLowerCase();
    final cleanPhone = normalizePhone(phone);
    final users = await _storage.getUsers();

    final emailExists = users.any((u) => u.email.toLowerCase() == cleanEmail);
    if (emailExists) {
      _errorMessage = 'Email sudah terdaftar. Silakan masuk.';
      notifyListeners();
      return false;
    }

    if (cleanPhone.isNotEmpty) {
      final phoneExists = users.any(
        (u) => normalizePhone(u.phone) == cleanPhone,
      );
      if (phoneExists) {
        _errorMessage = 'Nomor WhatsApp sudah terdaftar. Silakan masuk.';
        notifyListeners();
        return false;
      }
    }

    final newUser = UserModel(
      name: cleanName,
      email: cleanEmail,
      password: password,
      phone: cleanPhone,
    );
    final updated = [...users, newUser];
    await _storage.saveUsers(updated);
    if (autoSignIn) {
      await _storage.setActiveUserEmail(newUser.email);
      _currentUser = newUser;
      notifyListeners();
    }
    return true;
  }

  Future<void> activateUserByEmailOrPhone({
    String? email,
    String? phone,
  }) async {
    final users = await _storage.getUsers();
    UserModel? target;
    if (email != null && email.trim().isNotEmpty) {
      final cleanEmail = email.trim().toLowerCase();
      final matched = users.where((u) => u.email.toLowerCase() == cleanEmail);
      if (matched.isNotEmpty) target = matched.first;
    } else if (phone != null && phone.trim().isNotEmpty) {
      final cleanPhone = normalizePhone(phone);
      final matched = users.where((u) => normalizePhone(u.phone) == cleanPhone);
      if (matched.isNotEmpty) target = matched.first;
    }
    if (target == null) return;
    _currentUser = target;
    _errorMessage = null;
    await _storage.setActiveUserEmail(target.email);
    notifyListeners();
  }

  Future<UserModel?> findUserByPhone(String rawPhone) async {
    final target = normalizePhone(rawPhone);
    if (target.length < 8) return null;
    await _storage.seedInitialDataIfNeeded();
    final users = await _storage.getUsers();
    final matched = users.where((u) => normalizePhone(u.phone) == target);
    return matched.isEmpty ? null : matched.first;
  }

  Future<bool> resetPasswordByPhone({
    required String rawPhone,
    required String newPassword,
    bool autoSignIn = true,
  }) async {
    _errorMessage = null;
    final target = normalizePhone(rawPhone);
    await _storage.seedInitialDataIfNeeded();
    final users = await _storage.getUsers();

    final idx = users.indexWhere((u) => normalizePhone(u.phone) == target);
    if (idx == -1) {
      _errorMessage = 'Nomor WhatsApp tidak ditemukan.';
      notifyListeners();
      return false;
    }

    final updatedUser = users[idx].copyWith(password: newPassword);
    final updatedList = [...users];
    updatedList[idx] = updatedUser;
    await _storage.saveUsers(updatedList);

    if (autoSignIn) {
      _currentUser = updatedUser;
      await _storage.setActiveUserEmail(updatedUser.email);
      notifyListeners();
    }
    return true;
  }

  /// Notifies listeners explicitly. Used after a dialog that mutated the
  /// session with `notify: false` has fully closed.
  void refreshSession() {
    notifyListeners();
  }

  /// When [notify] is false, state is updated and persisted but listeners are
  /// not notified, so callers inside dialogs can close first and call
  /// [refreshSession] afterwards (avoids rebuilding the tree under a closing
  /// dialog while the keyboard/viewport is changing).
  Future<bool> updateProfile({
    required String name,
    required String email,
    required String phone,
    bool notify = true,
  }) async {
    final active = _currentUser;
    if (active == null) return false;

    final cleanName = name.trim();
    final cleanEmail = email.trim().toLowerCase();
    final cleanPhone = normalizePhone(phone);
    final users = await _storage.getUsers();

    final emailTakenByOther = users.any(
      (u) =>
          u.email.toLowerCase() == cleanEmail &&
          u.email.toLowerCase() != active.email.toLowerCase(),
    );
    if (emailTakenByOther) {
      _errorMessage = 'Email sudah digunakan akun lain.';
      if (notify) notifyListeners();
      return false;
    }

    if (cleanPhone.isNotEmpty) {
      final phoneTakenByOther = users.any(
        (u) =>
            normalizePhone(u.phone) == cleanPhone &&
            u.email.toLowerCase() != active.email.toLowerCase(),
      );
      if (phoneTakenByOther) {
        _errorMessage = 'Nomor WhatsApp sudah digunakan akun lain.';
        if (notify) notifyListeners();
        return false;
      }
    }

    final idx = users.indexWhere(
      (u) => u.email.toLowerCase() == active.email.toLowerCase(),
    );
    // Base on the persisted record so the stored password is never reverted.
    final base = idx != -1 ? users[idx] : active;
    final updatedUser = base.copyWith(
      name: cleanName,
      email: cleanEmail,
      phone: cleanPhone,
    );
    final updatedList = [...users];
    if (idx != -1) {
      updatedList[idx] = updatedUser;
    } else {
      updatedList.add(updatedUser);
    }
    await _storage.saveUsers(updatedList);
    _currentUser = updatedUser;
    await _storage.setActiveUserEmail(updatedUser.email);
    _errorMessage = null;
    if (notify) notifyListeners();
    return true;
  }

  /// Changes the active user's password and persists it to storage so it is
  /// used for every subsequent login (including after logout/app restart).
  ///
  /// See [updateProfile] for the meaning of [notify].
  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
    bool notify = true,
  }) async {
    final active = _currentUser;
    if (active == null) return false;

    final users = await _storage.getUsers();
    final idx = users.indexWhere(
      (u) => u.email.toLowerCase() == active.email.toLowerCase(),
    );
    if (idx == -1) {
      _errorMessage = 'Akun tidak ditemukan. Silakan masuk ulang.';
      if (notify) notifyListeners();
      return false;
    }

    // Validate against the persisted password (source of truth).
    if (users[idx].password != currentPassword) {
      _errorMessage = 'Kata sandi saat ini tidak sesuai.';
      if (notify) notifyListeners();
      return false;
    }
    if (currentPassword == newPassword) {
      _errorMessage = 'Sandi baru harus berbeda dari sandi saat ini.';
      if (notify) notifyListeners();
      return false;
    }

    final updatedUser = users[idx].copyWith(password: newPassword);
    final updatedList = [...users];
    updatedList[idx] = updatedUser;
    await _storage.saveUsers(updatedList);

    _currentUser = updatedUser;
    _errorMessage = null;
    if (notify) notifyListeners();
    return true;
  }

  Future<void> setPinBiometricEnabled(bool value) async {
    _pinBiometricEnabled = value;
    await _storage.setPinBiometricEnabled(value);
    notifyListeners();
  }

  Future<void> setOtpWaEnabled(bool value) async {
    _otpWaEnabled = value;
    await _storage.setOtpWaEnabled(value);
    notifyListeners();
  }

  Future<void> setNotificationsEnabled(bool value) async {
    _notificationsEnabled = value;
    await _storage.setNotificationsEnabled(value);
    notifyListeners();
  }

  Future<void> logout() async {
    _currentUser = null;
    _errorMessage = null;
    await _storage.setActiveUserEmail(null);
    notifyListeners();
  }
}
