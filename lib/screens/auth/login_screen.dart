import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/theme_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/wallet_badge.dart';
import 'auth_split_layout.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _submitting = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _submitting = true);
    final auth = context.read<AuthProvider>();
    await auth.login(
      email: _emailController.text,
      password: _passwordController.text,
    );
    if (mounted) {
      setState(() => _submitting = false);
    }
  }

  void _goToRegister() {
    context.read<AuthProvider>().clearError();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const RegisterScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.sakuColors;
    final themeProv = context.watch<ThemeProvider>();
    final auth = context.watch<AuthProvider>();
    final isDesktop = MediaQuery.sizeOf(context).width >= 768;

    return Scaffold(
      backgroundColor: c.bg,
      body: SafeArea(
        child: isDesktop
            ? AuthSplitLayout(
                headline: 'Kendalikan Arus Kas & Target Tabunganmu.',
                description:
                    'Pantau pemasukan, pengeluaran, kurs mata uang realtime, serta pertumbuhan tabungan dalam satu dashboard responsif.',
                features: const [
                  AuthFeatureItem(
                    icon: Icons.bar_chart_rounded,
                    title: 'Grafik Arus Kas 6 Bulan',
                    subtitle:
                        'Bandingkan pemasukan dan pengeluaran secara visual.',
                  ),
                  AuthFeatureItem(
                    icon: Icons.public_rounded,
                    title: 'Kurs Mata Uang API',
                    subtitle:
                        'Referensi nilai tukar USD, SGD, dan EUR langsung ke IDR.',
                    isGold: true,
                  ),
                  AuthFeatureItem(
                    icon: Icons.track_changes_outlined,
                    title: 'Target Tabungan Terukur',
                    subtitle:
                        'Lacak progres impian finansial dengan progress bar otomatis.',
                  ),
                ],
                formCard: _buildForm(context, auth, isDesktop: true),
              )
            : Stack(
                children: [
                  Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 28,
                      ),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 390),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const WalletBadge(size: 68, large: true),
                            const SizedBox(height: 12),
                            Text(
                              'Ini Saku',
                              style: TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.w700,
                                color: c.text,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Catat arus kas harian dengan cepat & rapi',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: c.sub,
                              ),
                            ),
                            const SizedBox(height: 28),
                            _buildForm(context, auth, isDesktop: false),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 12,
                    right: 16,
                    child: SakuIconButton(
                      icon: themeProv.isDarkMode
                          ? Icons.wb_sunny_outlined
                          : Icons.dark_mode_outlined,
                      iconColor: themeProv.isDarkMode ? c.gold : c.text,
                      onTap: themeProv.toggleTheme,
                      tooltip: 'Ganti Tema',
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildForm(
    BuildContext context,
    AuthProvider auth, {
    required bool isDesktop,
  }) {
    final c = context.sakuColors;

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (isDesktop) ...[
            Text(
              'Masuk ke Ini Saku',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: c.text,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Masukkan email dan password akunmu.',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: c.sub,
              ),
            ),
            const SizedBox(height: 20),
          ],
          if (auth.errorMessage != null) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.expenseRed.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(AppRadius.control),
                border: Border.all(
                  color: AppColors.expenseRed.withValues(alpha: 0.4),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.error_outline_rounded,
                    size: 16,
                    color: AppColors.expenseRed,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      auth.errorMessage!,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.expenseRed,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
          ],
          Text(
            'Email',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: c.sub,
            ),
          ),
          const SizedBox(height: 6),
          TextFormField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            onChanged: (_) => auth.clearError(),
            decoration: InputDecoration(
              hintText: 'nama@email.com',
              prefixIcon: Icon(Icons.mail_outline_rounded, size: 18, color: c.sub),
            ),
            validator: (value) {
              final v = value?.trim() ?? '';
              if (v.isEmpty) return 'Email wajib diisi.';
              if (!v.contains('@') || !v.contains('.')) {
                return 'Format email tidak valid.';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          Text(
            'Password',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: c.sub,
            ),
          ),
          const SizedBox(height: 6),
          TextFormField(
            controller: _passwordController,
            obscureText: _obscurePassword,
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => _handleLogin(),
            onChanged: (_) => auth.clearError(),
            decoration: InputDecoration(
              hintText: 'Masukkan password',
              prefixIcon: Icon(Icons.lock_outline_rounded, size: 18, color: c.sub),
              suffixIcon: IconButton(
                onPressed: () =>
                    setState(() => _obscurePassword = !_obscurePassword),
                icon: Icon(
                  _obscurePassword
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  size: 18,
                  color: c.sub,
                ),
              ),
            ),
            validator: (value) {
              if ((value ?? '').isEmpty) return 'Password wajib diisi.';
              if ((value ?? '').length < 6) {
                return 'Password minimal 6 karakter.';
              }
              return null;
            },
          ),
          const SizedBox(height: 22),
          SizedBox(
            height: 48,
            child: ElevatedButton(
              onPressed: _submitting ? null : _handleLogin,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.dollarLime,
                foregroundColor: AppColors.darkBg,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.control),
                ),
              ),
              child: _submitting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.darkBg,
                      ),
                    )
                  : const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Masuk',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(width: 8),
                        Icon(Icons.arrow_forward_rounded, size: 18),
                      ],
                    ),
            ),
          ),
          const SizedBox(height: 20),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                'Belum punya akun? ',
                style: TextStyle(
                  fontSize: 13,
                  color: c.sub,
                ),
              ),
              GestureDetector(
                onTap: _goToRegister,
                child: Text(
                  'Daftar Sekarang',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: c.income,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
