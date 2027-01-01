import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/theme_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/wallet_badge.dart';

class AuthFeatureItem {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool isGold;

  const AuthFeatureItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.isGold = false,
  });
}

class AuthSplitLayout extends StatelessWidget {
  final String headline;
  final String description;
  final List<AuthFeatureItem> features;
  final Widget formCard;
  final IconData? eyebrowIcon;
  final String? eyebrowText;
  final Widget? bottomWidget;
  final double formCardPadding;

  const AuthSplitLayout({
    super.key,
    required this.headline,
    required this.description,
    this.features = const [],
    required this.formCard,
    this.eyebrowIcon,
    this.eyebrowText,
    this.bottomWidget,
    this.formCardPadding = 30,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.sakuColors;
    final themeProv = context.watch<ThemeProvider>();

    final leftGradient = c.isDark
        ? const [Color(0xFF1E1B10), Color(0xFF111315)]
        : const [Color(0xFFFEF9C3), Color(0xFFF3F5F7)];

    final width = MediaQuery.sizeOf(context).width;
    final isCompactDesktop = width < 1024;

    return Row(
      children: [
        Expanded(
          flex: 52,
          child: Container(
            height: double.infinity,
            padding: EdgeInsets.symmetric(
              horizontal: isCompactDesktop ? 28 : 52,
              vertical: isCompactDesktop ? 28 : 44,
            ),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                stops: const [0.0, 0.65],
                colors: leftGradient,
              ),
              border: Border(right: BorderSide(color: c.border)),
            ),
            child: SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: MediaQuery.sizeOf(context).height -
                      (isCompactDesktop ? 56 : 88),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              const WalletBadge(size: 52, large: true),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Ini Saku',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.w700,
                                        color: c.text,
                                      ),
                                    ),
                                    Text(
                                      'High-Contrast Neo-Fintech',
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
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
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
                    const SizedBox(height: 32),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 500),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (eyebrowText != null) ...[
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (eyebrowIcon != null) ...[
                                  Icon(eyebrowIcon, size: 14, color: c.gold),
                                  const SizedBox(width: 7),
                                ],
                                Text(
                                  eyebrowText!,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.9,
                                    color: c.gold,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                          ],
                          Text(
                            headline,
                            style: TextStyle(
                              fontSize: isCompactDesktop
                                  ? 28
                                  : (eyebrowText != null ? 38 : 34),
                              fontWeight: FontWeight.w800,
                              height: eyebrowText != null ? 1.15 : 1.2,
                              letterSpacing: -0.6,
                              color: c.text,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            description,
                            style: TextStyle(
                              fontSize: eyebrowText != null ? 14 : 13.5,
                              fontWeight: FontWeight.w400,
                              height: 1.55,
                              color: c.sub,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),
                    bottomWidget ??
                        Column(
                          children: [
                            for (int i = 0; i < features.length; i++) ...[
                              _FeatureTile(item: features[i]),
                              if (i < features.length - 1)
                                const SizedBox(height: 12),
                            ],
                          ],
                        ),
                  ],
                ),
              ),
            ),
          ),
        ),
        Expanded(
          flex: 48,
          child: Container(
            color: c.bg,
            height: double.infinity,
            padding: EdgeInsets.all(isCompactDesktop ? 24 : 40),
            child: Center(
              child: SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Container(
                    padding: EdgeInsets.all(
                      isCompactDesktop ? 24 : formCardPadding,
                    ),
                    decoration: BoxDecoration(
                      color: c.card,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: c.border),
                    ),
                    child: formCard,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _FeatureTile extends StatelessWidget {
  final AuthFeatureItem item;

  const _FeatureTile({required this.item});

  @override
  Widget build(BuildContext context) {
    final c = context.sakuColors;
    final iconColor = item.isGold ? c.gold : c.income;
    final iconBg = item.isGold
        ? c.gold.withValues(alpha: 0.14)
        : AppColors.dollarLime.withValues(alpha: 0.14);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: c.card.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: c.border),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(item.icon, size: 18, color: iconColor),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: c.text,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  item.subtitle,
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
    );
  }
}
