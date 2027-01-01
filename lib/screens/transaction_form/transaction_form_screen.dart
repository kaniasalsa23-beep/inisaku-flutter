import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../models/transaction_model.dart';
import '../../providers/finance_provider.dart';
import '../../theme/app_theme.dart';
import '../../utils/formatters.dart';
import '../../widgets/wallet_badge.dart';

class TransactionFormScreen extends StatefulWidget {
  final TransactionModel? initialTransaction;
  final VoidCallback? onSaved;
  final VoidCallback? onCancel;

  const TransactionFormScreen({
    super.key,
    this.initialTransaction,
    this.onSaved,
    this.onCancel,
  });

  @override
  State<TransactionFormScreen> createState() => _TransactionFormScreenState();
}

class _TransactionFormScreenState extends State<TransactionFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amountController;
  late final TextEditingController _titleController;
  late final TextEditingController _noteController;

  late TransactionType _type;
  late String _category;
  late DateTime _selectedDate;
  bool _saving = false;

  static const List<String> _expenseCategories = [
    'Makanan',
    'Transport',
    'Tagihan',
    'Tabungan',
    'Belanja',
    'Hiburan',
    'Lainnya',
  ];

  static const List<String> _incomeCategories = [
    'Gaji',
    'Freelance',
    'Investasi',
    'Hadiah',
    'Lainnya',
  ];

  bool get _isEditing => widget.initialTransaction != null;

  @override
  void initState() {
    super.initState();
    final tx = widget.initialTransaction;
    _type = tx?.type ?? TransactionType.expense;
    _category = tx?.category ??
        (_type == TransactionType.expense ? 'Makanan' : 'Gaji');
    _selectedDate = tx?.date ?? DateTime.now();
    _amountController = TextEditingController(
      text: tx != null ? tx.amount.round().toString() : '',
    );
    _titleController = TextEditingController(text: tx?.title ?? '');
    _noteController = TextEditingController(text: tx?.note ?? '');
  }

  @override
  void dispose() {
    _amountController.dispose();
    _titleController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  List<String> get _availableCategories =>
      _type == TransactionType.expense ? _expenseCategories : _incomeCategories;

  void _switchType(TransactionType next) {
    if (_type == next) return;
    setState(() {
      _type = next;
      if (!_availableCategories.contains(_category)) {
        _category = _availableCategories.first;
      }
    });
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = DateTime(
          picked.year,
          picked.month,
          picked.day,
          _selectedDate.hour,
          _selectedDate.minute,
        );
      });
    }
  }

  Future<void> _submit() async {
    if (_saving) return;
    FocusManager.instance.primaryFocus?.unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final rawDigits = _amountController.text.replaceAll(RegExp(r'[^0-9]'), '');
    final amount = double.tryParse(rawDigits) ?? 0;

    setState(() => _saving = true);
    final finance = context.read<FinanceProvider>();

    final tx = TransactionModel(
      id: widget.initialTransaction?.id ??
          'tx_${DateTime.now().microsecondsSinceEpoch}',
      title: _titleController.text.trim(),
      amount: amount,
      type: _type,
      category: _category,
      date: _selectedDate,
      note: _noteController.text.trim(),
    );

    if (_isEditing) {
      await finance.updateTransaction(tx);
    } else {
      await finance.addTransaction(tx);
    }

    if (!mounted) return;
    setState(() => _saving = false);

    if (!_isEditing) {
      _amountController.clear();
      _titleController.clear();
      _noteController.clear();
      setState(() {
        _selectedDate = DateTime.now();
      });
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _isEditing
              ? 'Transaksi berhasil diperbarui.'
              : 'Transaksi berhasil disimpan.',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );

    widget.onSaved?.call();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.sakuColors;
    final isDesktop = MediaQuery.sizeOf(context).width >= 768;

    final bodyContent = Form(
      key: _formKey,
      child: isDesktop
          ? _buildDesktopCard(context, c)
          : _buildMobileBody(context, c),
    );

    if (_isEditing) {
      return Scaffold(
        backgroundColor: c.bg,
        body: SafeArea(child: bodyContent),
      );
    }

    return bodyContent;
  }

  Widget _buildDesktopCard(BuildContext context, IniSakuColors c) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 780),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 28),
            decoration: BoxDecoration(
              color: c.card,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: c.border),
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
                            _isEditing
                                ? 'Edit Transaksi'
                                : 'Tambah Transaksi Baru',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: c.text,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Catat pemasukan atau pengeluaran ke dalam buku kas',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: c.sub,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      width: 260,
                      child: _TypeSegmentedToggle(
                        type: _type,
                        onChanged: _switchType,
                        useBgSurface: true,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _fieldLabel('Nominal', c),
                          const SizedBox(height: 6),
                          _AmountInput(
                            controller: _amountController,
                            useBgSurface: true,
                          ),
                          const SizedBox(height: 14),
                          _fieldLabel('Judul Transaksi', c),
                          const SizedBox(height: 6),
                          _TitleInput(
                            controller: _titleController,
                            useBgSurface: true,
                          ),
                          const SizedBox(height: 14),
                          _fieldLabel('Kategori', c),
                          const SizedBox(height: 8),
                          _CategoryChips(
                            categories: _availableCategories,
                            selected: _category,
                            onSelected: (cat) =>
                                setState(() => _category = cat),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _fieldLabel('Tanggal', c),
                          const SizedBox(height: 6),
                          _DatePickerBox(
                            date: _selectedDate,
                            onTap: _pickDate,
                            useBgSurface: true,
                          ),
                          const SizedBox(height: 14),
                          _fieldLabel('Catatan (Opsional)', c),
                          const SizedBox(height: 6),
                          _NoteInput(
                            controller: _noteController,
                            maxLines: 5,
                            useBgSurface: true,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    if (widget.onCancel != null) ...[
                      OutlinedButton(
                        onPressed: widget.onCancel,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: c.sub,
                          side: BorderSide(color: c.border),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 22,
                            vertical: 14,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppRadius.control),
                          ),
                        ),
                        child: const Text(
                          'Batal',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                      const SizedBox(width: 12),
                    ],
                    SizedBox(
                      height: 48,
                      child: ElevatedButton.icon(
                        onPressed: _saving ? null : _submit,
                        icon: const Icon(Icons.save_outlined, size: 17),
                        label: Text(
                          _isEditing ? 'Perbarui Transaksi' : 'Simpan Transaksi',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.dollarLime,
                          foregroundColor: AppColors.darkBg,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppRadius.control),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMobileBody(BuildContext context, IniSakuColors c) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (widget.onCancel != null)
                SakuIconButton(
                  icon: Icons.arrow_back_rounded,
                  onTap: widget.onCancel,
                  tooltip: 'Kembali',
                )
              else
                const SizedBox(width: 36),
              Expanded(
                child: Text(
                  _isEditing ? 'Edit Transaksi' : 'Tambah Transaksi',
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: c.text,
                  ),
                ),
              ),
              const SizedBox(width: 36),
            ],
          ),
          const SizedBox(height: 14),
          _TypeSegmentedToggle(
            type: _type,
            onChanged: _switchType,
          ),
          const SizedBox(height: 14),
          _fieldLabel('Nominal', c),
          const SizedBox(height: 6),
          _AmountInput(controller: _amountController),
          const SizedBox(height: 14),
          _fieldLabel('Judul Transaksi', c),
          const SizedBox(height: 6),
          _TitleInput(controller: _titleController),
          const SizedBox(height: 14),
          _fieldLabel('Kategori', c),
          const SizedBox(height: 8),
          _CategoryChips(
            categories: _availableCategories,
            selected: _category,
            onSelected: (cat) => setState(() => _category = cat),
          ),
          const SizedBox(height: 14),
          _fieldLabel('Tanggal', c),
          const SizedBox(height: 6),
          _DatePickerBox(date: _selectedDate, onTap: _pickDate),
          const SizedBox(height: 14),
          _fieldLabel('Catatan (Opsional)', c),
          const SizedBox(height: 6),
          _NoteInput(controller: _noteController, maxLines: 3),
          const SizedBox(height: 20),
          SizedBox(
            height: 48,
            child: ElevatedButton.icon(
              onPressed: _saving ? null : _submit,
              icon: const Icon(Icons.save_outlined, size: 17),
              label: Text(
                _isEditing ? 'Perbarui Transaksi' : 'Simpan Transaksi',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.dollarLime,
                foregroundColor: AppColors.darkBg,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.control),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _fieldLabel(String label, IniSakuColors c) {
    return Text(
      label,
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: c.sub,
      ),
    );
  }
}

class _TypeSegmentedToggle extends StatelessWidget {
  final TransactionType type;
  final ValueChanged<TransactionType> onChanged;
  final bool useBgSurface;

  const _TypeSegmentedToggle({
    required this.type,
    required this.onChanged,
    this.useBgSurface = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.sakuColors;
    final isExpense = type == TransactionType.expense;

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: useBgSurface ? c.bg : c.card,
        borderRadius: BorderRadius.circular(AppRadius.control),
        border: Border.all(color: c.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: () => onChanged(TransactionType.expense),
              borderRadius: BorderRadius.circular(9),
              child: Container(
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isExpense
                      ? AppColors.expenseRed.withValues(alpha: 0.18)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(9),
                  border: isExpense
                      ? Border.all(
                          color: AppColors.expenseRed.withValues(alpha: 0.35),
                        )
                      : null,
                ),
                child: Text(
                  'Pengeluaran',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: isExpense ? AppColors.expenseRed : c.sub,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: InkWell(
              onTap: () => onChanged(TransactionType.income),
              borderRadius: BorderRadius.circular(9),
              child: Container(
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: !isExpense
                      ? AppColors.dollarLime.withValues(alpha: 0.18)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(9),
                  border: !isExpense
                      ? Border.all(
                          color: AppColors.dollarLime.withValues(alpha: 0.45),
                        )
                      : null,
                ),
                child: Text(
                  'Pemasukan',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: !isExpense ? c.income : c.sub,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AmountInput extends StatelessWidget {
  final TextEditingController controller;
  final bool useBgSurface;

  const _AmountInput({
    required this.controller,
    this.useBgSurface = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.sakuColors;
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      style: AppTheme.tabular(
        TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: c.text,
        ),
      ),
      decoration: InputDecoration(
        filled: true,
        fillColor: useBgSurface ? c.bg : c.card,
        prefixText: 'Rp ',
        prefixStyle: AppTheme.tabular(
          TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: c.text,
          ),
        ),
        suffixText: 'IDR',
        suffixStyle: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: c.income,
        ),
        hintText: '150000',
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.card),
          borderSide: const BorderSide(color: AppColors.dollarLime, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.card),
          borderSide: const BorderSide(color: AppColors.dollarLime, width: 2),
        ),
      ),
      validator: (value) {
        final v = double.tryParse(value ?? '') ?? 0;
        if (v <= 0) return 'Nominal harus lebih dari 0.';
        return null;
      },
    );
  }
}

class _TitleInput extends StatelessWidget {
  final TextEditingController controller;
  final bool useBgSurface;

  const _TitleInput({
    required this.controller,
    this.useBgSurface = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.sakuColors;
    return TextFormField(
      controller: controller,
      textCapitalization: TextCapitalization.sentences,
      decoration: InputDecoration(
        fillColor: useBgSurface ? c.bg : c.card,
        hintText: 'Contoh: Makan Siang Kantor',
      ),
      validator: (value) {
        if ((value?.trim() ?? '').isEmpty) return 'Judul transaksi wajib diisi.';
        return null;
      },
    );
  }
}

class _CategoryChips extends StatelessWidget {
  final List<String> categories;
  final String selected;
  final ValueChanged<String> onSelected;

  const _CategoryChips({
    required this.categories,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.sakuColors;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: categories.map((cat) {
        final active = cat == selected;
        return InkWell(
          onTap: () => onSelected(cat),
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
              cat,
              style: TextStyle(
                fontSize: 12,
                fontWeight: active ? FontWeight.w700 : FontWeight.w600,
                color: active ? AppColors.darkBg : c.sub,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _DatePickerBox extends StatelessWidget {
  final DateTime date;
  final VoidCallback onTap;
  final bool useBgSurface;

  const _DatePickerBox({
    required this.date,
    required this.onTap,
    this.useBgSurface = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.sakuColors;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.control),
      child: Container(
        height: 46,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: useBgSurface ? c.bg : c.card,
          borderRadius: BorderRadius.circular(AppRadius.control),
          border: Border.all(color: c.border),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(Icons.calendar_today_outlined, size: 16, color: c.sub),
                const SizedBox(width: 10),
                Text(
                  AppFormatters.formatDateLong(date),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: c.text,
                  ),
                ),
              ],
            ),
            Icon(Icons.keyboard_arrow_down_rounded, size: 18, color: c.sub),
          ],
        ),
      ),
    );
  }
}

class _NoteInput extends StatelessWidget {
  final TextEditingController controller;
  final int maxLines;
  final bool useBgSurface;

  const _NoteInput({
    required this.controller,
    required this.maxLines,
    this.useBgSurface = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.sakuColors;
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      decoration: InputDecoration(
        fillColor: useBgSurface ? c.bg : c.card,
        hintText: 'Tambahkan catatan transaksi...',
      ),
    );
  }
}
