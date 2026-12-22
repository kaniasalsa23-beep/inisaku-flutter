import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/theme_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/wallet_badge.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _confirmLogout(BuildContext context) async {
    final c = context.sakuColors;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: c.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.card),
          side: BorderSide(color: c.border),
        ),
        title: Text(
          'Logout dari Akun?',
          style: TextStyle(color: c.text, fontWeight: FontWeight.w700),
        ),
        content: Text(
          'Sesi aktif Anda akan diakhiri dan kembali ke halaman Login.',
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
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await context.read<AuthProvider>().logout();
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.sakuColors;
    final auth = context.watch<AuthProvider>();
    final themeProv = context.watch<ThemeProvider>();
    final isDesktop = MediaQuery.sizeOf(context).width >= 768;
    final activeUser = auth.currentUser;

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 34 : 18,
        vertical: isDesktop ? 28 : 14,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isDesktop ? 'Profil & Pengaturan' : 'Profil Pembuat',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: isDesktop ? 22 : 18,
                        fontWeight: FontWeight.w700,
                        color: c.text,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isDesktop
                          ? 'Informasi pembuat aplikasi & preferensi tampilan'
                          : 'Identitas & preferensi tampilan',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: c.sub,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              if (isDesktop)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: c.gold.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                  child: Text(
                    'Desktop Breakpoint ≥ 768px',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: c.gold,
                    ),
                  ),
                )
              else
                const WalletBadge(
                  size: 36,
                  icon: Icons.workspace_premium_outlined,
                ),
            ],
          ),
          SizedBox(height: isDesktop ? 22 : 14),
          Container(
            padding: EdgeInsets.all(isDesktop ? 26 : 16),
            decoration: BoxDecoration(
              color: c.card,
              borderRadius: BorderRadius.circular(AppRadius.hero),
              border: Border.all(
                color: c.isDark ? AppColors.bullionGold : AppColors.richGold,
                width: 1.5,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: isDesktop ? 68 : 52,
                      height: isDesktop ? 68 : 52,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: c.gold, width: 1.5),
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            c.gold.withValues(alpha: 0.25),
                            c.gold.withValues(alpha: 0.05),
                          ],
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        'KS',
                        style: TextStyle(
                          fontSize: isDesktop ? 22 : 18,
                          fontWeight: FontWeight.w800,
                          color: c.gold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isDesktop
                                ? 'PROFIL PEMBUAT'
                                : 'PENGEMBANG APLIKASI',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.6,
                              color: c.gold,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Kania Salsabila',
                            style: TextStyle(
                              fontSize: isDesktop ? 22 : 17,
                              fontWeight: FontWeight.w700,
                              color: c.text,
                            ),
                          ),
                          Text(
                            isDesktop
                                ? 'Pengembang Aplikasi Keuangan Ini Saku • Flutter Modul 10'
                                : 'Flutter Modul 10',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: c.sub,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: isDesktop ? 22 : 14),
                if (isDesktop)
                  Column(
                    children: [
                      const Row(
                        children: [
                          Expanded(
                            child: _InfoBox(
                              label: 'Nama Lengkap',
                              value: 'Kania Salsabila',
                              isDesktop: true,
                            ),
                          ),
                          SizedBox(width: 16),
                          Expanded(
                            child: _InfoBox(
                              label: 'NIM',
                              value: '231011400001',
                              isNumeric: true,
                              isDesktop: true,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      const Row(
                        children: [
                          Expanded(
                            child: _InfoBox(
                              label: 'Kelas',
                              value: '05TPLP001',
                              isDesktop: true,
                            ),
                          ),
                          SizedBox(width: 16),
                          Expanded(
                            child: _InfoBox(
                              label: 'Program Studi',
                              value: 'Teknik Informatika',
                              isDesktop: true,
                            ),
                          ),
                        ],
                      ),
                    ],
                  )
                else
                  const Column(
                    children: [
                      _InfoBox(label: 'Nama Lengkap', value: 'Kania Salsabila'),
                      SizedBox(height: 8),
                      _InfoBox(
                        label: 'NIM',
                        value: '231011400001',
                        isNumeric: true,
                      ),
                      SizedBox(height: 8),
                      _InfoBox(label: 'Kelas', value: '05TPLP001'),
                      SizedBox(height: 8),
                      _InfoBox(
                        label: 'Program Studi',
                        value: 'Teknik Informatika',
                      ),
                    ],
                  ),
                if (activeUser != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: c.bg,
                      borderRadius: BorderRadius.circular(AppRadius.control),
                      border: Border.all(color: c.border),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.verified_user_outlined,
                          size: 15,
                          color: c.income,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Sesi Aktif: ${activeUser.name} (${activeUser.email})',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: c.sub,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          SizedBox(height: isDesktop ? 18 : 14),
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: isDesktop ? 22 : 14,
              vertical: isDesktop ? 16 : 12,
            ),
            decoration: BoxDecoration(
              color: c.card,
              borderRadius: BorderRadius.circular(AppRadius.card),
              border: Border.all(color: c.border),
            ),
            child: Row(
              children: [
                SakuIconButton(
                  icon: themeProv.isDarkMode
                      ? Icons.dark_mode_outlined
                      : Icons.wb_sunny_outlined,
                  iconColor: c.gold,
                  onTap: themeProv.toggleTheme,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isDesktop
                            ? 'Mode Malam (Dark Theme)'
                            : 'Mode Malam',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: c.text,
                        ),
                      ),
                      Text(
                        themeProv.isDarkMode
                            ? 'Tema kontras tinggi #111315 aktif'
                            : 'Tema terang #F3F5F7 aktif',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                          color: c.sub,
                        ),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: themeProv.isDarkMode,
                  onChanged: themeProv.setDarkMode,
                  activeThumbColor: AppColors.darkBg,
                  activeTrackColor: AppColors.dollarLime,
                  inactiveThumbColor: c.sub,
                  inactiveTrackColor: c.bg,
                ),
              ],
            ),
          ),
          SizedBox(height: isDesktop ? 22 : 16),
          SizedBox(
            height: 48,
            child: InkWell(
              onTap: () => _confirmLogout(context),
              borderRadius: BorderRadius.circular(AppRadius.control),
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.expenseRed.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppRadius.control),
                  border: Border.all(
                    color: AppColors.expenseRed.withValues(alpha: 0.45),
                  ),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.logout_rounded,
                      size: 17,
                      color: AppColors.expenseRed,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Logout dari Akun',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.expenseRed,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoBox extends StatelessWidget {
  final String label;
  final String value;
  final bool isNumeric;
  final bool isDesktop;

  const _InfoBox({
    required this.label,
    required this.value,
    this.isNumeric = false,
    this.isDesktop = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.sakuColors;
    final valStyle = TextStyle(
      fontSize: isDesktop ? 15 : 14,
      fontWeight: FontWeight.w700,
      color: c.text,
    );

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 16 : 12,
        vertical: isDesktop ? 14 : 9,
      ),
      decoration: BoxDecoration(
        color: c.bg,
        borderRadius: BorderRadius.circular(AppRadius.control),
        border: Border.all(color: c.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: isDesktop ? 12 : 11,
              fontWeight: FontWeight.w500,
              color: c.sub,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: isNumeric ? AppTheme.tabular(valStyle) : valStyle,
          ),
        ],
      ),
    );
  }
}
