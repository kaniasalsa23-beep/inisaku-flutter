import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inisaku/main.dart';
import 'package:inisaku/models/currency_rate_model.dart';
import 'package:inisaku/screens/auth/account_recovery_screen.dart';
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

/// Extracts the generated visual CAPTCHA code from its Semantics label.
String _readCaptchaCode(WidgetTester tester) {
  final finder = find.byWidgetPredicate((widget) {
    return widget is Semantics &&
        (widget.properties.label?.startsWith('Kode CAPTCHA: ') ?? false);
  });
  expect(finder, findsOneWidget);
  final sem = tester.widget<Semantics>(finder);
  return sem.properties.label!
      .replaceFirst('Kode CAPTCHA: ', '')
      .replaceAll(RegExp(r'\s+'), '');
}

/// Logs in through the real Login UI (identifier + password + CAPTCHA).
Future<void> _loginViaUi(
  WidgetTester tester, {
  required String identifier,
  required String password,
}) async {
  final captcha = _readCaptchaCode(tester);
  final loginFields = find.byType(TextFormField);
  await tester.enterText(loginFields.at(0), identifier);
  await tester.enterText(loginFields.at(1), password);
  await tester.enterText(loginFields.at(2), captcha);
  await tester.ensureVisible(find.text('Masuk'));
  await tester.tap(find.text('Masuk'));
  await tester.pumpAndSettle();
}

/// Simulates the Android soft keyboard opening/closing (viewport resize).
void _setKeyboard(WidgetTester tester, {required bool open}) {
  if (open) {
    tester.view.viewInsets = const FakeViewPadding(bottom: 320);
  } else {
    tester.view.resetViewInsets();
  }
}

Finder _dialogFields() => find.descendant(
      of: find.byType(AlertDialog),
      matching: find.byType(TextFormField),
    );

Future<void> _logoutViaUi(WidgetTester tester) async {
  await tester.ensureVisible(find.text('Keluar dari Akun'));
  await tester.tap(find.text('Keluar dari Akun'));
  await tester.pumpAndSettle();
  await tester.tap(find.widgetWithText(ElevatedButton, 'Keluar'));
  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
      'Ubah Sandi: dialog -> simpan saat viewport berubah -> logout -> '
      'login ulang dengan sandi baru', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetViewInsets);

    final storage = StorageService();
    await tester.pumpWidget(
      IniSakuApp(
        storageService: storage,
        currencyService: _FakeCurrencyService(storage),
      ),
    );
    await tester.pumpAndSettle();

    await _loginViaUi(
      tester,
      identifier: StorageService.defaultUserEmail,
      password: StorageService.defaultUserPassword,
    );
    expect(find.text('Halo, Kania'), findsOneWidget);

    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Ubah Sandi'));
    await tester.tap(find.text('Ubah Sandi'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);

    // 1) Wrong current password keeps dialog open with an inline error.
    _setKeyboard(tester, open: true);
    await tester.pump();
    await tester.enterText(_dialogFields().at(0), 'salahSandi1');
    await tester.enterText(_dialogFields().at(1), 'SandiBaru123');
    await tester.enterText(_dialogFields().at(2), 'SandiBaru123');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Simpan'));
    await tester.pumpAndSettle();
    expect(find.text('Kata sandi saat ini tidak sesuai.'), findsOneWidget);
    expect(find.byType(AlertDialog), findsOneWidget);

    // 2) Correct password; keyboard closes (viewport resizes) mid-close.
    _setKeyboard(tester, open: true);
    await tester.pump();
    await tester.enterText(
      _dialogFields().at(0),
      StorageService.defaultUserPassword,
    );
    await tester.tap(find.widgetWithText(ElevatedButton, 'Simpan'));
    await tester.pump(); // submit starts
    _setKeyboard(tester, open: false);
    await tester.pump(const Duration(milliseconds: 16));
    await tester.pump(const Duration(milliseconds: 60));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('Kata sandi berhasil diubah.'), findsOneWidget);

    // Persisted to storage (survives logout / restart).
    final users = await storage.getUsers();
    final kania = users.firstWhere(
      (u) => u.email == StorageService.defaultUserEmail,
    );
    expect(kania.password, 'SandiBaru123');

    // 3) Logout (with keyboard toggling) back to the Login screen.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    _setKeyboard(tester, open: true);
    await tester.pump();
    await _logoutViaUi(tester);
    _setKeyboard(tester, open: false);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Email/Nomor WhatsApp'), findsOneWidget);

    // 4) Old password is rejected.
    await _loginViaUi(
      tester,
      identifier: StorageService.defaultUserEmail,
      password: StorageService.defaultUserPassword,
    );
    expect(
      find.text('Email/Nomor WhatsApp atau kata sandi tidak sesuai.'),
      findsOneWidget,
    );
    expect(find.text('Halo, Kania'), findsNothing);

    // 5) New password works (via WhatsApp number identifier too).
    await _loginViaUi(
      tester,
      identifier: '0${StorageService.defaultUserPhone}',
      password: 'SandiBaru123',
    );
    expect(tester.takeException(), isNull);
    expect(find.text('Halo, Kania'), findsOneWidget);
  });

  testWidgets('Sandi baru persisten setelah app di-restart (sesi baru)',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final storage = StorageService();
    await storage.seedInitialDataIfNeeded();
    final users = await storage.getUsers();
    await storage.saveUsers([
      for (final u in users)
        u.email == StorageService.defaultUserEmail
            ? u.copyWith(password: 'Rahasia999')
            : u,
    ]);

    // Fresh app instance reading the same persisted storage.
    await tester.pumpWidget(
      IniSakuApp(
        storageService: StorageService(),
        currencyService: _FakeCurrencyService(storage),
      ),
    );
    await tester.pumpAndSettle();
    await _loginViaUi(
      tester,
      identifier: StorageService.defaultUserEmail,
      password: 'Rahasia999',
    );
    expect(find.text('Halo, Kania'), findsOneWidget);
  });

  testWidgets('Mobile (390x844): Register w/ WA, CRUD & new Profil Akun',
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
    expect(find.text('Email/Nomor WhatsApp'), findsOneWidget);
    expect(find.text('Kata Sandi'), findsOneWidget);
    expect(find.text('Lupa Kata Sandi?'), findsOneWidget);
    expect(find.text('CAPTCHA'), findsOneWidget);
    expect(find.text('Masuk'), findsOneWidget);
    expect(find.textContaining('Demo'), findsNothing);

    await tester.ensureVisible(find.text('Daftar Sekarang'));
    await tester.tap(find.text('Daftar Sekarang'));
    await tester.pumpAndSettle();
    expect(find.byType(RegisterScreen), findsOneWidget);
    expect(find.text('Nomor WhatsApp'), findsOneWidget);
    expect(find.textContaining('Rp '), findsNothing);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Budi Santoso');
    await tester.enterText(fields.at(1), 'budi@inisaku.id');
    await tester.enterText(fields.at(2), '81299990000');
    await tester.enterText(fields.at(3), 'Password123');
    await tester.ensureVisible(find.text('Daftar'));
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

    expect(find.text('Bonus Proyek'), findsOneWidget);

    // Navigate to revamped Profil Akun
    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();
    expect(find.text('Profil Akun'), findsOneWidget);
    expect(find.text('Budi Santoso'), findsOneWidget);
    expect(find.text('Akun Terverifikasi'), findsOneWidget);
    expect(find.text('Akun'), findsOneWidget);
    expect(find.text('Keamanan'), findsOneWidget);
    expect(find.text('Preferensi'), findsOneWidget);
    expect(find.text('Lainnya'), findsOneWidget);
    expect(find.text('Data Pribadi'), findsOneWidget);
    expect(find.text('OTP WA'), findsOneWidget);
    expect(find.text('IDR — Rupiah'), findsOneWidget);
    expect(find.text('Ekspor Laporan'), findsOneWidget);

    // Ensure forbidden academic/hex strings are removed
    expect(find.textContaining('Profil Pembuat'), findsNothing);
    expect(find.text('NIM'), findsNothing);
    expect(find.text('Kelas'), findsNothing);
    expect(find.text('Program Studi'), findsNothing);
    expect(find.textContaining('#111315'), findsNothing);

    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    await _logoutViaUi(tester);

    expect(find.text('Masuk'), findsOneWidget);
  });

  testWidgets('Desktop (1280x800): Split-screen Auth & Account Recovery',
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

    expect(find.text('Masuk ke Ini Saku'), findsOneWidget);
    expect(find.text('Lupa Kata Sandi?'), findsOneWidget);
    expect(find.text('CAPTCHA'), findsOneWidget);

    // Open 3-step account recovery flow
    await tester.tap(find.text('Lupa Kata Sandi?'));
    await tester.pumpAndSettle();
    expect(find.byType(AccountRecoveryScreen), findsOneWidget);
    expect(find.text('KEAMANAN AKUN'), findsOneWidget);
    expect(find.text('LANGKAH 1 DARI 3'), findsOneWidget);
    expect(find.text('Lupa Sandi'), findsOneWidget);

    // Step 1: Enter seeded WhatsApp number
    await tester.enterText(
      find.byType(TextFormField).first,
      StorageService.defaultUserPhone,
    );
    await tester.tap(find.text('Kirim Kode OTP'));
    await tester.pumpAndSettle();

    // Step 2: Verify OTP
    expect(find.text('LANGKAH 2 DARI 3'), findsOneWidget);
    expect(find.text('Verifikasi OTP WA'), findsOneWidget);

    final snackFinder = find.textContaining('Kode OTP dikirim ke WhatsApp');
    expect(snackFinder, findsOneWidget);
    final snackText = tester.widget<Text>(snackFinder).data!;
    final otpMatch = RegExp(r'(\d{6})').firstMatch(snackText)!;
    final otpCode = otpMatch.group(1)!;

    final otpFields = find.byType(TextField);
    for (int i = 0; i < 6; i++) {
      await tester.enterText(otpFields.at(i), otpCode[i]);
    }
    await tester.pumpAndSettle();
    await tester.tap(find.text('Verifikasi Kode'));
    await tester.pumpAndSettle();

    // Step 3: Set new password & auto sign-in
    expect(find.text('LANGKAH 3 DARI 3'), findsOneWidget);
    expect(find.text('Sandi Baru'), findsOneWidget);
    expect(find.text('Syarat kata sandi'), findsOneWidget);

    final pwFields = find.byType(TextFormField);
    await tester.enterText(pwFields.at(0), 'NewPass123');
    await tester.enterText(pwFields.at(1), 'NewPass123');
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Simpan & Masuk'));
    await tester.tap(find.text('Simpan & Masuk'));
    await tester.pumpAndSettle();

    // Automatically signed in to Dashboard
    expect(tester.takeException(), isNull);
    expect(find.text('Dashboard Keuangan'), findsOneWidget);

    // Verify Profil Akun desktop layout
    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();
    expect(find.text('Profil Akun'), findsOneWidget);
    expect(find.text('Kania Salsabila'), findsOneWidget);
    expect(find.text('+62 812-****-5678'), findsOneWidget);
    expect(find.text('Edit Profil'), findsOneWidget);
    expect(find.text('Keluar dari Akun'), findsOneWidget);
    expect(find.textContaining('#111315'), findsNothing);
    expect(find.textContaining('NIM'), findsNothing);

    // Recovered password persists: logout -> login again with it.
    await tester.pump(const Duration(seconds: 7));
    await tester.pumpAndSettle();
    await _logoutViaUi(tester);
    expect(find.text('Masuk ke Ini Saku'), findsOneWidget);
    await _loginViaUi(
      tester,
      identifier: StorageService.defaultUserEmail,
      password: 'NewPass123',
    );
    expect(tester.takeException(), isNull);
    expect(find.text('Dashboard Keuangan'), findsOneWidget);
  });

  testWidgets('Seeded login validates CAPTCHA and loads iPhone Burgundy data',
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

    final captcha = _readCaptchaCode(tester);
    final loginFields = find.byType(TextFormField);
    await tester.enterText(loginFields.at(0), StorageService.defaultUserEmail);
    await tester.enterText(
      loginFields.at(1),
      StorageService.defaultUserPassword,
    );
    // Enter wrong CAPTCHA first -> validation blocks login
    await tester.enterText(loginFields.at(2), 'WRONG');
    await tester.ensureVisible(find.text('Masuk'));
    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();
    expect(find.text('Kode CAPTCHA tidak sesuai.'), findsOneWidget);

    // Enter correct CAPTCHA -> logs in
    await tester.enterText(loginFields.at(2), captcha);
    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();

    expect(find.text('Halo, Kania'), findsOneWidget);
    expect(find.text('Rp 24.500.000'), findsOneWidget);
    expect(find.text('Target Utama • iPhone Burgundy'), findsOneWidget);

    await tester.tap(find.text('Riwayat'));
    await tester.pumpAndSettle();
    expect(find.text('Setoran Nabung iPhone Burgundy'), findsOneWidget);

    await tester.tap(find.text('Target'));
    await tester.pumpAndSettle();
    expect(find.text('iPhone Burgundy'), findsOneWidget);
    expect(find.text('Dana Darurat'), findsOneWidget);
    expect(find.text('Liburan Akhir Tahun'), findsOneWidget);
    expect(find.text('Rp 17.200.000'), findsOneWidget);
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
