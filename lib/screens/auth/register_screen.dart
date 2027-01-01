import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/theme_provider.dart';
import '../../theme/app_theme.dart';
import '../../utils/safe_dialog.dart';
import '../../widgets/wallet_badge.dart';
import 'auth_split_layout.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _submitting = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    if (_submitting) return;
    FocusManager.instance.primaryFocus?.unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _submitting = true);
    final auth = context.read<AuthProvider>();
    final navigator = Navigator.of(context);
    final thisRoute = ModalRoute.of(context);
    final registeredEmail = _emailController.text.trim().toLowerCase();

    final ok = await auth.register(
      name: _nameController.text,
      email: _emailController.text,
      phone: _phoneController.text,
      password: _passwordController.text,
      autoSignIn: false,
    );
    if (!mounted) return;
    setState(() => _submitting = false);
    if (ok) {
      FocusManager.instance.primaryFocus?.unfocus();
      if (navigator.canPop()) {
        navigator.pop();
        // Switch the root (Login -> Dashboard) only after this route is gone.
        if (thisRoute != null) await waitUntilRouteDismissed(thisRoute);
      }
      await auth.activateUserByEmailOrPhone(email: registeredEmail);
    }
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
                headline: 'Mulai Kebiasaan Finansial yang Lebih Terarah.',
                description:
                    'Buat akun gratis untuk mengelola catatan keuangan pribadi dengan tampilan Mobile dan Desktop yang responsif.',
                features: const [
                  AuthFeatureItem(
                    icon: Icons.smartphone_rounded,
                    title: 'Tema Malam & Siang',
                    subtitle: 'Kontras tinggi yang nyaman digunakan kapan saja.',
                  ),
                  AuthFeatureItem(
                    icon: Icons.pie_chart_outline_rounded,
                    title: 'Pantau Arus Kas & Target',
                    subtitle:
                        'Visualisasi grafik bulanan dan progres tabungan otomatis.',
                    isGold: true,
                  ),
                  AuthFeatureItem(
                    icon: Icons.verified_user_outlined,
                    title: 'Pencatatan Rapi & Cepat',
                    subtitle:
                        'Filter riwayat transaksi berdasarkan kategori dalam hitungan detik.',
                  ),
                ],
                formCard: _buildForm(context, auth, isDesktop: true),
              )
            : SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 20,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 390),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            SakuIconButton(
                              icon: Icons.chevron_left_rounded,
                              onTap: () {
                                auth.clearError();
                                Navigator.of(context).pop();
                              },
                              tooltip: 'Kembali',
                            ),
                            Text(
                              'Registrasi Akun',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: c.sub,
                              ),
                            ),
                            SakuIconButton(
                              icon: themeProv.isDarkMode
                                  ? Icons.wb_sunny_outlined
                                  : Icons.dark_mode_outlined,
                              iconColor:
                                  themeProv.isDarkMode ? c.gold : c.text,
                              onTap: themeProv.toggleTheme,
                              tooltip: 'Ganti Tema',
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        Text(
                          'Buat Akun Baru',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: c.text,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Mulai kelola pemasukan, pengeluaran, dan target tabungan.',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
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
              'Buat Akun Baru',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: c.text,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Lengkapi data diri untuk mendaftar.',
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
            'Nama Lengkap',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: c.sub,
            ),
          ),
          const SizedBox(height: 6),
          TextFormField(
            controller: _nameController,
            textInputAction: TextInputAction.next,
            textCapitalization: TextCapitalization.words,
            onChanged: (_) => auth.clearError(),
            decoration: InputDecoration(
              hintText: 'Masukkan nama lengkap',
              prefixIcon:
                  Icon(Icons.person_outline_rounded, size: 18, color: c.sub),
            ),
            validator: (value) {
              if ((value?.trim() ?? '').isEmpty) {
                return 'Nama lengkap wajib diisi.';
              }
              if ((value?.trim() ?? '').length < 3) {
                return 'Nama minimal 3 karakter.';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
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
              prefixIcon:
                  Icon(Icons.mail_outline_rounded, size: 18, color: c.sub),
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
          const SizedBox(height: 14),
          Text(
            'Nomor WhatsApp',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: c.sub,
            ),
          ),
          const SizedBox(height: 6),
          TextFormField(
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.next,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9+\s-]')),
            ],
            onChanged: (_) => auth.clearError(),
            style: AppTheme.tabular(
              TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: c.text,
              ),
            ),
            decoration: InputDecoration(
              hintText: '812 3456 5678',
              prefixIcon: Padding(
                padding: const EdgeInsets.only(left: 14, right: 10),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.phone_outlined, size: 17, color: c.sub),
                    const SizedBox(width: 8),
                    Text(
                      '+62',
                      style: AppTheme.tabular(
                        TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: c.text,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(width: 1, height: 20, color: c.border),
                  ],
                ),
              ),
              prefixIconConstraints:
                  const BoxConstraints(minWidth: 0, minHeight: 0),
            ),
            validator: (value) {
              final digits = AuthProvider.normalizePhone(value ?? '');
              if (digits.isEmpty) return 'Nomor WhatsApp wajib diisi.';
              if (digits.length < 8 || digits.length > 14) {
                return 'Masukkan nomor WhatsApp yang valid (8–14 digit).';
              }
              return null;
            },
          ),
          const SizedBox(height: 14),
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
            onFieldSubmitted: (_) => _handleRegister(),
            onChanged: (_) => auth.clearError(),
            decoration: InputDecoration(
              hintText: 'Minimal 8 karakter',
              prefixIcon:
                  Icon(Icons.lock_outline_rounded, size: 18, color: c.sub),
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
              if ((value ?? '').length < 8) {
                return 'Password minimal 8 karakter.';
              }
              return null;
            },
          ),
          const SizedBox(height: 22),
          SizedBox(
            height: 48,
            child: ElevatedButton(
              onPressed: _submitting ? null : _handleRegister,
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
                          'Daftar',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(width: 8),
                        Icon(Icons.check_rounded, size: 18),
                      ],
                    ),
            ),
          ),
          const SizedBox(height: 22),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                'Sudah punya akun? ',
                style: TextStyle(
                  fontSize: 13,
                  color: c.sub,
                ),
              ),
              GestureDetector(
                onTap: () {
                  auth.clearError();
                  Navigator.of(context).pop();
                },
                child: Text(
                  'Masuk',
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
