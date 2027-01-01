import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../theme/app_theme.dart';
import '../../utils/safe_dialog.dart';
import 'auth_split_layout.dart';

class AccountRecoveryScreen extends StatefulWidget {
  const AccountRecoveryScreen({super.key});

  @override
  State<AccountRecoveryScreen> createState() => _AccountRecoveryScreenState();
}

class _AccountRecoveryScreenState extends State<AccountRecoveryScreen> {
  final _step1FormKey = GlobalKey<FormState>();
  final _step3FormKey = GlobalKey<FormState>();

  final _phoneController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  final List<TextEditingController> _otpControllers =
      List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _otpFocusNodes = List.generate(6, (_) => FocusNode());

  final Random _random = Random();

  int _step = 0; // 0 = Lupa Sandi, 1 = Verifikasi OTP WA, 2 = Sandi Baru
  bool _submitting = false;
  bool _obscureNew = true;
  bool _obscureConfirm = true;

  String _phoneDigits = '';
  String _generatedOtp = '';
  String? _inlineError;

  Timer? _resendTimer;
  int _secondsRemaining = 0;

  void _onFocusOrTextChanged() {
    if (mounted) setState(() {});
  }

  @override
  void initState() {
    super.initState();
    for (final node in _otpFocusNodes) {
      node.addListener(_onFocusOrTextChanged);
    }
    _newPasswordController.addListener(_onFocusOrTextChanged);
  }

  @override
  void dispose() {
    _resendTimer?.cancel();
    _newPasswordController.removeListener(_onFocusOrTextChanged);
    for (final n in _otpFocusNodes) {
      n.removeListener(_onFocusOrTextChanged);
      n.dispose();
    }
    _phoneController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    for (final c in _otpControllers) {
      c.dispose();
    }
    super.dispose();
  }

  bool get _hasMinLength => _newPasswordController.text.length >= 8;
  bool get _hasUppercase =>
      RegExp(r'[A-Z]').hasMatch(_newPasswordController.text);
  bool get _hasNumber => RegExp(r'[0-9]').hasMatch(_newPasswordController.text);

  String get _otpValue => _otpControllers.map((c) => c.text).join();

  String get _formattedTimer {
    final m = (_secondsRemaining ~/ 60).toString().padLeft(2, '0');
    final s = (_secondsRemaining % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  void _startTimer() {
    _resendTimer?.cancel();
    setState(() => _secondsRemaining = 59);
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_secondsRemaining <= 1) {
        timer.cancel();
        setState(() => _secondsRemaining = 0);
      } else {
        setState(() => _secondsRemaining -= 1);
      }
    });
  }

  String _createOtpCode() {
    return (100000 + _random.nextInt(900000)).toString();
  }

  void _clearOtpInputs() {
    for (final c in _otpControllers) {
      c.clear();
    }
  }

  void _showOtpSnackBar(String otp) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 6),
        backgroundColor: AppColors.darkCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.control),
          side: const BorderSide(color: AppColors.bullionGold),
        ),
        content: Text(
          'Kode OTP dikirim ke WhatsApp (simulasi: $otp)',
          style: AppTheme.tabular(
            const TextStyle(
              color: AppColors.darkText,
              fontWeight: FontWeight.w600,
              fontSize: 12.5,
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _handleSendOtp() async {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _inlineError = null);
    if (!(_step1FormKey.currentState?.validate() ?? false)) return;

    setState(() => _submitting = true);
    final auth = context.read<AuthProvider>();
    final digits = AuthProvider.normalizePhone(_phoneController.text);
    final user = await auth.findUserByPhone(digits);

    if (!mounted) return;
    setState(() => _submitting = false);

    if (user == null) {
      setState(() {
        _inlineError = 'Nomor WhatsApp belum terdaftar pada akun Ini Saku.';
      });
      return;
    }

    final otp = _createOtpCode();
    _clearOtpInputs();
    setState(() {
      _phoneDigits = digits;
      _generatedOtp = otp;
      _step = 1;
    });
    _startTimer();
    _showOtpSnackBar(otp);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _otpFocusNodes.first.requestFocus();
    });
  }

  void _handleResendOtp() {
    if (_secondsRemaining > 0) return;
    final otp = _createOtpCode();
    _clearOtpInputs();
    setState(() {
      _generatedOtp = otp;
      _inlineError = null;
    });
    _startTimer();
    _showOtpSnackBar(otp);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _otpFocusNodes.first.requestFocus();
    });
  }

  void _handleVerifyOtp() {
    FocusManager.instance.primaryFocus?.unfocus();
    final entered = _otpValue;
    if (entered.length != 6) {
      setState(() => _inlineError = 'Masukkan 6 digit kode OTP.');
      return;
    }
    if (entered != _generatedOtp) {
      setState(() => _inlineError = 'Kode OTP tidak sesuai. Coba periksa kembali.');
      return;
    }
    _resendTimer?.cancel();
    setState(() {
      _inlineError = null;
      _step = 2;
    });
  }

  Future<void> _handleSaveNewPassword() async {
    if (_submitting) return;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _inlineError = null);
    if (!(_step3FormKey.currentState?.validate() ?? false)) return;

    if (!_hasMinLength || !_hasUppercase || !_hasNumber) {
      setState(() {
        _inlineError = 'Pastikan semua syarat kata sandi telah terpenuhi.';
      });
      return;
    }

    setState(() => _submitting = true);
    final auth = context.read<AuthProvider>();
    final messenger = ScaffoldMessenger.maybeOf(context);
    final navigator = Navigator.of(context);
    final thisRoute = ModalRoute.of(context);
    final savedPhone = _phoneDigits;

    // Persist password first without switching root widget while this route is mounted.
    final ok = await auth.resetPasswordByPhone(
      rawPhone: savedPhone,
      newPassword: _newPasswordController.text,
      autoSignIn: false,
    );

    if (!mounted) return;
    setState(() => _submitting = false);

    if (!ok) {
      setState(() {
        _inlineError = auth.errorMessage ?? 'Gagal menyimpan kata sandi baru.';
      });
      return;
    }

    // Pop recovery route back to root first, then activate session on the next frame.
    FocusManager.instance.primaryFocus?.unfocus();
    navigator.popUntil((route) => route.isFirst);

    messenger?.hideCurrentSnackBar();
    messenger?.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.darkCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.control),
          side: const BorderSide(color: AppColors.dollarLime),
        ),
        content: const Text(
          'Kata sandi berhasil diperbarui.',
          style: TextStyle(
            color: AppColors.darkText,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );

    // Activate the session (Login -> Dashboard) only after this route is gone.
    if (thisRoute != null) await waitUntilRouteDismissed(thisRoute);
    await auth.activateUserByEmailOrPhone(phone: savedPhone);
  }

  void _handleBack() {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _inlineError = null);
    if (_step == 0) {
      Navigator.of(context).pop();
    } else {
      setState(() => _step -= 1);
    }
  }

  void _onOtpDigitChanged(int index, String value) {
    setState(() => _inlineError = null);
    if (value.length > 1) {
      // Handle pasting multiple digits across boxes
      final digitsOnly = value.replaceAll(RegExp(r'\D'), '');
      for (int i = 0; i < digitsOnly.length && (index + i) < 6; i++) {
        _otpControllers[index + i].text = digitsOnly[i];
      }
      final nextIdx = (index + digitsOnly.length).clamp(0, 5);
      _otpFocusNodes[nextIdx].requestFocus();
      return;
    }
    if (value.isNotEmpty && index < 5) {
      _otpFocusNodes[index + 1].requestFocus();
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final c = context.sakuColors;
    final isDesktop = MediaQuery.sizeOf(context).width >= 768;

    return Scaffold(
      backgroundColor: c.bg,
      body: SafeArea(
        child: isDesktop
            ? AuthSplitLayout(
                eyebrowIcon: Icons.verified_user_outlined,
                eyebrowText: 'KEAMANAN AKUN',
                headline: 'Pulihkan akses\nke akunmu.',
                description:
                    'Verifikasi nomor WhatsApp dan atur sandi baru dalam tiga langkah.',
                bottomWidget: _DesktopVerticalStepper(currentStep: _step),
                formCard: _buildStepCard(context, isDesktop: true),
              )
            : SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 14,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 390),
                    child: _buildMobileBody(context),
                  ),
                ),
              ),
      ),
    );
  }

  Widget _buildMobileBody(BuildContext context) {
    final c = context.sakuColors;
    final headerTitles = ['Pemulihan Akun', 'Verifikasi OTP', 'Sandi Baru'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            InkWell(
              onTap: _handleBack,
              borderRadius: BorderRadius.circular(AppRadius.control),
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: c.card,
                  borderRadius: BorderRadius.circular(AppRadius.control),
                  border: Border.all(color: c.border),
                ),
                child: Icon(
                  Icons.chevron_left_rounded,
                  size: 20,
                  color: c.text,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              headerTitles[_step],
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: c.text,
              ),
            ),
          ],
        ),
        const SizedBox(height: 22),
        _buildProgressBar(context),
        const SizedBox(height: 20),
        _buildMobileIconBadge(context),
        const SizedBox(height: 14),
        _buildStepContent(context, isDesktop: false),
      ],
    );
  }

  Widget _buildMobileIconBadge(BuildContext context) {
    final c = context.sakuColors;
    final icons = [
      Icons.lock_reset_rounded,
      Icons.mark_chat_read_outlined,
      Icons.key_rounded,
    ];
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: c.gold.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(AppRadius.control),
          border: Border.all(color: c.gold.withValues(alpha: 0.35)),
        ),
        child: Icon(icons[_step], size: 22, color: c.gold),
      ),
    );
  }

  Widget _buildStepCard(BuildContext context, {required bool isDesktop}) {
    final c = context.sakuColors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: InkWell(
            onTap: _handleBack,
            borderRadius: BorderRadius.circular(10),
            child: Container(
              height: 32,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: c.inner,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: c.border),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.chevron_left_rounded, size: 16, color: c.sub),
                  const SizedBox(width: 4),
                  Text(
                    'Kembali',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: c.sub,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        _buildProgressBar(context),
        const SizedBox(height: 16),
        _buildStepContent(context, isDesktop: isDesktop),
      ],
    );
  }

  Widget _buildProgressBar(BuildContext context) {
    final c = context.sakuColors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'LANGKAH ${_step + 1} DARI 3',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.7,
            color: c.gold,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: List.generate(3, (index) {
            final Color color;
            if (index == _step) {
              color = AppColors.dollarLime;
            } else if (index < _step) {
              color = AppColors.dollarLime.withValues(alpha: 0.45);
            } else {
              color = c.border;
            }
            return Expanded(
              child: Container(
                height: 3,
                margin: EdgeInsets.only(right: index < 2 ? 6 : 0),
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildStepContent(BuildContext context, {required bool isDesktop}) {
    switch (_step) {
      case 0:
        return _buildStep1Phone(context, isDesktop: isDesktop);
      case 1:
        return _buildStep2Otp(context, isDesktop: isDesktop);
      default:
        return _buildStep3NewPassword(context, isDesktop: isDesktop);
    }
  }

  Widget _buildErrorBanner(String message) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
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
              message,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: AppColors.expenseRed,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStep1Phone(BuildContext context, {required bool isDesktop}) {
    final c = context.sakuColors;

    return Form(
      key: _step1FormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Lupa Sandi',
            style: TextStyle(
              fontSize: isDesktop ? 24 : 28,
              fontWeight: FontWeight.w800,
              height: 1.15,
              letterSpacing: -0.5,
              color: c.text,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Masukkan nomor WhatsApp yang terdaftar di akun Ini Saku.',
            style: TextStyle(
              fontSize: isDesktop ? 13 : 13.5,
              height: 1.48,
              color: c.sub,
            ),
          ),
          const SizedBox(height: 18),
          if (_inlineError != null) _buildErrorBanner(_inlineError!),
          Text(
            'Nomor WhatsApp',
            style: TextStyle(
              fontSize: isDesktop ? 12 : 12.5,
              fontWeight: FontWeight.w700,
              color: c.text,
            ),
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.done,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9+\s-]')),
            ],
            onFieldSubmitted: (_) => _handleSendOtp(),
            onChanged: (_) {
              if (_inlineError != null) setState(() => _inlineError = null);
            },
            style: AppTheme.tabular(
              TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: c.text,
              ),
            ),
            decoration: InputDecoration(
              filled: true,
              fillColor: c.inner,
              hintText: '812 3456 5678',
              prefixIcon: Padding(
                padding: const EdgeInsets.only(left: 14, right: 10),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.phone_outlined, size: 16, color: c.sub),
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
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: c.gold.withValues(alpha: 0.07),
              borderRadius: BorderRadius.circular(AppRadius.control),
              border: Border.all(color: c.gold.withValues(alpha: 0.3)),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.chat_bubble_outline_rounded,
                  size: 15,
                  color: c.gold,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Kode OTP 6 digit akan dikirim ke WhatsApp.',
                    style: TextStyle(
                      fontSize: isDesktop ? 12 : 12.5,
                      fontWeight: FontWeight.w500,
                      color: c.text,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          _buildPrimaryCta(
            label: 'Kirim Kode OTP',
            icon: Icons.arrow_forward_rounded,
            height: isDesktop ? 46 : 48,
            onPressed: _submitting ? null : _handleSendOtp,
          ),
        ],
      ),
    );
  }

  Widget _buildStep2Otp(BuildContext context, {required bool isDesktop}) {
    final c = context.sakuColors;
    final masked = AuthProvider.maskPhone(_phoneDigits);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Verifikasi OTP WA',
          style: TextStyle(
            fontSize: isDesktop ? 24 : 28,
            fontWeight: FontWeight.w800,
            height: 1.15,
            letterSpacing: -0.5,
            color: c.text,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Masukkan kode 6 digit yang dikirim ke WhatsApp $masked.',
          style: TextStyle(
            fontSize: isDesktop ? 13 : 13.5,
            height: 1.48,
            color: c.sub,
          ),
        ),
        const SizedBox(height: 18),
        if (_inlineError != null) _buildErrorBanner(_inlineError!),
        Text(
          'Kode OTP',
          style: TextStyle(
            fontSize: isDesktop ? 12 : 12.5,
            fontWeight: FontWeight.w700,
            color: c.text,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: List.generate(6, (index) {
            final isFocused = _otpFocusNodes[index].hasFocus;
            final hasValue = _otpControllers[index].text.isNotEmpty;
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: index < 5 ? 8 : 0),
                child: SizedBox(
                  height: isDesktop ? 52 : 54,
                  child: Focus(
                    onKeyEvent: (node, event) {
                      if (event is KeyDownEvent &&
                          event.logicalKey == LogicalKeyboardKey.backspace &&
                          _otpControllers[index].text.isEmpty &&
                          index > 0) {
                        _otpFocusNodes[index - 1].requestFocus();
                        _otpControllers[index - 1].clear();
                        return KeyEventResult.handled;
                      }
                      return KeyEventResult.ignored;
                    },
                    child: TextField(
                      controller: _otpControllers[index],
                      focusNode: _otpFocusNodes[index],
                      textAlign: TextAlign.center,
                      keyboardType: TextInputType.number,
                      maxLength: 6,
                      cursorColor: AppColors.dollarLime,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      style: AppTheme.tabular(
                        TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: c.text,
                        ),
                      ),
                      onChanged: (v) => _onOtpDigitChanged(index, v),
                      decoration: InputDecoration(
                        counterText: '',
                        filled: true,
                        fillColor: c.inner,
                        hintText: isFocused || hasValue ? '' : '•',
                        hintStyle: TextStyle(
                          fontSize: 18,
                          color: c.muted,
                        ),
                        contentPadding: EdgeInsets.zero,
                        enabledBorder: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(AppRadius.control),
                          borderSide: BorderSide(
                            color: hasValue ? AppColors.dollarLime : c.border,
                            width: hasValue ? 1.5 : 1,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(AppRadius.control),
                          borderSide: const BorderSide(
                            color: AppColors.dollarLime,
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 14),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 12,
          runSpacing: 6,
          children: [
            if (_secondsRemaining > 0)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.schedule_rounded, size: 14, color: c.sub),
                  const SizedBox(width: 6),
                  Text(
                    'Kirim ulang $_formattedTimer',
                    style: AppTheme.tabular(
                      TextStyle(
                        fontSize: isDesktop ? 12 : 12.5,
                        color: c.sub,
                      ),
                    ),
                  ),
                ],
              )
            else
              InkWell(
                onTap: _handleResendOtp,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.refresh_rounded, size: 14, color: c.income),
                    const SizedBox(width: 5),
                    Text(
                      'Kirim ulang kode',
                      style: TextStyle(
                        fontSize: isDesktop ? 12 : 12.5,
                        fontWeight: FontWeight.w700,
                        color: c.income,
                      ),
                    ),
                  ],
                ),
              ),
            InkWell(
              onTap: () {
                _resendTimer?.cancel();
                setState(() {
                  _inlineError = null;
                  _step = 0;
                });
              },
              child: Text(
                'Ubah nomor WA',
                style: TextStyle(
                  fontSize: isDesktop ? 12 : 12.5,
                  fontWeight: FontWeight.w700,
                  color: c.income,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        _buildPrimaryCta(
          label: 'Verifikasi Kode',
          icon: Icons.arrow_forward_rounded,
          height: isDesktop ? 46 : 48,
          onPressed: _handleVerifyOtp,
        ),
      ],
    );
  }

  Widget _buildStep3NewPassword(
    BuildContext context, {
    required bool isDesktop,
  }) {
    final c = context.sakuColors;

    return Form(
      key: _step3FormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Sandi Baru',
            style: TextStyle(
              fontSize: isDesktop ? 24 : 28,
              fontWeight: FontWeight.w800,
              height: 1.15,
              letterSpacing: -0.5,
              color: c.text,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Buat kata sandi baru untuk kembali masuk ke akunmu.',
            style: TextStyle(
              fontSize: isDesktop ? 13 : 13.5,
              height: 1.48,
              color: c.sub,
            ),
          ),
          const SizedBox(height: 18),
          if (_inlineError != null) _buildErrorBanner(_inlineError!),
          Text(
            'Kata Sandi Baru',
            style: TextStyle(
              fontSize: isDesktop ? 12 : 12.5,
              fontWeight: FontWeight.w700,
              color: c.text,
            ),
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: _newPasswordController,
            obscureText: _obscureNew,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              filled: true,
              fillColor: c.inner,
              hintText: 'Masukkan kata sandi baru',
              prefixIcon:
                  Icon(Icons.lock_outline_rounded, size: 17, color: c.sub),
              suffixIcon: IconButton(
                onPressed: () => setState(() => _obscureNew = !_obscureNew),
                icon: Icon(
                  _obscureNew
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  size: 17,
                  color: c.sub,
                ),
              ),
            ),
            validator: (v) {
              final value = v ?? '';
              if (value.isEmpty) return 'Kata sandi baru wajib diisi.';
              if (value.length < 8) return 'Minimal 8 karakter.';
              if (!RegExp(r'[A-Z]').hasMatch(value)) {
                return 'Harus mengandung minimal 1 huruf besar.';
              }
              if (!RegExp(r'[0-9]').hasMatch(value)) {
                return 'Harus mengandung minimal 1 angka.';
              }
              return null;
            },
          ),
          const SizedBox(height: 14),
          Text(
            'Konfirmasi',
            style: TextStyle(
              fontSize: isDesktop ? 12 : 12.5,
              fontWeight: FontWeight.w700,
              color: c.text,
            ),
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: _confirmPasswordController,
            obscureText: _obscureConfirm,
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => _handleSaveNewPassword(),
            decoration: InputDecoration(
              filled: true,
              fillColor: c.inner,
              hintText: 'Ulangi kata sandi baru',
              prefixIcon:
                  Icon(Icons.lock_outline_rounded, size: 17, color: c.sub),
              suffixIcon: IconButton(
                onPressed: () =>
                    setState(() => _obscureConfirm = !_obscureConfirm),
                icon: Icon(
                  _obscureConfirm
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  size: 17,
                  color: c.sub,
                ),
              ),
            ),
            validator: (v) {
              if ((v ?? '').isEmpty) {
                return 'Konfirmasi kata sandi wajib diisi.';
              }
              if (v != _newPasswordController.text) {
                return 'Konfirmasi kata sandi tidak cocok.';
              }
              return null;
            },
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: isDesktop ? c.inner : c.card,
              borderRadius: BorderRadius.circular(AppRadius.control),
              border: Border.all(color: c.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Syarat kata sandi',
                  style: TextStyle(
                    fontSize: isDesktop ? 12 : 12.5,
                    fontWeight: FontWeight.w700,
                    color: c.text,
                  ),
                ),
                const SizedBox(height: 8),
                _PasswordRuleRow(
                  label: 'Minimal 8 karakter',
                  met: _hasMinLength,
                ),
                const SizedBox(height: 6),
                _PasswordRuleRow(
                  label: 'Minimal 1 huruf besar',
                  met: _hasUppercase,
                ),
                const SizedBox(height: 6),
                _PasswordRuleRow(
                  label: 'Minimal 1 angka',
                  met: _hasNumber,
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          _buildPrimaryCta(
            label: 'Simpan & Masuk',
            icon: Icons.check_rounded,
            height: isDesktop ? 46 : 48,
            onPressed: _submitting ? null : _handleSaveNewPassword,
          ),
        ],
      ),
    );
  }

  Widget _buildPrimaryCta({
    required String label,
    required IconData icon,
    required double height,
    required VoidCallback? onPressed,
  }) {
    return SizedBox(
      height: height,
      child: ElevatedButton(
        onPressed: onPressed,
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
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(icon, size: 17),
                ],
              ),
      ),
    );
  }
}

class _PasswordRuleRow extends StatelessWidget {
  final String label;
  final bool met;

  const _PasswordRuleRow({
    required this.label,
    required this.met,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.sakuColors;
    final activeColor = c.income;

    return Row(
      children: [
        Icon(
          Icons.check_rounded,
          size: 14,
          color: met ? activeColor : c.sub,
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: met ? FontWeight.w600 : FontWeight.w400,
            color: met ? activeColor : c.sub,
          ),
        ),
      ],
    );
  }
}

class _DesktopVerticalStepper extends StatelessWidget {
  final int currentStep;

  const _DesktopVerticalStepper({required this.currentStep});

  @override
  Widget build(BuildContext context) {
    const steps = [
      ('01', 'Nomor WhatsApp'),
      ('02', 'Verifikasi kode'),
      ('03', 'Sandi baru'),
    ];
    final c = context.sakuColors;

    return Column(
      children: List.generate(steps.length, (index) {
        final isActive = index == currentStep;
        final isDone = index < currentStep;

        return Container(
          height: 52,
          margin: EdgeInsets.only(bottom: index < 2 ? 10 : 0),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: isActive
                ? AppColors.dollarLime.withValues(alpha: 0.06)
                : c.card.withValues(alpha: 0.85),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isActive
                  ? AppColors.dollarLime.withValues(alpha: 0.45)
                  : c.border,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: isActive ? AppColors.dollarLime : c.inner,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: isActive ? AppColors.dollarLime : c.border,
                  ),
                ),
                alignment: Alignment.center,
                child: isDone
                    ? Icon(
                        Icons.check_rounded,
                        size: 14,
                        color: c.income,
                      )
                    : Text(
                        steps[index].$1,
                        style: AppTheme.tabular(
                          TextStyle(
                            fontSize: 12,
                            fontWeight:
                                isActive ? FontWeight.w800 : FontWeight.w700,
                            color: isActive ? AppColors.darkBg : c.sub,
                          ),
                        ),
                      ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  steps[index].$2,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                    color: isActive ? c.text : c.sub,
                  ),
                ),
              ),
              if (isActive)
                Text(
                  'Sedang berlangsung',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: c.income,
                  ),
                ),
            ],
          ),
        );
      }),
    );
  }
}
