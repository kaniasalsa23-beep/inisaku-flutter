import 'package:flutter/material.dart';
import '../models/savings_goal_model.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';

IconData goalIconFor(String iconKey) {
  switch (iconKey) {
    case 'phone':
      return Icons.smartphone_rounded;
    case 'laptop':
      return Icons.laptop_mac_rounded;
    case 'shield':
      return Icons.health_and_safety_outlined;
    case 'plane':
      return Icons.flight_takeoff_rounded;
    case 'home':
      return Icons.home_outlined;
    case 'car':
      return Icons.directions_car_outlined;
    case 'school':
      return Icons.school_outlined;
    default:
      return Icons.savings_outlined;
  }
}

class SavingsGoalCard extends StatelessWidget {
  final SavingsGoalModel goal;
  final VoidCallback onDeposit;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final bool isDesktop;

  const SavingsGoalCard({
    super.key,
    required this.goal,
    required this.onDeposit,
    required this.onEdit,
    required this.onDelete,
    this.isDesktop = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.sakuColors;

    return Container(
      padding: EdgeInsets.all(isDesktop ? 18 : 12),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: c.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: isDesktop ? 38 : 34,
                height: isDesktop ? 38 : 34,
                decoration: BoxDecoration(
                  color: AppColors.dollarLime.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  goalIconFor(goal.iconKey),
                  size: isDesktop ? 18 : 16,
                  color: c.income,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      goal.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: c.text,
                      ),
                    ),
                    Text(
                      'Target: ${AppFormatters.formatMonthYearShort(goal.targetDate)}',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: c.sub,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '${goal.percentage}%',
                style: AppTheme.tabular(
                  TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: c.income,
                  ),
                ),
              ),
              PopupMenuButton<String>(
                icon: Icon(Icons.more_vert, size: 18, color: c.sub),
                padding: EdgeInsets.zero,
                color: c.card,
                onSelected: (val) {
                  if (val == 'edit') onEdit();
                  if (val == 'delete') onDelete();
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'edit',
                    child: Text('Edit Target'),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    child: Text(
                      'Hapus Target',
                      style: TextStyle(color: AppColors.expenseRed),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            height: 7,
            decoration: BoxDecoration(
              color: c.bg,
              borderRadius: BorderRadius.circular(AppRadius.pill),
              border: Border.all(color: c.border),
            ),
            child: Align(
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: goal.progress,
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.dollarLime,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppFormatters.formatRupiah(goal.savedAmount),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.tabular(
                        TextStyle(
                          fontSize: isDesktop ? 13.5 : 12.5,
                          fontWeight: FontWeight.w700,
                          color: c.text,
                        ),
                      ),
                    ),
                    Text(
                      'dari ${AppFormatters.formatRupiah(goal.targetAmount)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.tabular(
                        TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                          color: c.sub,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                onTap: onDeposit,
                borderRadius: BorderRadius.circular(AppRadius.control),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                  decoration: BoxDecoration(
                    color: AppColors.dollarLime.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(AppRadius.control),
                    border: Border.all(
                      color: AppColors.dollarLime.withValues(alpha: 0.45),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.add,
                        size: 13,
                        color: c.income,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Nabung',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: c.income,
                        ),
                      ),
                    ],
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
