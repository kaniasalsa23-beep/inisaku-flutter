import 'dart:math' as math;
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../providers/finance_provider.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';

class CashFlowChart extends StatelessWidget {
  final List<MonthlyCashFlow> data;
  final bool isDesktop;

  const CashFlowChart({
    super.key,
    required this.data,
    this.isDesktop = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.sakuColors;

    double maxValue = 0;
    for (final item in data) {
      maxValue = math.max(maxValue, math.max(item.income, item.expense));
    }
    final chartMaxY = maxValue <= 0 ? 6000000.0 : (maxValue * 1.2);
    final interval = chartMaxY / 3;

    return Container(
      padding: EdgeInsets.all(isDesktop ? 18 : 14),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: c.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isDesktop
                          ? 'Grafik Arus Kas (6 Bulan)'
                          : 'Grafik Arus Kas (6 Bln)',
                      style: TextStyle(
                        fontSize: isDesktop ? 16 : 13,
                        fontWeight: FontWeight.w700,
                        color: c.text,
                      ),
                    ),
                    if (isDesktop) ...[
                      const SizedBox(height: 2),
                      Text(
                        'Perbandingan total pemasukan vs pengeluaran',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: c.sub,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _LegendDot(
                    color: AppColors.dollarLime,
                    label: isDesktop ? 'Pemasukan' : 'Masuk',
                    textColor: c.sub,
                  ),
                  const SizedBox(width: 12),
                  _LegendDot(
                    color: AppColors.expenseRed,
                    label: isDesktop ? 'Pengeluaran' : 'Keluar',
                    textColor: c.sub,
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: isDesktop ? 18 : 12),
          SizedBox(
            height: isDesktop ? 220 : 120,
            child: BarChart(
              BarChartData(
                maxY: chartMaxY,
                minY: 0,
                groupsSpace: isDesktop ? 28 : 16,
                alignment: BarChartAlignment.spaceAround,
                barTouchData: BarTouchData(
                  enabled: true,
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipColor: (_) =>
                        c.isDark ? AppColors.darkBg : AppColors.lightText,
                    tooltipRoundedRadius: 8,
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      final monthLabel = groupIndex < data.length
                          ? AppFormatters.shortMonth(data[groupIndex].month)
                          : '';
                      final kind = rodIndex == 0 ? 'Masuk' : 'Keluar';
                      return BarTooltipItem(
                        '$monthLabel • $kind\n${AppFormatters.formatRupiah(rod.toY)}',
                        AppTheme.tabular(
                          TextStyle(
                            color: rodIndex == 0
                                ? AppColors.dollarLime
                                : AppColors.expenseRed,
                            fontWeight: FontWeight.w700,
                            fontSize: 11,
                          ),
                        ),
                      );
                    },
                  ),
                ),
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: interval,
                  getDrawingHorizontalLine: (value) {
                    return FlLine(
                      color: c.gridline,
                      strokeWidth: 1,
                      dashArray: value == 0 ? null : [4, 4],
                    );
                  },
                ),
                borderData: FlBorderData(
                  show: true,
                  border: Border(
                    bottom: BorderSide(color: c.gridline, width: 1),
                  ),
                ),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: isDesktop,
                      reservedSize: 44,
                      interval: interval,
                      getTitlesWidget: (value, meta) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: Text(
                            AppFormatters.formatCompactMillion(value),
                            style: AppTheme.tabular(
                              TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w500,
                                color: c.sub,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 24,
                      getTitlesWidget: (value, meta) {
                        final idx = value.toInt();
                        if (idx < 0 || idx >= data.length) {
                          return const SizedBox.shrink();
                        }
                        final isCurrent = idx == data.length - 1;
                        return Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(
                            AppFormatters.shortMonth(data[idx].month),
                            style: TextStyle(
                              fontSize: isDesktop ? 11.5 : 10,
                              fontWeight:
                                  isCurrent ? FontWeight.w700 : FontWeight.w500,
                              color: isCurrent ? c.text : c.sub,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                barGroups: List.generate(data.length, (index) {
                  final item = data[index];
                  final barWidth = isDesktop ? 18.0 : 11.0;
                  return BarChartGroupData(
                    x: index,
                    barsSpace: isDesktop ? 5 : 3,
                    barRods: [
                      BarChartRodData(
                        toY: item.income,
                        color: AppColors.dollarLime,
                        width: barWidth,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(4),
                        ),
                      ),
                      BarChartRodData(
                        toY: item.expense,
                        color: AppColors.expenseRed,
                        width: barWidth,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(4),
                        ),
                      ),
                    ],
                  );
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;
  final Color textColor;

  const _LegendDot({
    required this.color,
    required this.label,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: textColor,
          ),
        ),
      ],
    );
  }
}
