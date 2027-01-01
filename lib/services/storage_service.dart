import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/currency_rate_model.dart';
import '../models/savings_goal_model.dart';
import '../models/transaction_model.dart';
import '../models/user_model.dart';
import '../utils/dummy_data_fixture.dart';

class StorageService {
  static const String defaultUserName = 'Kania Salsabila';
  static const String defaultUserEmail = 'kania@inisaku.id';
  static const String defaultUserPassword = 'password123';
  static const String defaultUserPhone = '81234565678';

  static const String _keyThemeDark = 'inisaku_theme_dark';
  static const String _keyUsers = 'inisaku_users';
  static const String _keyActiveEmail = 'inisaku_active_email';
  static const String _keyCurrencyCache = 'inisaku_currency_cache';
  static const String _keyPinBiometric = 'inisaku_pin_biometric';
  static const String _keyOtpWa = 'inisaku_otp_wa';
  static const String _keyNotifications = 'inisaku_notifications';

  static String _txKey(String email) => 'inisaku_tx_${email.toLowerCase()}';
  static String _goalsKey(String email) => 'inisaku_goals_${email.toLowerCase()}';
  static String _savingsHistKey(String email) =>
      'inisaku_savings_hist_${email.toLowerCase()}';

  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  /// Seeds the initial prepared account and its starting financial records
  /// only when no data has been persisted for them yet.
  Future<void> seedInitialDataIfNeeded() async {
    final prefs = await _prefs;
    final rawUsers = prefs.getString(_keyUsers);

    if (rawUsers == null || rawUsers.isEmpty) {
      final initialUsers = [
        const UserModel(
          name: defaultUserName,
          email: defaultUserEmail,
          password: defaultUserPassword,
          phone: defaultUserPhone,
        ),
      ];
      await prefs.setString(
        _keyUsers,
        jsonEncode(initialUsers.map((u) => u.toJson()).toList()),
      );
      await seedInitialFinanceDataIfMissing(defaultUserEmail);
      return;
    }

    final list = jsonDecode(rawUsers) as List<dynamic>;
    bool updatedUsers = false;
    final parsedUsers = list.map((e) {
      final user = UserModel.fromJson(e as Map<String, dynamic>);
      if (user.email.toLowerCase() == defaultUserEmail.toLowerCase() &&
          user.phone.trim().isEmpty) {
        updatedUsers = true;
        return user.copyWith(phone: defaultUserPhone);
      }
      return user;
    }).toList();

    if (updatedUsers) {
      await saveUsers(parsedUsers);
    }

    final hasDefaultUser = parsedUsers.any(
      (user) => user.email.toLowerCase() == defaultUserEmail.toLowerCase(),
    );
    if (hasDefaultUser) {
      await seedInitialFinanceDataIfMissing(defaultUserEmail);
    }
  }

  Future<void> seedInitialFinanceDataIfMissing(String email) async {
    final prefs = await _prefs;
    final lowerEmail = email.toLowerCase();
    final txMissing = !prefs.containsKey(_txKey(lowerEmail));
    final goalsMissing = !prefs.containsKey(_goalsKey(lowerEmail));
    final histMissing = !prefs.containsKey(_savingsHistKey(lowerEmail));

    if (!txMissing && !goalsMissing && !histMissing) return;

    final bundle = DummyDataFixture.build();
    if (txMissing) {
      await saveTransactions(lowerEmail, bundle.transactions);
    }
    if (goalsMissing) {
      await saveSavingsGoals(lowerEmail, bundle.goals);
    }
    if (histMissing) {
      await saveSavingsHistory(lowerEmail, bundle.savingsHistory);
    }
  }

  // Theme
  Future<bool> getIsDarkMode() async {
    final prefs = await _prefs;
    return prefs.getBool(_keyThemeDark) ?? true;
  }

  Future<void> setIsDarkMode(bool isDark) async {
    final prefs = await _prefs;
    await prefs.setBool(_keyThemeDark, isDark);
  }

  // Profile Preferences
  Future<bool> getPinBiometricEnabled() async {
    final prefs = await _prefs;
    return prefs.getBool(_keyPinBiometric) ?? false;
  }

  Future<void> setPinBiometricEnabled(bool value) async {
    final prefs = await _prefs;
    await prefs.setBool(_keyPinBiometric, value);
  }

  Future<bool> getOtpWaEnabled() async {
    final prefs = await _prefs;
    return prefs.getBool(_keyOtpWa) ?? true;
  }

  Future<void> setOtpWaEnabled(bool value) async {
    final prefs = await _prefs;
    await prefs.setBool(_keyOtpWa, value);
  }

  Future<bool> getNotificationsEnabled() async {
    final prefs = await _prefs;
    return prefs.getBool(_keyNotifications) ?? true;
  }

  Future<void> setNotificationsEnabled(bool value) async {
    final prefs = await _prefs;
    await prefs.setBool(_keyNotifications, value);
  }

  // Auth Users
  Future<List<UserModel>> getUsers() async {
    final prefs = await _prefs;
    final raw = prefs.getString(_keyUsers);
    if (raw == null || raw.isEmpty) {
      return [];
    }
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => UserModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveUsers(List<UserModel> users) async {
    final prefs = await _prefs;
    await prefs.setString(
      _keyUsers,
      jsonEncode(users.map((u) => u.toJson()).toList()),
    );
  }

  Future<String?> getActiveUserEmail() async {
    final prefs = await _prefs;
    return prefs.getString(_keyActiveEmail);
  }

  Future<void> setActiveUserEmail(String? email) async {
    final prefs = await _prefs;
    if (email == null) {
      await prefs.remove(_keyActiveEmail);
    } else {
      await prefs.setString(_keyActiveEmail, email);
    }
  }

  // Transactions
  Future<List<TransactionModel>> getTransactions(String email) async {
    final prefs = await _prefs;
    final raw = prefs.getString(_txKey(email));
    if (raw == null || raw.isEmpty) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => TransactionModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveTransactions(
      String email, List<TransactionModel> transactions) async {
    final prefs = await _prefs;
    await prefs.setString(
      _txKey(email),
      jsonEncode(transactions.map((t) => t.toJson()).toList()),
    );
  }

  // Savings Goals
  Future<List<SavingsGoalModel>> getSavingsGoals(String email) async {
    final prefs = await _prefs;
    final raw = prefs.getString(_goalsKey(email));
    if (raw == null || raw.isEmpty) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => SavingsGoalModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveSavingsGoals(
      String email, List<SavingsGoalModel> goals) async {
    final prefs = await _prefs;
    await prefs.setString(
      _goalsKey(email),
      jsonEncode(goals.map((g) => g.toJson()).toList()),
    );
  }

  // Savings History
  Future<List<SavingsHistoryPoint>> getSavingsHistory(String email) async {
    final prefs = await _prefs;
    final raw = prefs.getString(_savingsHistKey(email));
    if (raw == null || raw.isEmpty) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => SavingsHistoryPoint.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveSavingsHistory(
      String email, List<SavingsHistoryPoint> points) async {
    final prefs = await _prefs;
    await prefs.setString(
      _savingsHistKey(email),
      jsonEncode(points.map((p) => p.toJson()).toList()),
    );
  }

  // Currency Cache
  Future<CurrencyRatesModel?> getCachedCurrencyRates() async {
    final prefs = await _prefs;
    final raw = prefs.getString(_keyCurrencyCache);
    if (raw == null || raw.isEmpty) return null;
    try {
      return CurrencyRatesModel.fromCache(
          jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveCurrencyRates(CurrencyRatesModel rates) async {
    final prefs = await _prefs;
    await prefs.setString(_keyCurrencyCache, jsonEncode(rates.toJson()));
  }
}
