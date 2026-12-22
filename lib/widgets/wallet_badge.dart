import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class WalletBadge extends StatelessWidget {
  final double size;
  final IconData icon;
  final bool large;

  const WalletBadge({
    super.key,
    this.size = 36,
    this.icon = Icons.account_balance_wallet_outlined,
    this.large = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.sakuColors;
    final gold = large ? AppColors.bullionGold : c.gold;
    final radius = large ? 20.0 : 11.0;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: gold, width: large ? 2 : 1.5),
        gradient: large
            ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  gold.withValues(alpha: 0.18),
                  gold.withValues(alpha: 0.04),
                ],
              )
            : null,
        color: large ? null : gold.withValues(alpha: 0.12),
      ),
      child: Icon(
        icon,
        size: large ? size * 0.47 : size * 0.48,
        color: gold,
      ),
    );
  }
}

class SakuIconButton extends StatelessWidget {
  final IconData icon;
  final Color? iconColor;
  final VoidCallback? onTap;
  final String? tooltip;
  final double size;

  const SakuIconButton({
    super.key,
    required this.icon,
    this.iconColor,
    this.onTap,
    this.tooltip,
    this.size = 36,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.sakuColors;
    final btn = InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.control),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: c.card,
          borderRadius: BorderRadius.circular(AppRadius.control),
          border: Border.all(color: c.border),
        ),
        child: Icon(
          icon,
          size: 18,
          color: iconColor ?? c.text,
        ),
      ),
    );

    if (tooltip != null) {
      return Tooltip(message: tooltip!, child: btn);
    }
    return btn;
  }
}
