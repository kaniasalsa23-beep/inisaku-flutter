import 'dart:math' as math;
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../providers/finance_provider.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';

class SavingsGrowthChart extends StatelessWidget {
  final List<MonthlySavingsPoint> points;
  final double totalSaved;
  final double totalTarget;
  final int overallPercentage;
  final double monthlyGrowth;
  final int monthlyGrowthPercent;
  final bool isDesktop;

  const SavingsGrowthChart({
    super.key,
    required this.points,
    required this.totalSaved,
    required this.totalTarget,
    required this.overallPercentage,
    required this.monthlyGrowth,
    required this.monthlyGrowthPercent,
    this.isDesktop = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.sakuColors;

    double maxY = 0;
    for (final p in points) {
      maxY = math.max(maxY, p.totalSaved);
    }
    final chartMaxY = maxY <= 0 ? 10000000.0 : (maxY * 1.18);
    final interval = chartMaxY / 3;

    final spots = List.generate(
      points.length,
      (i) => FlSpot(i.toDouble(), points[i].totalSaved),
    );

    final growthSign = monthlyGrowth >= 0 ? '+' : '';
    final growthPctLabel =
        '${monthlyGrowthPercent >= 0 ? '+' : ''}$monthlyGrowthPercent% Bln Ini';

    return Container(
      padding: EdgeInsets.all(isDesktop ? 20 : 14),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: c.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isDesktop)
            LayoutBuilder(
              builder: (context, constraints) {
                final kpis = [
                  _KpiBox(
                    label: 'Total Tabungan Terkumpul',
                    value: AppFormatters.formatRupiah(totalSaved),
                    valueColor: c.income,
                  ),
                  _KpiBox(
                    label: 'Target Keseluruhan',
                    value: AppFormatters.formatRupiah(totalTarget),
                    valueColor: c.text,
                  ),
                  _KpiBox(
                    label: 'Progres Keseluruhan',
                    value: '$overallPercentage%',
                    valueColor: c.income,
                  ),
                  _KpiBox(
                    label: 'Pertumbuhan Bulan Ini',
                    value: '$growthSign${AppFormatters.formatRupiah(monthlyGrowth)}',
                    valueColor: c.gold,
                  ),
                ];
                return Row(
                  children: [
                    for (int i = 0; i < kpis.length; i++) ...[
                      Expanded(child: kpis[i]),
                      if (i < kpis.length - 1) const SizedBox(width: 12),
                    ],
                  ],
                );
              },
            )
          else
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Pertumbuhan Tabungan',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: c.sub,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        AppFormatters.formatRupiah(totalSaved),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.tabular(
                          TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: c.income,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppColors.dollarLime,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                  child: Text(
                    growthPctLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.tabular(
                      const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.darkBg,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          SizedBox(height: isDesktop ? 18 : 12),
          SizedBox(
            height: isDesktop ? 175 : 105,
            child: LineChart(
              LineChartData(
                minX: 0,
                maxX: math.max(0, points.length - 1).toDouble(),
                minY: 0,
                maxY: chartMaxY,
                lineTouchData: LineTouchData(
                  enabled: true,
                  touchTooltipData: LineTouchTooltipData(
                    getTooltipColor: (_) =>
                        c.isDark ? AppColors.darkBg : AppColors.lightText,
                    tooltipRoundedRadius: 8,
                    getTooltipItems: (touchedSpots) {
                      return touchedSpots.map((spot) {
                        final idx = spot.x.toInt();
                        final label = idx >= 0 && idx < points.length
                            ? AppFormatters.shortMonth(points[idx].month)
                            : '';
                        return LineTooltipItem(
                          '$label\n${AppFormatters.formatRupiah(spot.y)}',
                          AppTheme.tabular(
                            const TextStyle(
                              color: AppColors.dollarLime,
                              fontWeight: FontWeight.w700,
                              fontSize: 11,
                            ),
                          ),
                        );
                      }).toList();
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
                      reservedSize: 48,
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
                      interval: 1,
                      reservedSize: 24,
                      getTitlesWidget: (value, meta) {
                        if (value % 1 != 0) return const SizedBox.shrink();
                        final idx = value.toInt();
                        if (idx < 0 || idx >= points.length) {
                          return const SizedBox.shrink();
                        }
                        final isCurrent = idx == points.length - 1;
                        return Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(
                            AppFormatters.shortMonth(points[idx].month),
                            style: TextStyle(
                              fontSize: isDesktop ? 11 : 10,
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
                lineBarsData: [
                  LineChartBarData(
                    spots: spots,
                    isCurved: true,
                    curveSmoothness: 0.28,
                    color: AppColors.dollarLime,
                    barWidth: isDesktop ? 3 : 2.5,
                    isStrokeCapRound: true,
                    dotData: FlDotData(
                      show: true,
                      getDotPainter: (spot, percent, barData, index) {
                        final isLast = index == spots.length - 1;
                        return FlDotCirclePainter(
                          radius: isLast ? 4.5 : 3.5,
                          color: AppColors.dollarLime,
                          strokeWidth: 1.8,
                          strokeColor: c.card,
                        );
                      },
                    ),
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          AppColors.dollarLime.withValues(alpha: 0.36),
                          AppColors.dollarLime.withValues(alpha: 0.0),
                        ],
                      ),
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

class _KpiBox extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;

  const _KpiBox({
    required this.label,
    required this.value,
    required this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.sakuColors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: c.sub,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTheme.tabular(
              TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: valueColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
