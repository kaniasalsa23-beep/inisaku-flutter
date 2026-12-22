import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inisaku/main.dart';
import 'package:inisaku/models/currency_rate_model.dart';
import 'package:inisaku/screens/auth/register_screen.dart';
import 'package:inisaku/services/currency_service.dart';
import 'package:inisaku/services/storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeCurrencyService extends CurrencyService {
  _FakeCurrencyService(super.storage);

  @override
  Future<CurrencyRatesModel> fetchRates() async {
    return CurrencyRatesModel(
      usdInIdr: 16250,
      sgdInIdr: 12100,
      eurInIdr: 17600,
      isLive: true,
      updatedAt: DateTime(2026, 12, 22, 9, 40),
    );
  }
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Mobile (390x844): Auth, Register without Rp, CRUD & Logout',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final storage = StorageService();
    final currencyService = _FakeCurrencyService(storage);

    await tester.pumpWidget(
      IniSakuApp(
        storageService: storage,
        currencyService: currencyService,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Ini Saku'), findsOneWidget);
    expect(find.text('Masuk'), findsOneWidget);
    expect(find.textContaining('Demo'), findsNothing);

    await tester.tap(find.text('Daftar Sekarang'));
    await tester.pumpAndSettle();
    expect(find.byType(RegisterScreen), findsOneWidget);
    expect(find.textContaining('Rp '), findsNothing);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Budi Santoso');
    await tester.enterText(fields.at(1), 'budi@inisaku.id');
    await tester.enterText(fields.at(2), 'password123');
    await tester.tap(find.text('Daftar'));
    await tester.pumpAndSettle();

    // New user starts with clean/empty balance
    expect(find.text('Halo, Budi'), findsOneWidget);
    expect(find.text('Total Saldo'), findsOneWidget);
    expect(find.text('Belum ada transaksi'), findsOneWidget);

    // Add a transaction via Tambah tab
    await tester.tap(find.text('Tambah'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pemasukan'));
    await tester.pumpAndSettle();
    final txFields = find.byType(TextFormField);
    await tester.enterText(txFields.at(0), '500000');
    await tester.enterText(txFields.at(1), 'Bonus Proyek');
    await tester.ensureVisible(find.text('Simpan Transaksi'));
    await tester.tap(find.text('Simpan Transaksi'));
    await tester.pumpAndSettle();

    // Redirects to Riwayat with new transaction visible
    expect(find.text('Bonus Proyek'), findsOneWidget);

    // Navigate to Profil and Logout
    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();
    expect(find.text('Kania Salsabila'), findsNWidgets(2));
    expect(find.text('231011400001'), findsOneWidget);
    expect(find.textContaining('Demo'), findsNothing);

    // Wait for save SnackBar to clear so it does not cover the Logout button
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Logout dari Akun'));
    await tester.tap(find.text('Logout dari Akun'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Logout'));
    await tester.pumpAndSettle();

    expect(find.text('Masuk'), findsOneWidget);
  });

  testWidgets('Desktop (1280x800): Split-screen Auth & NavigationRail Dashboard',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final storage = StorageService();
    final currencyService = _FakeCurrencyService(storage);

    await tester.pumpWidget(
      IniSakuApp(
        storageService: storage,
        currencyService: currencyService,
      ),
    );
    await tester.pumpAndSettle();

    // Desktop split-screen login without demo button
    expect(find.text('Masuk ke Ini Saku'), findsOneWidget);
    expect(find.textContaining('Demo'), findsNothing);

    // Register real user
    await tester.tap(find.text('Daftar Sekarang'));
    await tester.pumpAndSettle();
    final regFields = find.byType(TextFormField);
    await tester.enterText(regFields.at(0), 'Rani Wijaya');
    await tester.enterText(regFields.at(1), 'rani@inisaku.id');
    await tester.enterText(regFields.at(2), 'password123');
    await tester.tap(find.text('Daftar'));
    await tester.pumpAndSettle();

    // Desktop dashboard with NavigationRail
    expect(find.text('Dashboard Keuangan'), findsOneWidget);
    expect(find.text('Grafik Arus Kas (6 Bulan)'), findsOneWidget);

    // Switch to Target Tabungan & create a real goal
    await tester.tap(find.text('Target'));
    await tester.pumpAndSettle();
    expect(find.text('Total Tabungan Terkumpul'), findsOneWidget);
    expect(find.text('Belum ada target tabungan.'), findsOneWidget);

    await tester.tap(find.text('Tambah Target'));
    await tester.pumpAndSettle();
    final goalFields = find.byType(TextFormField);
    await tester.enterText(goalFields.at(0), 'Dana Darurat');
    await tester.enterText(goalFields.at(1), '5000000');
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();

    expect(find.text('Dana Darurat'), findsOneWidget);

    // Attempt deposit when balance is Rp 0 -> shows clear validation error
    await tester.tap(find.text('Nabung'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('+Rp 500.000'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tambah Tabungan'));
    await tester.pumpAndSettle();
    expect(
      find.text('Saldo tidak mencukupi. Saldo tersedia: Rp 0.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();

    // Add income so user has available balance of Rp 1.000.000
    await tester.tap(find.text('Tambah'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pemasukan'));
    await tester.pumpAndSettle();
    final txFields = find.byType(TextFormField);
    await tester.enterText(txFields.at(0), '1000000');
    await tester.enterText(txFields.at(1), 'Gaji Awal');
    await tester.ensureVisible(find.text('Simpan Transaksi'));
    await tester.tap(find.text('Simpan Transaksi'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    // Deposit Rp 500.000 to Dana Darurat
    await tester.tap(find.text('Target'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nabung'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('+Rp 500.000'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tambah Tabungan'));
    await tester.pumpAndSettle();
    expect(find.text('10%'), findsNWidgets(2));

    // Verify expense transaction is recorded in Riwayat
    await tester.tap(find.text('Riwayat'));
    await tester.pumpAndSettle();
    expect(find.text('Setoran Nabung - Dana Darurat'), findsOneWidget);

    // Verify main balance was deducted once (Rp 1.000.000 - Rp 500.000 = Rp 500.000)
    await tester.tap(find.text('Beranda'));
    await tester.pumpAndSettle();
    expect(find.text('Rp 500.000'), findsOneWidget);
    expect(find.text('-Rp 500.000'), findsWidgets);
  });

  testWidgets('Initial seeded account loads iPhone Burgundy & history',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final storage = StorageService();
    final currencyService = _FakeCurrencyService(storage);

    await tester.pumpWidget(
      IniSakuApp(
        storageService: storage,
        currencyService: currencyService,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('demo', findRichText: true), findsNothing);
    expect(find.textContaining('Demo', findRichText: true), findsNothing);
    expect(find.textContaining('akun contoh', findRichText: true), findsNothing);

    final loginFields = find.byType(TextFormField);
    await tester.enterText(loginFields.at(0), StorageService.defaultUserEmail);
    await tester.enterText(
        loginFields.at(1), StorageService.defaultUserPassword);
    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();

    // Seeded dashboard data
    expect(find.text('Halo, Kania'), findsOneWidget);
    expect(find.text('Rp 24.500.000'), findsOneWidget);
    expect(find.text('Target Utama • iPhone Burgundy'), findsOneWidget);

    // Seeded history includes iPhone Burgundy deposit
    await tester.tap(find.text('Riwayat'));
    await tester.pumpAndSettle();
    expect(find.text('Setoran Nabung iPhone Burgundy'), findsOneWidget);

    // Seeded savings targets include iPhone Burgundy
    await tester.tap(find.text('Target'));
    await tester.pumpAndSettle();
    expect(find.text('iPhone Burgundy'), findsOneWidget);
    expect(find.text('Dana Darurat'), findsOneWidget);
    expect(find.text('Liburan Akhir Tahun'), findsOneWidget);
    expect(find.text('Rp 17.200.000'), findsOneWidget);

    // Ensure no demo/sample account labels appear anywhere on seeded screens
    expect(find.textContaining('akun demo'), findsNothing);
    expect(find.textContaining('demo account'), findsNothing);
    expect(find.textContaining('akun contoh'), findsNothing);
  });

  test('Seeded data is not overwritten once explicitly cleared', () async {
    final storage = StorageService();
    await storage.seedInitialDataIfNeeded();

    final initialGoals =
        await storage.getSavingsGoals(StorageService.defaultUserEmail);
    expect(initialGoals.any((g) => g.title == 'iPhone Burgundy'), isTrue);

    await storage.saveTransactions(StorageService.defaultUserEmail, []);
    await storage.saveSavingsGoals(StorageService.defaultUserEmail, []);
    await storage.saveSavingsHistory(StorageService.defaultUserEmail, []);

    await storage.seedInitialDataIfNeeded();
    expect(
      await storage.getTransactions(StorageService.defaultUserEmail),
      isEmpty,
    );
    expect(
      await storage.getSavingsGoals(StorageService.defaultUserEmail),
      isEmpty,
    );
  });
}
