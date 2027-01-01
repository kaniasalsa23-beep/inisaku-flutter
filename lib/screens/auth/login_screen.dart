import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/theme_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/wallet_badge.dart';
import 'account_recovery_screen.dart';
import 'auth_split_layout.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  static const String _captchaAlphabet = '23456789ABCDEFGHJKLMNPQRSTUVWXYZ';

  final _formKey = GlobalKey<FormState>();
  final _identifierController = TextEditingController();
  final _passwordController = TextEditingController();
  final _captchaController = TextEditingController();
  final Random _random = Random();

  bool _obscurePassword = true;
  bool _submitting = false;
  late String _captchaCode;

  @override
  void initState() {
    super.initState();
    _captchaCode = _generateCaptcha();
  }

  String _generateCaptcha() {
    final chars = List.generate(
      5,
      (_) => _captchaAlphabet[_random.nextInt(_captchaAlphabet.length)],
    );
    return chars.join();
  }

  void _refreshCaptcha() {
    setState(() {
      _captchaCode = _generateCaptcha();
      _captchaController.clear();
    });
  }

  /// Displays the 5-character CAPTCHA code with spaced grouping like `7K M4 P`.
  String get _formattedCaptcha {
    if (_captchaCode.length != 5) return _captchaCode;
    return '${_captchaCode.substring(0, 2)} ${_captchaCode.substring(2, 4)} ${_captchaCode.substring(4)}';
  }

  @override
  void dispose() {
    _identifierController.dispose();
    _passwordController.dispose();
    _captchaController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (_submitting) return;
    FocusManager.instance.primaryFocus?.unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _submitting = true);
    final auth = context.read<AuthProvider>();
    final ok = await auth.login(
      identifier: _identifierController.text,
      password: _passwordController.text,
    );
    if (!mounted) return;
    setState(() {
      _submitting = false;
      if (!ok) {
        _captchaCode = _generateCaptcha();
        _captchaController.clear();
      }
    });
  }

  void _goToRegister() {
    FocusManager.instance.primaryFocus?.unfocus();
    context.read<AuthProvider>().clearError();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const RegisterScreen(),
      ),
    );
  }

  void _goToForgotPassword() {
    FocusManager.instance.primaryFocus?.unfocus();
    context.read<AuthProvider>().clearError();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const AccountRecoveryScreen(),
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
                        vertical: 24,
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
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.5,
                                color: c.text,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Catat arus kas harian dengan cepat & rapi',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w400,
                                color: c.sub,
                              ),
                            ),
                            const SizedBox(height: 24),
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
    final inputFill = isDesktop ? (c.isDark ? const Color(0xFF16191D) : c.inner) : c.card;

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
                fontWeight: FontWeight.w800,
                letterSpacing: -0.4,
                color: c.text,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Masuk dengan email atau nomor WhatsApp.',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w400,
                color: c.sub,
              ),
            ),
            const SizedBox(height: 16),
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
            'Email/Nomor WhatsApp',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: c.sub,
            ),
          ),
          const SizedBox(height: 6),
          TextFormField(
            controller: _identifierController,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            onChanged: (_) => auth.clearError(),
            decoration: InputDecoration(
              filled: true,
              fillColor: inputFill,
              hintText: 'email@inisaku.id atau 0812...',
              prefixIcon: Icon(
                Icons.mail_outline_rounded,
                size: 17,
                color: c.sub,
              ),
            ),
            validator: (value) {
              final v = value?.trim() ?? '';
              if (v.isEmpty) {
                return 'Email atau nomor WhatsApp wajib diisi.';
              }
              if (v.contains('@')) {
                if (!v.contains('.')) return 'Format email tidak valid.';
                return null;
              }
              final digits = AuthProvider.normalizePhone(v);
              if (digits.length < 8 || digits.length > 14) {
                return 'Masukkan email atau nomor WhatsApp yang valid.';
              }
              return null;
            },
          ),
          const SizedBox(height: 14),
          Text(
            'Kata Sandi',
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
            textInputAction: TextInputAction.next,
            onChanged: (_) => auth.clearError(),
            decoration: InputDecoration(
              filled: true,
              fillColor: inputFill,
              hintText: 'Masukkan kata sandi',
              prefixIcon: Icon(
                Icons.lock_outline_rounded,
                size: 17,
                color: c.sub,
              ),
              suffixIcon: IconButton(
                tooltip: _obscurePassword
                    ? 'Tampilkan kata sandi'
                    : 'Sembunyikan kata sandi',
                onPressed: () =>
                    setState(() => _obscurePassword = !_obscurePassword),
                icon: Icon(
                  _obscurePassword
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  size: 17,
                  color: c.sub,
                ),
              ),
            ),
            validator: (value) {
              if ((value ?? '').isEmpty) return 'Kata sandi wajib diisi.';
              if ((value ?? '').length < 6) {
                return 'Kata sandi minimal 6 karakter.';
              }
              return null;
            },
          ),
          const SizedBox(height: 6),
          Align(
            alignment: Alignment.centerRight,
            child: InkWell(
              onTap: _goToForgotPassword,
              borderRadius: BorderRadius.circular(6),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
                child: Text(
                  'Lupa Kata Sandi?',
                  style: TextStyle(
                    fontSize: isDesktop ? 12 : 12.5,
                    fontWeight: FontWeight.w700,
                    color: c.income,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'CAPTCHA',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: c.text,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: _VisualCaptchaBox(
                  code: _formattedCaptcha,
                  height: isDesktop ? 44 : 46,
                ),
              ),
              const SizedBox(width: 8),
              Tooltip(
                message: 'Muat ulang CAPTCHA',
                child: InkWell(
                  onTap: _refreshCaptcha,
                  borderRadius: BorderRadius.circular(AppRadius.control),
                  child: Container(
                    width: isDesktop ? 44 : 46,
                    height: isDesktop ? 44 : 46,
                    decoration: BoxDecoration(
                      color: c.card,
                      borderRadius: BorderRadius.circular(AppRadius.control),
                      border: Border.all(color: c.border),
                    ),
                    child: Icon(
                      Icons.refresh_rounded,
                      size: 18,
                      color: c.sub,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: _captchaController,
            textCapitalization: TextCapitalization.characters,
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => _handleLogin(),
            onChanged: (_) => auth.clearError(),
            decoration: InputDecoration(
              filled: true,
              fillColor: inputFill,
              hintText: 'Masukkan kode CAPTCHA',
            ),
            validator: (value) {
              final cleaned =
                  (value ?? '').replaceAll(RegExp(r'\s+'), '').toUpperCase();
              if (cleaned.isEmpty) return 'Kode CAPTCHA wajib diisi.';
              if (cleaned != _captchaCode) {
                return 'Kode CAPTCHA tidak sesuai.';
              }
              return null;
            },
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Icon(
                Icons.verified_user_outlined,
                size: 15,
                color: c.gold,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Dilindungi keamanan ganda & OTP',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: c.sub,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: isDesktop ? 46 : 48,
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
                        Icon(Icons.arrow_forward_rounded, size: 17),
                      ],
                    ),
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                'Belum punya akun? ',
                style: TextStyle(
                  fontSize: 12.5,
                  color: c.sub,
                ),
              ),
              GestureDetector(
                onTap: _goToRegister,
                child: Text(
                  'Daftar Sekarang',
                  style: TextStyle(
                    fontSize: 12.5,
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

class _VisualCaptchaBox extends StatelessWidget {
  final String code;
  final double height;

  const _VisualCaptchaBox({
    required this.code,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.sakuColors;

    return Semantics(
      label: 'Kode CAPTCHA: $code',
      child: Container(
        height: height,
        decoration: BoxDecoration(
          color: c.inner,
          borderRadius: BorderRadius.circular(AppRadius.control),
          border: Border.all(color: c.border),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.control - 1),
          child: CustomPaint(
            painter: _CaptchaNoisePainter(
              lineColor: c.border.withValues(alpha: 0.75),
              accentColor: c.gold.withValues(alpha: 0.14),
              seed: code.hashCode,
            ),
            child: Center(
              child: Text(
                code,
                style: AppTheme.tabular(
                  TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 3.2,
                    color: c.gold,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CaptchaNoisePainter extends CustomPainter {
  final Color lineColor;
  final Color accentColor;
  final int seed;

  const _CaptchaNoisePainter({
    required this.lineColor,
    required this.accentColor,
    required this.seed,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rng = Random(seed);
    final linePaint = Paint()
      ..color = lineColor
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    for (int i = 0; i < 4; i++) {
      final path = Path()
        ..moveTo(0, rng.nextDouble() * size.height)
        ..quadraticBezierTo(
          size.width * 0.5,
          rng.nextDouble() * size.height,
          size.width,
          rng.nextDouble() * size.height,
        );
      canvas.drawPath(path, linePaint);
    }

    final dotPaint = Paint()..color = accentColor;
    for (int i = 0; i < 18; i++) {
      canvas.drawCircle(
        Offset(
          rng.nextDouble() * size.width,
          rng.nextDouble() * size.height,
        ),
        1.2 + rng.nextDouble() * 1.4,
        dotPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _CaptchaNoisePainter oldDelegate) {
    return oldDelegate.seed != seed ||
        oldDelegate.lineColor != lineColor ||
        oldDelegate.accentColor != accentColor;
  }
}
