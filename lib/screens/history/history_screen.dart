import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/transaction_model.dart';
import '../../providers/finance_provider.dart';
import '../../theme/app_theme.dart';
import '../../utils/formatters.dart';
import '../../utils/safe_dialog.dart';
import '../../widgets/transaction_item_card.dart';
import '../../widgets/wallet_badge.dart';
import '../transaction_form/transaction_form_screen.dart';

class HistoryScreen extends StatefulWidget {
  final VoidCallback onAddTap;

  const HistoryScreen({
    super.key,
    required this.onAddTap,
  });

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(
      text: context.read<FinanceProvider>().searchQuery,
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openEdit(TransactionModel tx) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TransactionFormScreen(
          initialTransaction: tx,
          onSaved: () => Navigator.of(context).pop(),
          onCancel: () => Navigator.of(context).pop(),
        ),
      ),
    );
  }

  Future<void> _confirmDelete(TransactionModel tx) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final c = context.sakuColors;
    final finance = context.read<FinanceProvider>();
    final confirmed = await showSafeDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: c.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.card),
          side: BorderSide(color: c.border),
        ),
        title: Text(
          'Hapus Transaksi?',
          style: TextStyle(color: c.text, fontWeight: FontWeight.w700),
        ),
        content: Text(
          'Transaksi "${tx.title}" sebesar ${AppFormatters.formatRupiah(tx.amount)} akan dihapus permanen.',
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
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await finance.deleteTransaction(tx.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.sakuColors;
    final finance = context.watch<FinanceProvider>();
    final items = finance.filteredTransactions;
    final isDesktop = MediaQuery.sizeOf(context).width >= 768;

    if (isDesktop) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 34, vertical: 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Riwayat Transaksi',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: c.text,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Cari, filter, ubah, atau hapus catatan pemasukan & pengeluaran',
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
                InkWell(
                  onTap: widget.onAddTap,
                  borderRadius: BorderRadius.circular(AppRadius.control),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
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
                          'Tambah Transaksi',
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
              ],
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: _SearchField(
                    controller: _searchController,
                    hint: 'Cari judul atau kategori transaksi...',
                    onChanged: finance.setSearchQuery,
                  ),
                ),
                const Spacer(),
                _FilterPills(
                  activeFilter: finance.filter,
                  onSelected: finance.setFilter,
                ),
              ],
            ),
            const SizedBox(height: 18),
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: c.card,
                  borderRadius: BorderRadius.circular(AppRadius.card),
                  border: Border.all(color: c.border),
                ),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        border: Border(bottom: BorderSide(color: c.border)),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 20,
                            child: Text('Transaksi', style: _headStyle(c)),
                          ),
                          Expanded(
                            flex: 11,
                            child: Text('Kategori', style: _headStyle(c)),
                          ),
                          Expanded(
                            flex: 10,
                            child: Text('Tanggal', style: _headStyle(c)),
                          ),
                          Expanded(
                            flex: 11,
                            child: Text('Nominal', style: _headStyle(c)),
                          ),
                          SizedBox(
                            width: 88,
                            child: Text(
                              'Aksi',
                              textAlign: TextAlign.right,
                              style: _headStyle(c),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: items.isEmpty
                          ? Center(
                              child: Text(
                                'Tidak ada transaksi yang cocok.',
                                style: TextStyle(fontSize: 13.5, color: c.sub),
                              ),
                            )
                          : ListView.separated(
                              itemCount: items.length,
                              separatorBuilder: (_, _) =>
                                  Divider(height: 1, color: c.border),
                              itemBuilder: (context, index) {
                                final tx = items[index];
                                return _DesktopTableRow(
                                  transaction: tx,
                                  onEdit: () => _openEdit(tx),
                                  onDelete: () => _confirmDelete(tx),
                                );
                              },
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

    // Mobile layout
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Riwayat Transaksi',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: c.text,
                ),
              ),
              SakuIconButton(
                icon: Icons.add_rounded,
                onTap: widget.onAddTap,
                tooltip: 'Tambah Transaksi',
              ),
            ],
          ),
          const SizedBox(height: 12),
          _SearchField(
            controller: _searchController,
            hint: 'Cari judul transaksi...',
            onChanged: finance.setSearchQuery,
          ),
          const SizedBox(height: 12),
          _FilterPills(
            activeFilter: finance.filter,
            onSelected: finance.setFilter,
          ),
          const SizedBox(height: 12),
          Expanded(
            child: items.isEmpty
                ? Center(
                    child: Text(
                      'Tidak ada transaksi yang cocok.',
                      style: TextStyle(fontSize: 13.5, color: c.sub),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.only(bottom: 18),
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 9),
                    itemBuilder: (context, index) {
                      final tx = items[index];
                      return TransactionItemCard(
                        transaction: tx,
                        showActions: true,
                        onEdit: () => _openEdit(tx),
                        onDelete: () => _confirmDelete(tx),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  TextStyle _headStyle(IniSakuColors c) => TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        color: c.sub,
      );
}

class _SearchField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final ValueChanged<String> onChanged;

  const _SearchField({
    required this.controller,
    required this.hint,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.sakuColors;
    return SizedBox(
      height: 44,
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        style: TextStyle(fontSize: 13.5, color: c.text),
        decoration: InputDecoration(
          hintText: hint,
          contentPadding: const EdgeInsets.symmetric(vertical: 10),
          prefixIcon: Icon(Icons.search_rounded, size: 18, color: c.sub),
          suffixIcon: controller.text.isNotEmpty
              ? IconButton(
                  onPressed: () {
                    controller.clear();
                    onChanged('');
                  },
                  icon: Icon(Icons.close_rounded, size: 16, color: c.sub),
                )
              : null,
        ),
      ),
    );
  }
}

class _FilterPills extends StatelessWidget {
  final TransactionFilter activeFilter;
  final ValueChanged<TransactionFilter> onSelected;

  const _FilterPills({
    required this.activeFilter,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _FilterChip(
          label: 'Semua',
          active: activeFilter == TransactionFilter.all,
          onTap: () => onSelected(TransactionFilter.all),
        ),
        _FilterChip(
          label: 'Pemasukan',
          active: activeFilter == TransactionFilter.income,
          onTap: () => onSelected(TransactionFilter.income),
        ),
        _FilterChip(
          label: 'Pengeluaran',
          active: activeFilter == TransactionFilter.expense,
          onTap: () => onSelected(TransactionFilter.expense),
        ),
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.sakuColors;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.pill),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: active ? AppColors.dollarLime : c.card,
          borderRadius: BorderRadius.circular(AppRadius.pill),
          border: Border.all(
            color: active ? AppColors.dollarLime : c.border,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: active ? FontWeight.w700 : FontWeight.w600,
            color: active ? AppColors.darkBg : c.sub,
          ),
        ),
      ),
    );
  }
}

class _DesktopTableRow extends StatelessWidget {
  final TransactionModel transaction;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _DesktopTableRow({
    required this.transaction,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.sakuColors;
    final isIncome = transaction.isIncome;
    final amountColor = isIncome ? c.income : c.expense;
    final iconBg = isIncome
        ? c.income.withValues(alpha: c.isDark ? 0.14 : 0.12)
        : c.expense.withValues(alpha: 0.14);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
      child: Row(
        children: [
          Expanded(
            flex: 20,
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: iconBg,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    categoryIconFor(transaction.category, isIncome),
                    size: 16,
                    color: amountColor,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    transaction.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: c.text,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 11,
            child: Align(
              alignment: Alignment.centerLeft,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: c.bg,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  border: Border.all(color: c.border),
                ),
                child: Text(
                  transaction.category,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: c.text,
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            flex: 10,
            child: Text(
              AppFormatters.formatDateShort(transaction.date),
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: c.sub,
              ),
            ),
          ),
          Expanded(
            flex: 11,
            child: Text(
              AppFormatters.formatRupiah(
                transaction.amount,
                withSign: true,
                isIncome: isIncome,
              ),
              style: AppTheme.tabular(
                TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: amountColor,
                ),
              ),
            ),
          ),
          SizedBox(
            width: 88,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                InkWell(
                  onTap: onEdit,
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: c.bg,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: c.border),
                    ),
                    child: Icon(Icons.edit_outlined, size: 14, color: c.sub),
                  ),
                ),
                const SizedBox(width: 6),
                InkWell(
                  onTap: onDelete,
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: AppColors.expenseRed.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: AppColors.expenseRed.withValues(alpha: 0.35),
                      ),
                    ),
                    child: const Icon(
                      Icons.delete_outline_rounded,
                      size: 14,
                      color: AppColors.expenseRed,
                    ),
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
