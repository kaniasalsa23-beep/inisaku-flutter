import '../models/savings_goal_model.dart';
import '../models/transaction_model.dart';

class DummyFixtureBundle {
  final List<TransactionModel> transactions;
  final List<SavingsGoalModel> goals;
  final List<SavingsHistoryPoint> savingsHistory;

  const DummyFixtureBundle({
    required this.transactions,
    required this.goals,
    required this.savingsHistory,
  });
}

class DummyDataFixture {
  DummyDataFixture._();

  static DummyFixtureBundle build({DateTime? referenceNow}) {
    final now = referenceNow ?? DateTime.now();

    DateTime safeDayInMonth(int monthsAgo, int day, {int hour = 10}) {
      final baseMonth = DateTime(now.year, now.month - monthsAgo, 1);
      final maxDay = DateTime(baseMonth.year, baseMonth.month + 1, 0).day;
      final clampedDay = day > maxDay ? maxDay : day;
      return DateTime(baseMonth.year, baseMonth.month, clampedDay, hour, 30);
    }

    String ym(int monthsAgo) {
      final d = DateTime(now.year, now.month - monthsAgo, 1);
      return '${d.year}-${d.month.toString().padLeft(2, '0')}';
    }

    final goals = <SavingsGoalModel>[
      SavingsGoalModel(
        id: 'goal_iphone_burgundy',
        title: 'iPhone Burgundy',
        targetAmount: 18000000,
        savedAmount: 6500000,
        targetDate: DateTime(now.year + 1, 6, 1),
        iconKey: 'phone',
      ),
      SavingsGoalModel(
        id: 'goal_dana_darurat',
        title: 'Dana Darurat',
        targetAmount: 10000000,
        savedAmount: 7500000,
        targetDate: DateTime(now.year + 1, 2, 1),
        iconKey: 'shield',
      ),
      SavingsGoalModel(
        id: 'goal_liburan',
        title: 'Liburan Akhir Tahun',
        targetAmount: 5000000,
        savedAmount: 3200000,
        targetDate: DateTime(now.year + 1, 12, 1),
        iconKey: 'plane',
      ),
    ];

    final transactions = <TransactionModel>[
      // Bulan ini
      TransactionModel(
        id: 'dummy_tx_cur_1',
        title: 'Gaji Bulanan',
        amount: 8500000,
        type: TransactionType.income,
        category: 'Gaji',
        date: DateTime(now.year, now.month, 1, 9, 0),
        note: 'Gaji pokok bulan ini',
      ),
      TransactionModel(
        id: 'dummy_tx_cur_2',
        title: 'Freelance Desain UI',
        amount: 2250000,
        type: TransactionType.income,
        category: 'Freelance',
        date: safeDayInMonth(0, now.day > 3 ? now.day - 2 : now.day, hour: 14),
        note: 'Proyek desain aplikasi mobile',
      ),
      TransactionModel(
        id: 'dummy_tx_cur_3',
        title: 'Setoran Nabung iPhone Burgundy',
        amount: 1500000,
        type: TransactionType.expense,
        category: 'Tabungan',
        date: DateTime(now.year, now.month, now.day, 10, 15),
        note: 'Setoran rutin target iPhone Burgundy',
      ),
      TransactionModel(
        id: 'dummy_tx_cur_4',
        title: 'Makan Siang & Kopi',
        amount: 450000,
        type: TransactionType.expense,
        category: 'Makanan',
        date: DateTime(now.year, now.month, now.day, 12, 45),
        note: 'Pengeluaran konsumsi minggu ini',
      ),
      TransactionModel(
        id: 'dummy_tx_cur_5',
        title: 'Transportasi Harian',
        amount: 320000,
        type: TransactionType.expense,
        category: 'Transport',
        date: safeDayInMonth(0, now.day > 2 ? now.day - 1 : now.day, hour: 8),
        note: 'Komuter dan bahan bakar',
      ),
      TransactionModel(
        id: 'dummy_tx_cur_6',
        title: 'Tagihan Internet & Listrik',
        amount: 680000,
        type: TransactionType.expense,
        category: 'Tagihan',
        date: safeDayInMonth(0, now.day > 4 ? now.day - 3 : now.day, hour: 16),
        note: 'Pembayaran tagihan bulanan',
      ),

      // 5 bulan sebelumnya untuk grafik arus kas 6 bulan
      TransactionModel(
        id: 'dummy_tx_m1_in',
        title: 'Gaji & Bonus Bulan Lalu',
        amount: 8200000,
        type: TransactionType.income,
        category: 'Gaji',
        date: safeDayInMonth(1, 25),
      ),
      TransactionModel(
        id: 'dummy_tx_m1_save',
        title: 'Setoran iPhone Burgundy',
        amount: 1400000,
        type: TransactionType.expense,
        category: 'Tabungan',
        date: safeDayInMonth(1, 26),
        note: 'Alokasi tabungan iPhone Burgundy',
      ),
      TransactionModel(
        id: 'dummy_tx_m1_out',
        title: 'Biaya Hidup & Tagihan',
        amount: 3100000,
        type: TransactionType.expense,
        category: 'Tagihan',
        date: safeDayInMonth(1, 18),
      ),
      TransactionModel(
        id: 'dummy_tx_m2_in',
        title: 'Gaji & Proyek Sampingan',
        amount: 7600000,
        type: TransactionType.income,
        category: 'Gaji',
        date: safeDayInMonth(2, 25),
      ),
      TransactionModel(
        id: 'dummy_tx_m2_out',
        title: 'Pengeluaran Operasional',
        amount: 4100000,
        type: TransactionType.expense,
        category: 'Makanan',
        date: safeDayInMonth(2, 16),
      ),
      TransactionModel(
        id: 'dummy_tx_m3_in',
        title: 'Gaji Bulanan',
        amount: 6800000,
        type: TransactionType.income,
        category: 'Gaji',
        date: safeDayInMonth(3, 25),
      ),
      TransactionModel(
        id: 'dummy_tx_m3_out',
        title: 'Belanja & Transportasi',
        amount: 3650000,
        type: TransactionType.expense,
        category: 'Transport',
        date: safeDayInMonth(3, 14),
      ),
      TransactionModel(
        id: 'dummy_tx_m4_in',
        title: 'Gaji & Freelance',
        amount: 7100000,
        type: TransactionType.income,
        category: 'Gaji',
        date: safeDayInMonth(4, 25),
      ),
      TransactionModel(
        id: 'dummy_tx_m4_out',
        title: 'Tagihan & Konsumsi',
        amount: 3900000,
        type: TransactionType.expense,
        category: 'Makanan',
        date: safeDayInMonth(4, 15),
      ),
      TransactionModel(
        id: 'dummy_tx_m5_in',
        title: 'Gaji Bulanan',
        amount: 6400000,
        type: TransactionType.income,
        category: 'Gaji',
        date: safeDayInMonth(5, 25),
      ),
      TransactionModel(
        id: 'dummy_tx_m5_out',
        title: 'Pengeluaran Rutin',
        amount: 3250000,
        type: TransactionType.expense,
        category: 'Tagihan',
        date: safeDayInMonth(5, 12),
      ),
    ];

    final savingsHistory = <SavingsHistoryPoint>[
      SavingsHistoryPoint(yearMonth: ym(5), totalSaved: 6200000),
      SavingsHistoryPoint(yearMonth: ym(4), totalSaved: 8100000),
      SavingsHistoryPoint(yearMonth: ym(3), totalSaved: 10000000),
      SavingsHistoryPoint(yearMonth: ym(2), totalSaved: 12400000),
      SavingsHistoryPoint(yearMonth: ym(1), totalSaved: 14800000),
      SavingsHistoryPoint(yearMonth: ym(0), totalSaved: 17200000),
    ];

    return DummyFixtureBundle(
      transactions: transactions,
      goals: goals,
      savingsHistory: savingsHistory,
    );
  }
}
