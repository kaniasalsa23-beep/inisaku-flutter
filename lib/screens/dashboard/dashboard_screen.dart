import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/savings_goal_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/currency_provider.dart';
import '../../providers/finance_provider.dart';
import '../../providers/theme_provider.dart';
import '../../theme/app_theme.dart';
import '../../utils/formatters.dart';
import '../../widgets/cash_flow_chart.dart';
import '../../widgets/currency_rates_card.dart';
import '../../widgets/hero_balance_card.dart';
import '../../widgets/transaction_item_card.dart';
import '../../widgets/wallet_badge.dart';

class DashboardScreen extends StatelessWidget {
  final ValueChanged<int> onNavigateTab;

  const DashboardScreen({
    super.key,
    required this.onNavigateTab,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.sakuColors;
    final auth = context.watch<AuthProvider>();
    final finance = context.watch<FinanceProvider>();
    final currency = context.watch<CurrencyProvider>();
    final themeProv = context.watch<ThemeProvider>();
    final isDesktop = MediaQuery.sizeOf(context).width >= 768;

    final userName = auth.currentUser?.name.trim() ?? 'Pengguna';
    final firstName = userName.split(' ').first;
    final now = DateTime.now();

    if (isDesktop) {
      return SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 34, vertical: 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Dashboard Keuangan',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: c.text,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Halo, $firstName • Ringkasan arus kas bulan ${AppFormatters.formatMonthYearShort(now)}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: c.sub,
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    InkWell(
                      onTap: () => onNavigateTab(3),
                      borderRadius: BorderRadius.circular(AppRadius.control),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 9,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.dollarLime,
                          borderRadius: BorderRadius.circular(AppRadius.control),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.add, size: 15, color: AppColors.darkBg),
                            SizedBox(width: 5),
                            Text(
                              'Transaksi',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.darkBg,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    SakuIconButton(
                      icon: themeProv.isDarkMode
                          ? Icons.wb_sunny_outlined
                          : Icons.dark_mode_outlined,
                      iconColor: themeProv.isDarkMode ? c.gold : c.text,
                      onTap: themeProv.toggleTheme,
                      tooltip: themeProv.isDarkMode ? 'Mode Siang' : 'Mode Malam',
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 132,
                  child: Column(
                    children: [
                      HeroBalanceCard(
                        balance: finance.totalBalance,
                        lastUpdated: now,
                        isDesktop: true,
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: _StatCard(
                              title: 'Total Pemasukan',
                              amount: finance.totalIncome,
                              isIncome: true,
                              isDesktop: true,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: _StatCard(
                              title: 'Total Pengeluaran',
                              amount: finance.totalExpense,
                              isIncome: false,
                              isDesktop: true,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      CashFlowChart(
                        data: finance.sixMonthCashFlow,
                        isDesktop: true,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  flex: 100,
                  child: Column(
                    children: [
                      CurrencyRatesCard(
                        rates: currency.rates,
                        isLoading: currency.isLoading,
                        onRefresh: currency.loadRates,
                        isDesktop: true,
                      ),
                      const SizedBox(height: 16),
                      _PrimaryGoalMiniCard(
                        goal: finance.primaryGoal,
                        onTap: () => onNavigateTab(2),
                        isDesktop: true,
                      ),
                      const SizedBox(height: 16),
                      _RecentTransactionsCard(
                        finance: finance,
                        onSeeAll: () => onNavigateTab(1),
                        isDesktop: true,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }

    // Mobile layout
    final recent = finance.recentTransactions.take(2).toList();
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const WalletBadge(size: 36),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Ini Saku',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: c.text,
                        ),
                      ),
                      Text(
                        'Halo, $firstName',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: c.sub,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              SakuIconButton(
                icon: themeProv.isDarkMode
                    ? Icons.wb_sunny_outlined
                    : Icons.dark_mode_outlined,
                iconColor: themeProv.isDarkMode ? c.gold : c.text,
                onTap: themeProv.toggleTheme,
                tooltip: themeProv.isDarkMode ? 'Mode Siang' : 'Mode Malam',
              ),
            ],
          ),
          const SizedBox(height: 12),
          HeroBalanceCard(
            balance: finance.totalBalance,
            lastUpdated: now,
            isDesktop: false,
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  title: 'Pemasukan',
                  amount: finance.totalIncome,
                  isIncome: true,
                  isDesktop: false,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StatCard(
                  title: 'Pengeluaran',
                  amount: finance.totalExpense,
                  isIncome: false,
                  isDesktop: false,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          CashFlowChart(
            data: finance.sixMonthCashFlow,
            isDesktop: false,
          ),
          const SizedBox(height: 10),
          CurrencyRatesCard(
            rates: currency.rates,
            isLoading: currency.isLoading,
            onRefresh: currency.loadRates,
            isDesktop: false,
          ),
          const SizedBox(height: 10),
          _PrimaryGoalMiniCard(
            goal: finance.primaryGoal,
            onTap: () => onNavigateTab(2),
            isDesktop: false,
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Transaksi Terakhir',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: c.text,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () => onNavigateTab(1),
                child: Text(
                  'Lihat Semua',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: c.income,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (recent.isEmpty)
            _EmptyTxPrompt(onAdd: () => onNavigateTab(3))
          else
            Column(
              children: [
                for (int i = 0; i < recent.length; i++) ...[
                  TransactionItemCard(
                    transaction: recent[i],
                    compact: true,
                  ),
                  if (i < recent.length - 1) const SizedBox(height: 8),
                ],
              ],
            ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final double amount;
  final bool isIncome;
  final bool isDesktop;

  const _StatCard({
    required this.title,
    required this.amount,
    required this.isIncome,
    required this.isDesktop,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.sakuColors;
    final valColor = isIncome ? c.income : c.expense;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 16 : 11,
        vertical: isDesktop ? 14 : 9,
      ),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: c.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                isIncome
                    ? Icons.south_west_rounded
                    : Icons.north_east_rounded,
                size: isDesktop ? 15 : 13,
                color: valColor,
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: isDesktop ? 12.5 : 11.5,
                    fontWeight: FontWeight.w600,
                    color: c.sub,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            AppFormatters.formatRupiah(
              amount,
              withSign: true,
              isIncome: isIncome,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTheme.tabular(
              TextStyle(
                fontSize: isDesktop ? 19 : 14.5,
                fontWeight: FontWeight.w700,
                color: valColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PrimaryGoalMiniCard extends StatelessWidget {
  final SavingsGoalModel? goal;
  final VoidCallback onTap;
  final bool isDesktop;

  const _PrimaryGoalMiniCard({
    required this.goal,
    required this.onTap,
    required this.isDesktop,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.sakuColors;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.card),
      child: Container(
        padding: EdgeInsets.all(isDesktop ? 16 : 11),
        decoration: BoxDecoration(
          color: c.card,
          borderRadius: BorderRadius.circular(AppRadius.card),
          border: Border.all(color: c.border),
        ),
        child: goal == null
            ? Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'Belum ada target tabungan',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: c.sub,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '+ Buat Target',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: c.income,
                    ),
                  ),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          'Target Utama • ${goal!.title}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: isDesktop ? 14 : 12.5,
                            fontWeight: FontWeight.w700,
                            color: c.text,
                          ),
                        ),
                      ),
                      Text(
                        '${goal!.percentage}%',
                        style: AppTheme.tabular(
                          TextStyle(
                            fontSize: isDesktop ? 14 : 11.5,
                            fontWeight: FontWeight.w700,
                            color: c.income,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: isDesktop ? 10 : 6),
                  Container(
                    width: double.infinity,
                    height: isDesktop ? 7 : 6,
                    decoration: BoxDecoration(
                      color: c.bg,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                      border: Border.all(color: c.border),
                    ),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: FractionallySizedBox(
                        widthFactor: goal!.progress,
                        child: Container(
                          decoration: BoxDecoration(
                            color: AppColors.dollarLime,
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: isDesktop ? 8 : 5),
                  Text(
                    '${AppFormatters.formatRupiah(goal!.savedAmount)} / ${AppFormatters.formatRupiah(goal!.targetAmount)} • ${goal!.percentage}%',
                    style: AppTheme.tabular(
                      TextStyle(
                        fontSize: isDesktop ? 12 : 11,
                        fontWeight: FontWeight.w500,
                        color: c.sub,
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _RecentTransactionsCard extends StatelessWidget {
  final FinanceProvider finance;
  final VoidCallback onSeeAll;
  final bool isDesktop;

  const _RecentTransactionsCard({
    required this.finance,
    required this.onSeeAll,
    required this.isDesktop,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.sakuColors;
    final items = finance.recentTransactions.take(3).toList();

    return Container(
      padding: const EdgeInsets.all(16),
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
            children: [
              Expanded(
                child: Text(
                  'Transaksi Terakhir',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: c.text,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: onSeeAll,
                child: Text(
                  'Lihat Semua',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: c.income,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (items.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Center(
                child: Text(
                  'Belum ada transaksi tercatat.',
                  style: TextStyle(fontSize: 13, color: c.sub),
                ),
              ),
            )
          else
            Column(
              children: [
                for (int i = 0; i < items.length; i++) ...[
                  TransactionItemCard(
                    transaction: items[i],
                    useBgSurface: true,
                  ),
                  if (i < items.length - 1) const SizedBox(height: 10),
                ],
              ],
            ),
        ],
      ),
    );
  }
}

class _EmptyTxPrompt extends StatelessWidget {
  final VoidCallback onAdd;

  const _EmptyTxPrompt({required this.onAdd});

  @override
  Widget build(BuildContext context) {
    final c = context.sakuColors;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: c.border),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              'Belum ada transaksi',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 13, color: c.sub),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: onAdd,
            child: Text(
              '+ Tambah',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: c.income,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
