import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'providers/currency_provider.dart';
import 'providers/finance_provider.dart';
import 'providers/theme_provider.dart';
import 'screens/auth/login_screen.dart';
import 'screens/dashboard/dashboard_screen.dart';
import 'screens/history/history_screen.dart';
import 'screens/profile/profile_screen.dart';
import 'screens/savings/savings_screen.dart';
import 'screens/transaction_form/transaction_form_screen.dart';
import 'services/currency_service.dart';
import 'services/storage_service.dart';
import 'theme/app_theme.dart';
import 'widgets/responsive_shell.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const IniSakuApp());
}

class IniSakuApp extends StatefulWidget {
  final StorageService? storageService;
  final CurrencyService? currencyService;

  const IniSakuApp({
    super.key,
    this.storageService,
    this.currencyService,
  });

  @override
  State<IniSakuApp> createState() => _IniSakuAppState();
}

class _IniSakuAppState extends State<IniSakuApp> {
  late final StorageService _storage;
  late final CurrencyService _currencyService;
  late final ThemeProvider _themeProvider;
  late final AuthProvider _authProvider;
  late final FinanceProvider _financeProvider;
  late final CurrencyProvider _currencyProvider;
  String? _lastSyncedEmail;

  @override
  void initState() {
    super.initState();
    _storage = widget.storageService ?? StorageService();
    _currencyService = widget.currencyService ?? CurrencyService(_storage);

    _themeProvider = ThemeProvider(_storage)..loadTheme();
    _authProvider = AuthProvider(_storage)..loadSession();
    _financeProvider = FinanceProvider(_storage);
    _currencyProvider = CurrencyProvider(_currencyService)..loadRates();

    _authProvider.addListener(_syncUserFinanceData);
  }

  void _syncUserFinanceData() {
    final nextEmail = _authProvider.currentUser?.email.toLowerCase();
    if (_lastSyncedEmail == nextEmail) return;
    _lastSyncedEmail = nextEmail;
    _financeProvider.loadForUser(nextEmail);
  }

  @override
  void dispose() {
    _authProvider.removeListener(_syncUserFinanceData);
    _themeProvider.dispose();
    _authProvider.dispose();
    _financeProvider.dispose();
    _currencyProvider.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: _themeProvider),
        ChangeNotifierProvider.value(value: _authProvider),
        ChangeNotifierProvider.value(value: _financeProvider),
        ChangeNotifierProvider.value(value: _currencyProvider),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProv, _) {
          return MaterialApp(
            title: 'Ini Saku',
            debugShowCheckedModeBanner: false,
            themeMode: themeProv.themeMode,
            theme: AppTheme.buildLight(),
            darkTheme: AppTheme.buildDark(),
            home: const _RootGate(),
          );
        },
      ),
    );
  }
}

class _RootGate extends StatelessWidget {
  const _RootGate();

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final c = context.sakuColors;

    if (auth.isLoading) {
      return Scaffold(
        backgroundColor: c.bg,
        body: const Center(
          child: CircularProgressIndicator(color: AppColors.dollarLime),
        ),
      );
    }

    if (!auth.isAuthenticated) {
      return const LoginScreen();
    }

    return const _MainShell();
  }
}

class _MainShell extends StatefulWidget {
  const _MainShell();

  @override
  State<_MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<_MainShell> {
  int _tabIndex = 0;

  void _selectTab(int idx) {
    if (_tabIndex == idx) return;
    setState(() => _tabIndex = idx);
  }

  @override
  Widget build(BuildContext context) {
    final finance = context.watch<FinanceProvider>();
    final currency = context.watch<CurrencyProvider>();

    final screens = [
      DashboardScreen(onNavigateTab: _selectTab),
      HistoryScreen(onAddTap: () => _selectTab(3)),
      const SavingsScreen(),
      TransactionFormScreen(
        onSaved: () => _selectTab(1),
        onCancel: () => _selectTab(0),
      ),
      const ProfileScreen(),
    ];

    return ResponsiveShell(
      currentIndex: _tabIndex,
      onTabSelected: _selectTab,
      isOnlineApi: currency.rates.isLive,
      transactionCount: finance.transactions.length,
      child: IndexedStack(
        index: _tabIndex,
        children: screens,
      ),
    );
  }
}
