import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../models/savings_goal_model.dart';
import '../../providers/finance_provider.dart';
import '../../theme/app_theme.dart';
import '../../utils/formatters.dart';
import '../../utils/safe_dialog.dart';
import '../../widgets/savings_goal_card.dart';
import '../../widgets/savings_growth_chart.dart';

class SavingsScreen extends StatelessWidget {
  const SavingsScreen({super.key});

  Future<void> _showGoalDialog(
    BuildContext context, {
    SavingsGoalModel? existing,
  }) async {
    FocusManager.instance.primaryFocus?.unfocus();
    await showSafeDialog<bool>(
      context: context,
      builder: (_) => _GoalFormDialog(existing: existing),
    );
  }

  Future<void> _showDepositDialog(
    BuildContext context,
    SavingsGoalModel goal,
  ) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final messenger = ScaffoldMessenger.maybeOf(context);
    final depositedAmount = await showSafeDialog<double>(
      context: context,
      builder: (_) => _DepositDialog(goal: goal),
    );
    if (depositedAmount != null && messenger != null) {
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            'Setoran ${AppFormatters.formatRupiah(depositedAmount)} ke ${goal.title} berhasil dicatat.',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _confirmDeleteGoal(
    BuildContext context,
    SavingsGoalModel goal,
  ) async {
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
          'Hapus Target?',
          style: TextStyle(color: c.text, fontWeight: FontWeight.w700),
        ),
        content: Text(
          'Target "${goal.title}" akan dihapus permanen.',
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
      await finance.deleteSavingsGoal(goal.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.sakuColors;
    final finance = context.watch<FinanceProvider>();
    final goals = finance.goals;
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = width >= 768;

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 34 : 18,
        vertical: isDesktop ? 28 : 14,
      ),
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
                      'Target Tabungan',
                      style: TextStyle(
                        fontSize: isDesktop ? 22 : 18,
                        fontWeight: FontWeight.w700,
                        color: c.text,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isDesktop
                          ? 'Pantau akumulasi tabungan dan progres setiap tujuan finansial'
                          : '${goals.length} target aktif',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: c.sub,
                      ),
                    ),
                  ],
                ),
              ),
              InkWell(
                onTap: () => _showGoalDialog(context),
                borderRadius: BorderRadius.circular(AppRadius.control),
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: isDesktop ? 16 : 12,
                    vertical: isDesktop ? 10 : 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.dollarLime,
                    borderRadius: BorderRadius.circular(AppRadius.control),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.add, size: 15, color: AppColors.darkBg),
                      const SizedBox(width: 4),
                      Text(
                        isDesktop ? 'Tambah Target' : 'Target',
                        style: const TextStyle(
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
          SizedBox(height: isDesktop ? 18 : 12),
          SavingsGrowthChart(
            points: finance.sixMonthSavingsGrowth,
            totalSaved: finance.totalSavedAmount,
            totalTarget: finance.totalTargetAmount,
            overallPercentage: finance.overallSavingsPercentage,
            monthlyGrowth: finance.thisMonthSavingsGrowth,
            monthlyGrowthPercent: finance.thisMonthSavingsGrowthPercent,
            isDesktop: isDesktop,
          ),
          SizedBox(height: isDesktop ? 18 : 12),
          if (goals.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: c.card,
                borderRadius: BorderRadius.circular(AppRadius.card),
                border: Border.all(color: c.border),
              ),
              child: Column(
                children: [
                  Icon(Icons.savings_outlined, size: 36, color: c.sub),
                  const SizedBox(height: 10),
                  Text(
                    'Belum ada target tabungan.',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: c.text,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Tekan tombol "+ Target" untuk membuat tujuan tabungan pertamamu.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12.5, color: c.sub),
                  ),
                ],
              ),
            )
          else if (isDesktop)
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: width >= 1100 ? 3 : 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                mainAxisExtent: 175,
              ),
              itemCount: goals.length,
              itemBuilder: (context, index) {
                final g = goals[index];
                return SavingsGoalCard(
                  goal: g,
                  isDesktop: true,
                  onDeposit: () => _showDepositDialog(context, g),
                  onEdit: () => _showGoalDialog(context, existing: g),
                  onDelete: () => _confirmDeleteGoal(context, g),
                );
              },
            )
          else
            Column(
              children: [
                for (int i = 0; i < goals.length; i++) ...[
                  SavingsGoalCard(
                    goal: goals[i],
                    isDesktop: false,
                    onDeposit: () => _showDepositDialog(context, goals[i]),
                    onEdit: () =>
                        _showGoalDialog(context, existing: goals[i]),
                    onDelete: () => _confirmDeleteGoal(context, goals[i]),
                  ),
                  if (i < goals.length - 1) const SizedBox(height: 10),
                ],
              ],
            ),
        ],
      ),
    );
  }
}

class _GoalFormDialog extends StatefulWidget {
  final SavingsGoalModel? existing;

  const _GoalFormDialog({this.existing});

  @override
  State<_GoalFormDialog> createState() => _GoalFormDialogState();
}

class _GoalFormDialogState extends State<_GoalFormDialog> {
  static const _iconChoices = [
    ('laptop', 'Laptop'),
    ('shield', 'Darurat'),
    ('plane', 'Liburan'),
    ('home', 'Rumah'),
    ('car', 'Kendaraan'),
    ('school', 'Pendidikan'),
  ];

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _targetCtrl;
  late final TextEditingController _savedCtrl;
  late String _selectedIcon;
  late DateTime _targetDate;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _titleCtrl = TextEditingController(text: existing?.title ?? '');
    _targetCtrl = TextEditingController(
      text: existing != null ? existing.targetAmount.round().toString() : '',
    );
    _savedCtrl = TextEditingController(
      text: existing != null ? existing.savedAmount.round().toString() : '0',
    );
    _selectedIcon = existing?.iconKey ?? 'laptop';
    _targetDate = existing?.targetDate ??
        DateTime(DateTime.now().year + 1, DateTime.now().month, 1);
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _targetCtrl.dispose();
    _savedCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitting) return;
    FocusManager.instance.primaryFocus?.unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _submitting = true);
    final existing = widget.existing;
    final targetAmt = double.tryParse(_targetCtrl.text) ?? 0;
    final savedAmt = double.tryParse(_savedCtrl.text) ?? 0;
    final finance = context.read<FinanceProvider>();
    final goal = SavingsGoalModel(
      id: existing?.id ?? 'goal_${DateTime.now().microsecondsSinceEpoch}',
      title: _titleCtrl.text.trim(),
      targetAmount: targetAmt,
      savedAmount: savedAmt,
      targetDate: _targetDate,
      iconKey: _selectedIcon,
    );
    if (existing == null) {
      await finance.addSavingsGoal(goal);
    } else {
      await finance.updateSavingsGoal(goal);
    }
    if (!mounted) return;
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.sakuColors;
    final existing = widget.existing;

    return AlertDialog(
      backgroundColor: c.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.card),
        side: BorderSide(color: c.border),
      ),
      title: Text(
        existing == null ? 'Tambah Target Tabungan' : 'Edit Target Tabungan',
        style: TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w700,
          color: c.text,
        ),
      ),
      content: SizedBox(
        width: 400,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Nama Target',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: c.sub,
                  ),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _titleCtrl,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    hintText: 'Contoh: Beli Laptop',
                  ),
                  validator: (v) => (v?.trim().isEmpty ?? true)
                      ? 'Nama target wajib diisi.'
                      : null,
                ),
                const SizedBox(height: 12),
                Text(
                  'Nominal Target (Rp)',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: c.sub,
                  ),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _targetCtrl,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.next,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: const InputDecoration(
                    prefixText: 'Rp ',
                    hintText: '12000000',
                  ),
                  validator: (v) {
                    final numVal = double.tryParse(v ?? '') ?? 0;
                    if (numVal <= 0) {
                      return 'Nominal target harus lebih dari 0.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                Text(
                  'Saldo Awal Terkumpul (Rp)',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: c.sub,
                  ),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _savedCtrl,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.done,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: const InputDecoration(
                    prefixText: 'Rp ',
                    hintText: '0',
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Target Tercapai',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: c.sub,
                  ),
                ),
                const SizedBox(height: 6),
                InkWell(
                  onTap: () async {
                    FocusManager.instance.primaryFocus?.unfocus();
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: _targetDate,
                      firstDate: DateTime(2024),
                      lastDate: DateTime(2035),
                    );
                    if (picked != null && mounted) {
                      setState(() => _targetDate = picked);
                    }
                  },
                  borderRadius: BorderRadius.circular(AppRadius.control),
                  child: Container(
                    height: 44,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: c.bg,
                      borderRadius: BorderRadius.circular(AppRadius.control),
                      border: Border.all(color: c.border),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          AppFormatters.formatMonthYearShort(_targetDate),
                          style: TextStyle(color: c.text, fontSize: 13.5),
                        ),
                        Icon(
                          Icons.calendar_today_outlined,
                          size: 16,
                          color: c.sub,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Ikon',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: c.sub,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _iconChoices.map((pair) {
                    final key = pair.$1;
                    final label = pair.$2;
                    final active = _selectedIcon == key;
                    return InkWell(
                      onTap: () => setState(() => _selectedIcon = key),
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: active ? AppColors.dollarLime : c.bg,
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                          border: Border.all(
                            color: active ? AppColors.dollarLime : c.border,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              goalIconFor(key),
                              size: 14,
                              color: active ? AppColors.darkBg : c.sub,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              label,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: active ? AppColors.darkBg : c.sub,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _submitting
              ? null
              : () {
                  FocusManager.instance.primaryFocus?.unfocus();
                  Navigator.of(context).pop(false);
                },
          child: Text('Batal', style: TextStyle(color: c.sub)),
        ),
        ElevatedButton(
          onPressed: _submitting ? null : _submit,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.dollarLime,
            foregroundColor: AppColors.darkBg,
            elevation: 0,
          ),
          child: const Text(
            'Simpan',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}

class _DepositDialog extends StatefulWidget {
  final SavingsGoalModel goal;

  const _DepositDialog({required this.goal});

  @override
  State<_DepositDialog> createState() => _DepositDialogState();
}

class _DepositDialogState extends State<_DepositDialog> {
  static const _presets = [50000, 100000, 250000, 500000];

  final _formKey = GlobalKey<FormState>();
  final _amountCtrl = TextEditingController();
  bool _submitting = false;
  String? _submitError;

  @override
  void dispose() {
    _amountCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitting) return;
    FocusManager.instance.primaryFocus?.unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() {
      _submitting = true;
      _submitError = null;
    });

    final amt = double.tryParse(_amountCtrl.text) ?? 0;
    final finance = context.read<FinanceProvider>();
    final error = await finance.depositToGoal(widget.goal.id, amt);

    if (!mounted) return;
    if (error != null) {
      setState(() {
        _submitting = false;
        _submitError = error;
      });
      return;
    }

    Navigator.of(context).pop(amt);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.sakuColors;
    final finance = context.watch<FinanceProvider>();
    final availableBalance = finance.totalBalance;

    return AlertDialog(
      backgroundColor: c.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.card),
        side: BorderSide(color: c.border),
      ),
      title: Text(
        '+ Nabung • ${widget.goal.title}',
        style: TextStyle(
          fontSize: 16.5,
          fontWeight: FontWeight.w700,
          color: c.text,
        ),
      ),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Terkumpul ${AppFormatters.formatRupiah(widget.goal.savedAmount)} dari ${AppFormatters.formatRupiah(widget.goal.targetAmount)}',
                style: AppTheme.tabular(
                  TextStyle(fontSize: 12.5, color: c.sub),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Saldo tersedia: ${AppFormatters.formatRupiah(availableBalance)}',
                style: AppTheme.tabular(
                  TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: availableBalance > 0 ? c.income : c.expense,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _amountCtrl,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _submit(),
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                onChanged: (_) {
                  if (_submitError != null) {
                    setState(() => _submitError = null);
                  }
                },
                decoration: const InputDecoration(
                  prefixText: 'Rp ',
                  hintText: 'Masukkan nominal setoran',
                  errorMaxLines: 2,
                ),
                validator: (v) {
                  final amt = double.tryParse(v ?? '') ?? 0;
                  if (amt <= 0) return 'Nominal harus lebih dari 0.';
                  final latestBalance =
                      context.read<FinanceProvider>().totalBalance;
                  if (amt > latestBalance) {
                    return 'Saldo tidak mencukupi. Saldo tersedia: ${AppFormatters.formatRupiah(latestBalance)}.';
                  }
                  return null;
                },
              ),
              if (_submitError != null) ...[
                const SizedBox(height: 8),
                Text(
                  _submitError!,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.expenseRed,
                  ),
                ),
              ],
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _presets.map((val) {
                  return InkWell(
                    onTap: () {
                      _amountCtrl.text = val.toString();
                      if (_submitError != null) {
                        setState(() => _submitError = null);
                      }
                    },
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: c.bg,
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                        border: Border.all(color: c.border),
                      ),
                      child: Text(
                        '+${AppFormatters.formatRupiah(val.toDouble())}',
                        style: AppTheme.tabular(
                          TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: c.income,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _submitting
              ? null
              : () {
                  FocusManager.instance.primaryFocus?.unfocus();
                  Navigator.of(context).pop();
                },
          child: Text('Batal', style: TextStyle(color: c.sub)),
        ),
        ElevatedButton(
          onPressed: _submitting ? null : _submit,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.dollarLime,
            foregroundColor: AppColors.darkBg,
            elevation: 0,
          ),
          child: const Text(
            'Tambah Tabungan',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}
