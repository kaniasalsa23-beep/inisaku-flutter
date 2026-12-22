import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';

class HeroBalanceCard extends StatelessWidget {
  final double balance;
  final DateTime lastUpdated;
  final bool isDesktop;

  const HeroBalanceCard({
    super.key,
    required this.balance,
    required this.lastUpdated,
    this.isDesktop = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.sakuColors;

    final gradientColors = c.isDark
        ? const [Color(0xFF2D2510), Color(0xFF1C1F24)]
        : const [Color(0xFFFEF08A), Color(0xFFFFFBEB)];

    final borderColor = c.isDark
        ? AppColors.bullionGold.withValues(alpha: 0.42)
        : AppColors.richGold.withValues(alpha: 0.35);

    final pillBg = c.isDark
        ? AppColors.bullionGold.withValues(alpha: 0.14)
        : AppColors.richGold.withValues(alpha: 0.14);

    final pillColor = c.isDark ? AppColors.bullionGold : AppColors.richGold;
    final subColor = c.isDark ? c.sub : const Color(0xFF713F12);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isDesktop ? 20 : 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.hero),
        border: Border.all(color: borderColor),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          stops: c.isDark ? const [0.0, 0.68] : const [0.0, 0.75],
          colors: gradientColors,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: pillBg,
              borderRadius: BorderRadius.circular(AppRadius.pill),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.verified_user_outlined, size: 12, color: pillColor),
                const SizedBox(width: 5),
                Text(
                  'Total Saldo',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: pillColor,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: isDesktop ? 8 : 6),
          Text(
            AppFormatters.formatRupiah(balance),
            style: AppTheme.tabular(
              TextStyle(
                fontSize: isDesktop ? 32 : 28,
                fontWeight: FontWeight.w700,
                height: 1.2,
                letterSpacing: -0.5,
                color: c.text,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Update terakhir • Hari ini, ${AppFormatters.formatTime(lastUpdated)} WIB',
            style: TextStyle(
              fontSize: isDesktop ? 12 : 11,
              fontWeight: FontWeight.w500,
              color: subColor,
            ),
          ),
        ],
      ),
    );
  }
}
