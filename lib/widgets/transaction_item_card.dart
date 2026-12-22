import 'package:flutter/material.dart';
import '../models/transaction_model.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';

IconData categoryIconFor(String category, bool isIncome) {
  switch (category.toLowerCase()) {
    case 'gaji':
      return Icons.work_outline_rounded;
    case 'freelance':
      return Icons.auto_awesome_outlined;
    case 'investasi':
      return Icons.trending_up_rounded;
    case 'hadiah':
      return Icons.card_giftcard_outlined;
    case 'makanan':
      return Icons.restaurant_outlined;
    case 'transport':
      return Icons.directions_car_outlined;
    case 'tagihan':
      return Icons.bolt_outlined;
    case 'belanja':
      return Icons.shopping_bag_outlined;
    case 'hiburan':
      return Icons.movie_outlined;
    case 'tabungan':
      return Icons.savings_outlined;
    default:
      return isIncome
          ? Icons.arrow_downward_rounded
          : Icons.receipt_long_outlined;
  }
}

class TransactionItemCard extends StatelessWidget {
  final TransactionModel transaction;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final bool showActions;
  final bool useBgSurface;
  final bool compact;

  const TransactionItemCard({
    super.key,
    required this.transaction,
    this.onEdit,
    this.onDelete,
    this.showActions = false,
    this.useBgSurface = false,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.sakuColors;
    final isIncome = transaction.isIncome;
    final amountColor = isIncome ? c.income : c.expense;
    final iconBg = isIncome
        ? c.income.withValues(alpha: c.isDark ? 0.14 : 0.12)
        : c.expense.withValues(alpha: 0.14);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 11 : 12,
        vertical: compact ? 9 : 11,
      ),
      decoration: BoxDecoration(
        color: useBgSurface ? c.bg : c.card,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: c.border),
      ),
      child: Row(
        children: [
          Container(
            width: compact ? 32 : 34,
            height: compact ? 32 : 34,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              categoryIconFor(transaction.category, isIncome),
              size: compact ? 15 : 16,
              color: amountColor,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  transaction.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: compact ? 13 : 13.5,
                    fontWeight: FontWeight.w600,
                    color: c.text,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  showActions
                      ? AppFormatters.formatDateShort(transaction.date)
                      : '${transaction.category} • ${AppFormatters.formatDateDayMonth(transaction.date)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: compact ? 11 : 11.5,
                    fontWeight: FontWeight.w500,
                    color: c.sub,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            AppFormatters.formatRupiah(
              transaction.amount,
              withSign: true,
              isIncome: isIncome,
            ),
            style: AppTheme.tabular(
              TextStyle(
                fontSize: compact ? 13 : 13.5,
                fontWeight: FontWeight.w700,
                color: amountColor,
              ),
            ),
          ),
          if (showActions) ...[
            const SizedBox(width: 8),
            _MiniActionButton(
              icon: Icons.edit_outlined,
              color: c.sub,
              bgColor: c.bg,
              borderColor: c.border,
              onTap: onEdit,
              tooltip: 'Edit',
            ),
            const SizedBox(width: 6),
            _MiniActionButton(
              icon: Icons.delete_outline_rounded,
              color: AppColors.expenseRed,
              bgColor: AppColors.expenseRed.withValues(alpha: 0.1),
              borderColor: AppColors.expenseRed.withValues(alpha: 0.35),
              onTap: onDelete,
              tooltip: 'Hapus',
            ),
          ],
        ],
      ),
    );
  }
}

class _MiniActionButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final Color bgColor;
  final Color borderColor;
  final VoidCallback? onTap;
  final String tooltip;

  const _MiniActionButton({
    required this.icon,
    required this.color,
    required this.bgColor,
    required this.borderColor,
    required this.onTap,
    required this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: borderColor),
          ),
          child: Icon(icon, size: 14, color: color),
        ),
      ),
    );
  }
}
