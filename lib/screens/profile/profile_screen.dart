import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/theme_provider.dart';
import '../../theme/app_theme.dart';
import '../../utils/safe_dialog.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  String _initials(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'IS';
    if (parts.length == 1) {
      return parts.first.substring(0, parts.first.length >= 2 ? 2 : 1).toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  void _showSnack(ScaffoldMessengerState messenger, IniSakuColors c, String message) {
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: c.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.control),
          side: BorderSide(color: c.border),
        ),
        content: Text(
          message,
          style: TextStyle(
            color: c.text,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  void _showMessage(BuildContext context, String message) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    _showSnack(messenger, context.sakuColors, message);
  }

  Future<void> _confirmLogout(BuildContext context) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final c = context.sakuColors;
    final auth = context.read<AuthProvider>();
    final navigator = Navigator.of(context, rootNavigator: true);
    final confirmed = await showSafeDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: c.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.card),
          side: BorderSide(color: c.border),
        ),
        title: Text(
          'Keluar dari Akun?',
          style: TextStyle(color: c.text, fontWeight: FontWeight.w700),
        ),
        content: Text(
          'Sesi aktif Anda akan diakhiri dan kembali ke halaman masuk.',
          style: TextStyle(color: c.sub, fontSize: 13.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text('Batal', style: TextStyle(color: c.sub)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.expenseRed,
              foregroundColor: Colors.white,
              elevation: 0,
            ),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    // Dialog is fully dismissed at this point; drop any pushed routes before
    // swapping the root widget to the login screen.
    FocusManager.instance.primaryFocus?.unfocus();
    navigator.popUntil((route) => route.isFirst);
    await auth.logout();
  }

  Future<void> _openEditProfileDialog(
    BuildContext context,
    UserModel user,
  ) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final messenger = ScaffoldMessenger.maybeOf(context);
    final c = context.sakuColors;
    final auth = context.read<AuthProvider>();
    final saved = await showSafeDialog<bool>(
      context: context,
      builder: (_) => _EditProfileDialog(user: user),
    );
    if (saved != true) return;
    // Rebuild listeners only after the dialog route is gone.
    auth.refreshSession();
    if (messenger != null && messenger.mounted) {
      _showSnack(messenger, c, 'Data profil berhasil diperbarui.');
    }
  }

  Future<void> _openChangePasswordDialog(BuildContext context) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final messenger = ScaffoldMessenger.maybeOf(context);
    final c = context.sakuColors;
    final auth = context.read<AuthProvider>();
    final saved = await showSafeDialog<bool>(
      context: context,
      builder: (_) => const _ChangePasswordDialog(),
    );
    if (saved != true) return;
    auth.refreshSession();
    if (messenger != null && messenger.mounted) {
      _showSnack(messenger, c, 'Kata sandi berhasil diubah.');
    }
  }

  void _openInfoDialog(BuildContext context, String title, String message) {
    FocusManager.instance.primaryFocus?.unfocus();
    final c = context.sakuColors;
    showSafeDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: c.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.card),
          side: BorderSide(color: c.border),
        ),
        title: Text(
          title,
          style: TextStyle(color: c.text, fontWeight: FontWeight.w700),
        ),
        content: Text(
          message,
          style: TextStyle(color: c.sub, fontSize: 13.5, height: 1.45),
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.dollarLime,
              foregroundColor: AppColors.darkBg,
              elevation: 0,
            ),
            child: const Text(
              'Mengerti',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openOtpWaDialog(BuildContext context) async {
    FocusManager.instance.primaryFocus?.unfocus();
    await showSafeDialog<void>(
      context: context,
      builder: (_) => const _OtpWaDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.sakuColors;
    final auth = context.watch<AuthProvider>();
    final themeProv = context.watch<ThemeProvider>();
    final isDesktop = MediaQuery.sizeOf(context).width >= 768;
    final user = auth.currentUser;

    final displayName = (user?.name.trim().isNotEmpty ?? false)
        ? user!.name.trim()
        : 'Pengguna Ini Saku';
    final displayEmail = (user?.email.trim().isNotEmpty ?? false)
        ? user!.email.trim()
        : '-';
    final displayPhone = (user?.phone.trim().isNotEmpty ?? false)
        ? AuthProvider.maskPhone(user!.phone)
        : '+62 812-****-5678';
    final initials = _initials(displayName);

    final akunCard = _MenuGroupCard(
      icon: Icons.person_outline_rounded,
      title: 'Akun',
      isDesktop: isDesktop,
      items: [
        _MenuRowData(
          title: 'Data Pribadi',
          subtitle: 'Nama, Email, Nomor WhatsApp',
          onTap: () {
            if (user != null) _openEditProfileDialog(context, user);
          },
        ),
        _MenuRowData(
          title: 'Rekening',
          onTap: () => _openInfoDialog(
            context,
            'Rekening',
            'Daftar rekening dan dompet terhubung akan ditampilkan di sini untuk memudahkan pencatatan otomatis.',
          ),
        ),
        _MenuRowData(
          title: 'Kategori',
          onTap: () => _openInfoDialog(
            context,
            'Kategori',
            'Kelola kategori pemasukan dan pengeluaran seperti Gaji, Freelance, Makanan, Transport, Tagihan, dan Tabungan.',
          ),
        ),
      ],
    );

    final keamananCard = _MenuGroupCard(
      icon: Icons.verified_user_outlined,
      title: 'Keamanan',
      isDesktop: isDesktop,
      items: [
        _MenuRowData(
          title: 'Ubah Sandi',
          onTap: () => _openChangePasswordDialog(context),
        ),
        _MenuRowData(
          title: 'PIN/Biometrik',
          trailing: _CustomToggle(
            value: auth.pinBiometricEnabled,
            isDesktop: isDesktop,
            onChanged: (v) {
              auth.setPinBiometricEnabled(v);
              _showMessage(
                context,
                v ? 'PIN/Biometrik diaktifkan.' : 'PIN/Biometrik dinonaktifkan.',
              );
            },
          ),
          onTap: () {
            final next = !auth.pinBiometricEnabled;
            auth.setPinBiometricEnabled(next);
            _showMessage(
              context,
              next
                  ? 'PIN/Biometrik diaktifkan.'
                  : 'PIN/Biometrik dinonaktifkan.',
            );
          },
        ),
        _MenuRowData(
          title: 'OTP WA',
          subtitle: 'Verifikasi 2 langkah',
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _StatusPill(
                label: auth.otpWaEnabled ? 'Aktif' : 'Nonaktif',
                active: auth.otpWaEnabled,
              ),
              const SizedBox(width: 10),
              Icon(
                Icons.chevron_right_rounded,
                size: isDesktop ? 16 : 18,
                color: c.muted,
              ),
            ],
          ),
          onTap: () => _openOtpWaDialog(context),
        ),
        _MenuRowData(
          title: 'Perangkat',
          onTap: () => _openInfoDialog(
            context,
            'Perangkat Aktif',
            'Saat ini akun Anda masuk pada perangkat ini. Semua data tersimpan dengan aman di penyimpanan lokal aplikasi.',
          ),
        ),
      ],
    );

    final preferensiCard = _MenuGroupCard(
      icon: Icons.tune_rounded,
      title: 'Preferensi',
      isDesktop: isDesktop,
      items: [
        _MenuRowData(
          title: 'Mode Malam',
          subtitle: 'Tampilan gelap nyaman di mata',
          trailing: _CustomToggle(
            value: themeProv.isDarkMode,
            isDesktop: isDesktop,
            onChanged: themeProv.setDarkMode,
          ),
          onTap: themeProv.toggleTheme,
        ),
        _MenuRowData(
          title: 'Mata Uang',
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'IDR — Rupiah',
                style: TextStyle(
                  fontSize: isDesktop ? 12 : 12.5,
                  fontWeight: FontWeight.w500,
                  color: c.sub,
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.chevron_right_rounded,
                size: isDesktop ? 16 : 18,
                color: c.muted,
              ),
            ],
          ),
          onTap: () => _openInfoDialog(
            context,
            'Mata Uang Utama',
            'Mata uang pencatatan utama diatur ke IDR — Rupiah. Konversi kurs USD, SGD, dan EUR tersedia langsung di Beranda.',
          ),
        ),
        _MenuRowData(
          title: 'Notifikasi',
          trailing: _CustomToggle(
            value: auth.notificationsEnabled,
            isDesktop: isDesktop,
            onChanged: (v) {
              auth.setNotificationsEnabled(v);
              _showMessage(
                context,
                v ? 'Notifikasi diaktifkan.' : 'Notifikasi dinonaktifkan.',
              );
            },
          ),
          onTap: () {
            final next = !auth.notificationsEnabled;
            auth.setNotificationsEnabled(next);
            _showMessage(
              context,
              next ? 'Notifikasi diaktifkan.' : 'Notifikasi dinonaktifkan.',
            );
          },
        ),
      ],
    );

    final lainnyaCard = _MenuGroupCard(
      icon: Icons.more_horiz_rounded,
      title: 'Lainnya',
      isDesktop: isDesktop,
      items: [
        _MenuRowData(
          title: 'Ekspor Laporan',
          subtitle: 'PDF/CSV',
          onTap: () => _showMessage(
            context,
            'Ringkasan laporan siap diekspor (PDF/CSV).',
          ),
        ),
        _MenuRowData(
          title: 'Bantuan',
          onTap: () => _openInfoDialog(
            context,
            'Pusat Bantuan',
            'Butuh panduan mencatat transaksi atau mengatur target tabungan? Gunakan menu Tambah dan Target di bilah navigasi.',
          ),
        ),
        _MenuRowData(
          title: 'Privasi',
          onTap: () => _openInfoDialog(
            context,
            'Privasi & Keamanan',
            'Data transaksi, target tabungan, dan preferensi aplikasi disimpan secara lokal untuk melindungi privasi akun Anda.',
          ),
        ),
      ],
    );

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 34 : 20,
        vertical: isDesktop ? 28 : 16,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Profil Akun',
            style: TextStyle(
              fontSize: isDesktop ? 26 : 24,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
              color: c.text,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            'Kelola akun, keamanan & preferensi aplikasi',
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
              color: c.sub,
            ),
          ),
          const SizedBox(height: 16),
          _HeroAccountCard(
            initials: initials,
            name: displayName,
            email: displayEmail,
            maskedPhone: displayPhone,
            isDesktop: isDesktop,
            onEditTap: () {
              if (user != null) _openEditProfileDialog(context, user);
            },
          ),
          const SizedBox(height: 16),
          if (isDesktop) ...[
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: akunCard),
                  const SizedBox(width: 16),
                  Expanded(child: keamananCard),
                ],
              ),
            ),
            const SizedBox(height: 16),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: preferensiCard),
                  const SizedBox(width: 16),
                  Expanded(child: lainnyaCard),
                ],
              ),
            ),
          ] else ...[
            akunCard,
            const SizedBox(height: 14),
            keamananCard,
            const SizedBox(height: 14),
            preferensiCard,
            const SizedBox(height: 14),
            lainnyaCard,
          ],
          const SizedBox(height: 16),
          InkWell(
            onTap: () => _confirmLogout(context),
            borderRadius: BorderRadius.circular(AppRadius.control),
            child: Container(
              height: isDesktop ? 44 : 46,
              decoration: BoxDecoration(
                color: AppColors.expenseRed.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(AppRadius.control),
                border: Border.all(
                  color: AppColors.expenseRed.withValues(alpha: 0.45),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.logout_rounded,
                    size: isDesktop ? 15 : 16,
                    color: AppColors.expenseRed,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Keluar dari Akun',
                    style: TextStyle(
                      fontSize: isDesktop ? 13 : 13.5,
                      fontWeight: FontWeight.w700,
                      color: c.dangerText,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroAccountCard extends StatelessWidget {
  final String initials;
  final String name;
  final String email;
  final String maskedPhone;
  final bool isDesktop;
  final VoidCallback onEditTap;

  const _HeroAccountCard({
    required this.initials,
    required this.name,
    required this.email,
    required this.maskedPhone,
    required this.isDesktop,
    required this.onEditTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.sakuColors;
    final avatarSize = isDesktop ? 66.0 : 62.0;

    final avatar = SizedBox(
      width: avatarSize,
      height: avatarSize,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: avatarSize,
            height: avatarSize,
            decoration: BoxDecoration(
              color: c.gold.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: c.gold.withValues(alpha: 0.45)),
            ),
            alignment: Alignment.center,
            child: Text(
              initials,
              style: TextStyle(
                fontSize: isDesktop ? 22 : 20,
                fontWeight: FontWeight.w800,
                color: c.gold,
              ),
            ),
          ),
          Positioned(
            right: -4,
            bottom: -4,
            child: Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: c.bg,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: c.gold.withValues(alpha: 0.5)),
              ),
              child: Icon(
                Icons.camera_alt_outlined,
                size: 12,
                color: c.gold,
              ),
            ),
          ),
        ],
      ),
    );

    final verifiedPill = Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.dollarLime.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(
          color: c.income.withValues(alpha: 0.35),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.check_rounded, size: 11, color: c.income),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              'Akun Terverifikasi',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: c.income,
              ),
            ),
          ),
        ],
      ),
    );

    final editButton = InkWell(
      onTap: onEditTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        height: isDesktop ? 38 : 40,
        padding: EdgeInsets.symmetric(horizontal: isDesktop ? 16 : 0),
        decoration: BoxDecoration(
          color: c.inner,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: c.border),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: isDesktop ? MainAxisSize.min : MainAxisSize.max,
          children: [
            Icon(Icons.edit_outlined, size: 13.5, color: c.text),
            const SizedBox(width: 8),
            Text(
              'Edit Profil',
              style: TextStyle(
                fontSize: isDesktop ? 12.5 : 13,
                fontWeight: FontWeight.w600,
                color: c.text,
              ),
            ),
          ],
        ),
      ),
    );

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 22 : 18,
        vertical: 18,
      ),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(AppRadius.hero),
        border: Border.all(color: c.gold.withValues(alpha: 0.35)),
      ),
      child: isDesktop
          ? Row(
              children: [
                avatar,
                const SizedBox(width: 18),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 10,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            name,
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: c.text,
                            ),
                          ),
                          verifiedPill,
                        ],
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 16,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.mail_outline_rounded,
                                  size: 13, color: c.sub),
                              const SizedBox(width: 6),
                              Text(
                                email,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  color: c.sub,
                                ),
                              ),
                            ],
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.phone_outlined,
                                  size: 13, color: c.sub),
                              const SizedBox(width: 6),
                              Text(
                                maskedPhone,
                                style: AppTheme.tabular(
                                  TextStyle(
                                    fontSize: 12.5,
                                    color: c.sub,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 20),
                editButton,
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    avatar,
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: c.text,
                            ),
                          ),
                          const SizedBox(height: 5),
                          verifiedPill,
                          const SizedBox(height: 5),
                          Row(
                            children: [
                              Icon(Icons.mail_outline_rounded,
                                  size: 12, color: c.sub),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  email,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: c.sub,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Row(
                            children: [
                              Icon(Icons.phone_outlined,
                                  size: 12, color: c.sub),
                              const SizedBox(width: 6),
                              Text(
                                maskedPhone,
                                style: AppTheme.tabular(
                                  TextStyle(
                                    fontSize: 12,
                                    color: c.sub,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                editButton,
              ],
            ),
    );
  }
}

class _MenuRowData {
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback onTap;

  const _MenuRowData({
    required this.title,
    this.subtitle,
    this.trailing,
    required this.onTap,
  });
}

class _MenuGroupCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final List<_MenuRowData> items;
  final bool isDesktop;

  const _MenuGroupCard({
    required this.icon,
    required this.title,
    required this.items,
    required this.isDesktop,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.sakuColors;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 18 : 16,
        vertical: 14,
      ),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: c.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.only(bottom: 11),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: c.divider)),
            ),
            child: Row(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: c.gold.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: c.gold.withValues(alpha: 0.28)),
                  ),
                  child: Icon(icon, size: 15, color: c.gold),
                ),
                const SizedBox(width: 10),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: isDesktop ? 13.5 : 14,
                    fontWeight: FontWeight.w700,
                    color: c.text,
                  ),
                ),
              ],
            ),
          ),
          for (int i = 0; i < items.length; i++)
            InkWell(
              onTap: items[i].onTap,
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding: EdgeInsets.only(
                  top: 11,
                  bottom: i == items.length - 1 ? 2 : 11,
                ),
                decoration: BoxDecoration(
                  border: i == items.length - 1
                      ? null
                      : Border(bottom: BorderSide(color: c.divider)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            items[i].title,
                            style: TextStyle(
                              fontSize: isDesktop ? 13 : 13.5,
                              fontWeight: FontWeight.w600,
                              color: c.text,
                            ),
                          ),
                          if (items[i].subtitle != null) ...[
                            const SizedBox(height: 2),
                            Text(
                              items[i].subtitle!,
                              style: TextStyle(
                                fontSize: isDesktop ? 11 : 11.5,
                                color: c.sub,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    items[i].trailing ??
                        Icon(
                          Icons.chevron_right_rounded,
                          size: isDesktop ? 16 : 18,
                          color: c.muted,
                        ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  final String label;
  final bool active;

  const _StatusPill({
    required this.label,
    required this.active,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.sakuColors;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      decoration: BoxDecoration(
        color: active
            ? AppColors.dollarLime.withValues(alpha: 0.12)
            : c.divider,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(
          color: active ? c.income.withValues(alpha: 0.35) : c.border,
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: active ? c.income : c.sub,
        ),
      ),
    );
  }
}

class _CustomToggle extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;
  final bool isDesktop;

  const _CustomToggle({
    required this.value,
    required this.onChanged,
    this.isDesktop = true,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.sakuColors;
    final width = isDesktop ? 40.0 : 42.0;
    final height = isDesktop ? 22.0 : 24.0;
    final thumbSize = isDesktop ? 16.0 : 18.0;

    return GestureDetector(
      onTap: () => onChanged(!value),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        width: width,
        height: height,
        padding: EdgeInsets.all(value ? 3 : 2),
        decoration: BoxDecoration(
          color: value
              ? AppColors.dollarLime
              : (c.isDark ? const Color(0xFF262A32) : const Color(0xFFE2E8F0)),
          borderRadius: BorderRadius.circular(AppRadius.pill),
          border: value
              ? null
              : Border.all(
                  color: c.isDark
                      ? const Color(0xFF383E4A)
                      : const Color(0xFFCBD5E1),
                ),
        ),
        alignment: value ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          width: thumbSize,
          height: thumbSize,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: value ? AppColors.darkBg : c.sub,
          ),
        ),
      ),
    );
  }
}

class _EditProfileDialog extends StatefulWidget {
  final UserModel user;

  const _EditProfileDialog({required this.user});

  @override
  State<_EditProfileDialog> createState() => _EditProfileDialogState();
}

class _EditProfileDialogState extends State<_EditProfileDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _phoneCtrl;
  bool _submitting = false;
  String? _localError;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.user.name);
    _emailCtrl = TextEditingController(text: widget.user.email);
    _phoneCtrl = TextEditingController(
      text: AuthProvider.normalizePhone(widget.user.phone),
    );
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitting) return;
    FocusManager.instance.primaryFocus?.unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() {
      _submitting = true;
      _localError = null;
    });

    final auth = context.read<AuthProvider>();
    final ok = await auth.updateProfile(
      name: _nameCtrl.text,
      email: _emailCtrl.text,
      phone: _phoneCtrl.text,
      notify: false,
    );

    if (!mounted) return;
    if (!ok) {
      setState(() {
        _submitting = false;
        _localError = auth.errorMessage ?? 'Gagal memperbarui profil.';
      });
      return;
    }

    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.sakuColors;
    return AlertDialog(
      backgroundColor: c.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.card),
        side: BorderSide(color: c.border),
      ),
      title: Text(
        'Data Pribadi',
        style: TextStyle(
          color: c.text,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
      ),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_localError != null) ...[
                  Text(
                    _localError!,
                    style: const TextStyle(
                      color: AppColors.expenseRed,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
                TextFormField(
                  controller: _nameCtrl,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Nama Lengkap',
                  ),
                  validator: (v) => (v?.trim().length ?? 0) < 3
                      ? 'Nama minimal 3 karakter.'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                  ),
                  validator: (v) {
                    final clean = v?.trim() ?? '';
                    if (!clean.contains('@') || !clean.contains('.')) {
                      return 'Format email tidak valid.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _phoneCtrl,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _submit(),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9+\s-]')),
                  ],
                  decoration: const InputDecoration(
                    labelText: 'Nomor WhatsApp',
                    prefixText: '+62 ',
                  ),
                  validator: (v) {
                    final digits = AuthProvider.normalizePhone(v ?? '');
                    if (digits.length < 8 || digits.length > 14) {
                      return 'Masukkan nomor WhatsApp yang valid.';
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _submitting
              ? null
              : () {
                  FocusManager.instance.primaryFocus?.unfocus();
                  Navigator.of(context).pop(false);
                },
          child: Text('Batal', style: TextStyle(color: c.sub)),
        ),
        ElevatedButton(
          onPressed: _submitting ? null : _submit,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.dollarLime,
            foregroundColor: AppColors.darkBg,
            elevation: 0,
          ),
          child: _submitting
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.darkBg,
                  ),
                )
              : const Text(
                  'Simpan',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
        ),
      ],
    );
  }
}

class _ChangePasswordDialog extends StatefulWidget {
  const _ChangePasswordDialog();

  @override
  State<_ChangePasswordDialog> createState() => _ChangePasswordDialogState();
}

class _ChangePasswordDialogState extends State<_ChangePasswordDialog> {
  final _formKey = GlobalKey<FormState>();
  final _oldCtrl = TextEditingController();
  final _newCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _obscureOld = true;
  bool _obscureNew = true;
  bool _obscureConfirm = true;
  bool _submitting = false;
  String? _localError;

  @override
  void initState() {
    super.initState();
    _newCtrl.addListener(_onPasswordChanged);
  }

  void _onPasswordChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _newCtrl.removeListener(_onPasswordChanged);
    _oldCtrl.dispose();
    _newCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  bool get _hasMinLength => _newCtrl.text.length >= 8;
  bool get _hasUppercase => RegExp(r'[A-Z]').hasMatch(_newCtrl.text);
  bool get _hasNumber => RegExp(r'[0-9]').hasMatch(_newCtrl.text);

  Future<void> _submit() async {
    if (_submitting) return;
    FocusManager.instance.primaryFocus?.unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() {
      _submitting = true;
      _localError = null;
    });

    final auth = context.read<AuthProvider>();
    final ok = await auth.changePassword(
      currentPassword: _oldCtrl.text,
      newPassword: _newCtrl.text,
      notify: false,
    );

    if (!mounted) return;
    if (!ok) {
      setState(() {
        _submitting = false;
        _localError = auth.errorMessage ?? 'Gagal mengubah sandi.';
      });
      return;
    }

    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.sakuColors;
    return AlertDialog(
      backgroundColor: c.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.card),
        side: BorderSide(color: c.border),
      ),
      title: Text(
        'Ubah Sandi',
        style: TextStyle(
          color: c.text,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
      ),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_localError != null) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.expenseRed.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: AppColors.expenseRed.withValues(alpha: 0.4),
                      ),
                    ),
                    child: Text(
                      _localError!,
                      style: const TextStyle(
                        color: AppColors.expenseRed,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
                TextFormField(
                  controller: _oldCtrl,
                  obscureText: _obscureOld,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: 'Sandi Saat Ini',
                    suffixIcon: IconButton(
                      onPressed: () =>
                          setState(() => _obscureOld = !_obscureOld),
                      icon: Icon(
                        _obscureOld
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        size: 18,
                        color: c.sub,
                      ),
                    ),
                  ),
                  validator: (v) =>
                      (v ?? '').isEmpty ? 'Wajib diisi.' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _newCtrl,
                  obscureText: _obscureNew,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: 'Sandi Baru',
                    suffixIcon: IconButton(
                      onPressed: () =>
                          setState(() => _obscureNew = !_obscureNew),
                      icon: Icon(
                        _obscureNew
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        size: 18,
                        color: c.sub,
                      ),
                    ),
                  ),
                  validator: (v) {
                    final val = v ?? '';
                    if (val.length < 8) return 'Minimal 8 karakter.';
                    if (!RegExp(r'[A-Z]').hasMatch(val)) {
                      return 'Minimal 1 huruf besar.';
                    }
                    if (!RegExp(r'[0-9]').hasMatch(val)) {
                      return 'Minimal 1 angka.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _confirmCtrl,
                  obscureText: _obscureConfirm,
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _submit(),
                  decoration: InputDecoration(
                    labelText: 'Konfirmasi Sandi Baru',
                    suffixIcon: IconButton(
                      onPressed: () =>
                          setState(() => _obscureConfirm = !_obscureConfirm),
                      icon: Icon(
                        _obscureConfirm
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        size: 18,
                        color: c.sub,
                      ),
                    ),
                  ),
                  validator: (v) => v != _newCtrl.text
                      ? 'Konfirmasi sandi tidak cocok.'
                      : null,
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: c.inner,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: c.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Syarat kata sandi',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: c.text,
                        ),
                      ),
                      const SizedBox(height: 6),
                      _RuleCheck(label: 'Minimal 8 karakter', met: _hasMinLength),
                      const SizedBox(height: 4),
                      _RuleCheck(label: 'Minimal 1 huruf besar', met: _hasUppercase),
                      const SizedBox(height: 4),
                      _RuleCheck(label: 'Minimal 1 angka', met: _hasNumber),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _submitting
              ? null
              : () {
                  FocusManager.instance.primaryFocus?.unfocus();
                  Navigator.of(context).pop(false);
                },
          child: Text('Batal', style: TextStyle(color: c.sub)),
        ),
        ElevatedButton(
          onPressed: _submitting ? null : _submit,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.dollarLime,
            foregroundColor: AppColors.darkBg,
            elevation: 0,
          ),
          child: _submitting
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.darkBg,
                  ),
                )
              : const Text(
                  'Simpan',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
        ),
      ],
    );
  }
}

class _RuleCheck extends StatelessWidget {
  final String label;
  final bool met;

  const _RuleCheck({required this.label, required this.met});

  @override
  Widget build(BuildContext context) {
    final c = context.sakuColors;
    return Row(
      children: [
        Icon(
          Icons.check_rounded,
          size: 13,
          color: met ? c.income : c.sub,
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: met ? FontWeight.w600 : FontWeight.w400,
              color: met ? c.income : c.sub,
            ),
          ),
        ),
      ],
    );
  }
}

class _OtpWaDialog extends StatefulWidget {
  const _OtpWaDialog();

  @override
  State<_OtpWaDialog> createState() => _OtpWaDialogState();
}

class _OtpWaDialogState extends State<_OtpWaDialog> {
  @override
  Widget build(BuildContext context) {
    final c = context.sakuColors;
    final auth = context.watch<AuthProvider>();

    return AlertDialog(
      backgroundColor: c.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.card),
        side: BorderSide(color: c.border),
      ),
      title: Text(
        'OTP WA',
        style: TextStyle(color: c.text, fontWeight: FontWeight.w700),
      ),
      content: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              'Verifikasi 2 langkah melalui kode WhatsApp.',
              style: TextStyle(color: c.sub, fontSize: 13),
            ),
          ),
          const SizedBox(width: 12),
          _CustomToggle(
            value: auth.otpWaEnabled,
            onChanged: (v) => context.read<AuthProvider>().setOtpWaEnabled(v),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(
            'Tutup',
            style: TextStyle(
              color: c.income,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}
