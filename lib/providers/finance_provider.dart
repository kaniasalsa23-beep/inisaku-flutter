import 'package:flutter/foundation.dart';
import '../models/savings_goal_model.dart';
import '../models/transaction_model.dart';
import '../services/storage_service.dart';
import '../utils/formatters.dart';

enum TransactionFilter { all, income, expense }

class MonthlyCashFlow {
  final int year;
  final int month;
  final double income;
  final double expense;

  const MonthlyCashFlow({
    required this.year,
    required this.month,
    required this.income,
    required this.expense,
  });
}

class MonthlySavingsPoint {
  final int year;
  final int month;
  final double totalSaved;

  const MonthlySavingsPoint({
    required this.year,
    required this.month,
    required this.totalSaved,
  });
}

class FinanceProvider extends ChangeNotifier {
  final StorageService _storage;

  String? _userEmail;
  List<TransactionModel> _transactions = [];
  List<SavingsGoalModel> _goals = [];
  List<SavingsHistoryPoint> _savingsHistory = [];

  String _searchQuery = '';
  TransactionFilter _filter = TransactionFilter.all;

  FinanceProvider(this._storage);

  List<TransactionModel> get transactions => List.unmodifiable(_transactions);
  List<SavingsGoalModel> get goals => List.unmodifiable(_goals);
  String get searchQuery => _searchQuery;
  TransactionFilter get filter => _filter;

  double get totalIncome => _transactions
      .where((t) => t.isIncome)
      .fold(0.0, (sum, t) => sum + t.amount);

  double get totalExpense => _transactions
      .where((t) => !t.isIncome)
      .fold(0.0, (sum, t) => sum + t.amount);

  double get totalBalance => totalIncome - totalExpense;

  double get currentMonthIncome {
    final now = DateTime.now();
    return _transactions
        .where((t) =>
            t.isIncome && t.date.year == now.year && t.date.month == now.month)
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  double get currentMonthExpense {
    final now = DateTime.now();
    return _transactions
        .where((t) =>
            !t.isIncome && t.date.year == now.year && t.date.month == now.month)
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  List<TransactionModel> get recentTransactions {
    final sorted = [..._transactions]..sort((a, b) => b.date.compareTo(a.date));
    return sorted;
  }

  List<TransactionModel> get filteredTransactions {
    final q = _searchQuery.trim().toLowerCase();
    return recentTransactions.where((tx) {
      if (_filter == TransactionFilter.income && !tx.isIncome) return false;
      if (_filter == TransactionFilter.expense && tx.isIncome) return false;
      if (q.isNotEmpty) {
        final matchTitle = tx.title.toLowerCase().contains(q);
        final matchCategory = tx.category.toLowerCase().contains(q);
        final matchNote = tx.note.toLowerCase().contains(q);
        if (!matchTitle && !matchCategory && !matchNote) return false;
      }
      return true;
    }).toList();
  }

  List<MonthlyCashFlow> get sixMonthCashFlow {
    final now = DateTime.now();
    final List<MonthlyCashFlow> result = [];
    for (int i = 5; i >= 0; i--) {
      final target = DateTime(now.year, now.month - i, 1);
      double inc = 0;
      double exp = 0;
      for (final tx in _transactions) {
        if (tx.date.year == target.year && tx.date.month == target.month) {
          if (tx.isIncome) {
            inc += tx.amount;
          } else {
            exp += tx.amount;
          }
        }
      }
      result.add(MonthlyCashFlow(
        year: target.year,
        month: target.month,
        income: inc,
        expense: exp,
      ));
    }
    return result;
  }

  // Savings aggregations
  double get totalSavedAmount =>
      _goals.fold(0.0, (sum, g) => sum + g.savedAmount);

  double get totalTargetAmount =>
      _goals.fold(0.0, (sum, g) => sum + g.targetAmount);

  int get overallSavingsPercentage {
    if (totalTargetAmount <= 0) return 0;
    return ((totalSavedAmount / totalTargetAmount).clamp(0.0, 1.0) * 100)
        .round();
  }

  SavingsGoalModel? get primaryGoal => _goals.isEmpty ? null : _goals.first;

  List<MonthlySavingsPoint> get sixMonthSavingsGrowth {
    final now = DateTime.now();
    final histMap = {
      for (final p in _savingsHistory) p.yearMonth: p.totalSaved,
    };

    final List<MonthlySavingsPoint> points = [];
    for (int i = 5; i >= 0; i--) {
      final target = DateTime(now.year, now.month - i, 1);
      final key =
          '${target.year}-${target.month.toString().padLeft(2, '0')}';
      final value =
          i == 0 ? totalSavedAmount : (histMap[key] ?? 0.0);
      points.add(MonthlySavingsPoint(
        year: target.year,
        month: target.month,
        totalSaved: value,
      ));
    }
    return points;
  }

  double get thisMonthSavingsGrowth {
    final series = sixMonthSavingsGrowth;
    if (series.length < 2) return totalSavedAmount;
    final diff = series.last.totalSaved - series[series.length - 2].totalSaved;
    return diff;
  }

  int get thisMonthSavingsGrowthPercent {
    final series = sixMonthSavingsGrowth;
    if (series.length < 2) return 0;
    final prev = series[series.length - 2].totalSaved;
    final curr = series.last.totalSaved;
    if (prev <= 0) return curr > 0 ? 100 : 0;
    return (((curr - prev) / prev) * 100).round();
  }

  Future<void> loadForUser(String? email) async {
    if (email == null || email.isEmpty) {
      _userEmail = null;
      _transactions = [];
      _goals = [];
      _savingsHistory = [];
      _searchQuery = '';
      _filter = TransactionFilter.all;
      notifyListeners();
      return;
    }

    if (_userEmail == email.toLowerCase()) return;
    _userEmail = email.toLowerCase();
    if (_userEmail == StorageService.defaultUserEmail.toLowerCase()) {
      await _storage.seedInitialFinanceDataIfMissing(_userEmail!);
    }
    _transactions = await _storage.getTransactions(_userEmail!);
    _goals = await _storage.getSavingsGoals(_userEmail!);
    _savingsHistory = await _storage.getSavingsHistory(_userEmail!);
    _searchQuery = '';
    _filter = TransactionFilter.all;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setFilter(TransactionFilter filter) {
    _filter = filter;
    notifyListeners();
  }

  Future<void> addTransaction(TransactionModel tx) async {
    if (_userEmail == null) return;
    _transactions = [tx, ..._transactions];
    notifyListeners();
    await _storage.saveTransactions(_userEmail!, _transactions);
  }

  Future<void> updateTransaction(TransactionModel updated) async {
    if (_userEmail == null) return;
    _transactions = _transactions
        .map((t) => t.id == updated.id ? updated : t)
        .toList();
    notifyListeners();
    await _storage.saveTransactions(_userEmail!, _transactions);
  }

  Future<void> deleteTransaction(String id) async {
    if (_userEmail == null) return;
    _transactions = _transactions.where((t) => t.id != id).toList();
    notifyListeners();
    await _storage.saveTransactions(_userEmail!, _transactions);
  }

  Future<void> addSavingsGoal(SavingsGoalModel goal) async {
    if (_userEmail == null) return;
    _goals = [..._goals, goal];
    await _syncCurrentMonthSavingsHistory();
    notifyListeners();
    await _storage.saveSavingsGoals(_userEmail!, _goals);
  }

  Future<void> updateSavingsGoal(SavingsGoalModel updated) async {
    if (_userEmail == null) return;
    _goals = _goals.map((g) => g.id == updated.id ? updated : g).toList();
    await _syncCurrentMonthSavingsHistory();
    notifyListeners();
    await _storage.saveSavingsGoals(_userEmail!, _goals);
  }

  Future<void> deleteSavingsGoal(String id) async {
    if (_userEmail == null) return;
    _goals = _goals.where((g) => g.id != id).toList();
    await _syncCurrentMonthSavingsHistory();
    notifyListeners();
    await _storage.saveSavingsGoals(_userEmail!, _goals);
  }

  Future<String?> depositToGoal(String goalId, double amount) async {
    if (_userEmail == null) {
      return 'Sesi pengguna tidak aktif.';
    }
    if (amount <= 0) {
      return 'Nominal setoran harus lebih dari 0.';
    }

    final idx = _goals.indexWhere((g) => g.id == goalId);
    if (idx < 0) {
      return 'Target tabungan tidak ditemukan.';
    }

    if (amount > totalBalance) {
      return 'Saldo tidak mencukupi. Saldo tersedia: ${AppFormatters.formatRupiah(totalBalance)}.';
    }

    final targetGoal = _goals[idx];
    final now = DateTime.now();
    final updatedGoal = targetGoal.copyWith(
      savedAmount: targetGoal.savedAmount + amount,
    );
    _goals = [
      for (int i = 0; i < _goals.length; i++)
        if (i == idx) updatedGoal else _goals[i],
    ];

    final tx = TransactionModel(
      id: 'tx_save_${now.microsecondsSinceEpoch}',
      title: 'Setoran Nabung - ${targetGoal.title}',
      amount: amount,
      type: TransactionType.expense,
      category: 'Tabungan',
      date: now,
      note: 'Setoran ke target tabungan ${targetGoal.title}',
    );
    _transactions = [tx, ..._transactions];

    await _syncCurrentMonthSavingsHistory();
    await _storage.saveTransactions(_userEmail!, _transactions);
    await _storage.saveSavingsGoals(_userEmail!, _goals);
    notifyListeners();
    return null;
  }

  Future<void> _syncCurrentMonthSavingsHistory() async {
    if (_userEmail == null) return;
    final now = DateTime.now();
    final key = '${now.year}-${now.month.toString().padLeft(2, '0')}';
    final total = totalSavedAmount;

    final idx = _savingsHistory.indexWhere((p) => p.yearMonth == key);
    if (idx >= 0) {
      _savingsHistory[idx] =
          SavingsHistoryPoint(yearMonth: key, totalSaved: total);
    } else {
      _savingsHistory = [
        ..._savingsHistory,
        SavingsHistoryPoint(yearMonth: key, totalSaved: total),
      ];
    }
    await _storage.saveSavingsHistory(_userEmail!, _savingsHistory);
  }
}
