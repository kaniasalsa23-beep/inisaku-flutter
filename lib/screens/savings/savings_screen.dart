import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../models/savings_goal_model.dart';
import '../../providers/finance_provider.dart';
import '../../theme/app_theme.dart';
import '../../utils/formatters.dart';
import '../../widgets/savings_goal_card.dart';
import '../../widgets/savings_growth_chart.dart';

class SavingsScreen extends StatelessWidget {
  const SavingsScreen({super.key});

  Future<void> _showGoalDialog(
    BuildContext context, {
    SavingsGoalModel? existing,
  }) async {
    final c = context.sakuColors;
    final formKey = GlobalKey<FormState>();
    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    final targetCtrl = TextEditingController(
      text: existing != null ? existing.targetAmount.round().toString() : '',
    );
    final savedCtrl = TextEditingController(
      text: existing != null ? existing.savedAmount.round().toString() : '0',
    );
    String selectedIcon = existing?.iconKey ?? 'laptop';
    DateTime targetDate = existing?.targetDate ??
        DateTime(DateTime.now().year + 1, DateTime.now().month, 1);

    const iconChoices = [
      ('laptop', 'Laptop'),
      ('shield', 'Darurat'),
      ('plane', 'Liburan'),
      ('home', 'Rumah'),
      ('car', 'Kendaraan'),
      ('school', 'Pendidikan'),
    ];

    await showDialog<void>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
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
                  key: formKey,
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
                          controller: titleCtrl,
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
                          controller: targetCtrl,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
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
                          controller: savedCtrl,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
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
                            final picked = await showDatePicker(
                              context: ctx,
                              initialDate: targetDate,
                              firstDate: DateTime(2024),
                              lastDate: DateTime(2035),
                            );
                            if (picked != null) {
                              setModalState(() => targetDate = picked);
                            }
                          },
                          borderRadius: BorderRadius.circular(AppRadius.control),
                          child: Container(
                            height: 44,
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              color: c.bg,
                              borderRadius:
                                  BorderRadius.circular(AppRadius.control),
                              border: Border.all(color: c.border),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  AppFormatters.formatMonthYearShort(targetDate),
                                  style: TextStyle(color: c.text, fontSize: 13.5),
                                ),
                                Icon(Icons.calendar_today_outlined,
                                    size: 16, color: c.sub),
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
                          children: iconChoices.map((pair) {
                            final key = pair.$1;
                            final label = pair.$2;
                            final active = selectedIcon == key;
                            return InkWell(
                              onTap: () =>
                                  setModalState(() => selectedIcon = key),
                              borderRadius:
                                  BorderRadius.circular(AppRadius.pill),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: active ? AppColors.dollarLime : c.bg,
                                  borderRadius:
                                      BorderRadius.circular(AppRadius.pill),
                                  border: Border.all(
                                    color: active
                                        ? AppColors.dollarLime
                                        : c.border,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      goalIconFor(key),
                                      size: 14,
                                      color:
                                          active ? AppColors.darkBg : c.sub,
                                    ),
                                    const SizedBox(width: 5),
                                    Text(
                                      label,
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w600,
                                        color:
                                            active ? AppColors.darkBg : c.sub,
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
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: Text('Batal', style: TextStyle(color: c.sub)),
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (!(formKey.currentState?.validate() ?? false)) return;
                    final targetAmt =
                        double.tryParse(targetCtrl.text) ?? 0;
                    final savedAmt =
                        double.tryParse(savedCtrl.text) ?? 0;
                    final finance = context.read<FinanceProvider>();
                    final goal = SavingsGoalModel(
                      id: existing?.id ??
                          'goal_${DateTime.now().microsecondsSinceEpoch}',
                      title: titleCtrl.text.trim(),
                      targetAmount: targetAmt,
                      savedAmount: savedAmt,
                      targetDate: targetDate,
                      iconKey: selectedIcon,
                    );
                    if (existing == null) {
                      await finance.addSavingsGoal(goal);
                    } else {
                      await finance.updateSavingsGoal(goal);
                    }
                    if (ctx.mounted) Navigator.of(ctx).pop();
                  },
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
          },
        );
      },
    );
  }

  Future<void> _showDepositDialog(
    BuildContext context,
    SavingsGoalModel goal,
  ) async {
    final c = context.sakuColors;
    final finance = context.read<FinanceProvider>();
    final availableBalance = finance.totalBalance;
    final amountCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();
    const presets = [50000, 100000, 250000, 500000];
    String? submitError;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: c.card,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.card),
            side: BorderSide(color: c.border),
          ),
          title: Text(
            '+ Nabung • ${goal.title}',
            style: TextStyle(
              fontSize: 16.5,
              fontWeight: FontWeight.w700,
              color: c.text,
            ),
          ),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Terkumpul ${AppFormatters.formatRupiah(goal.savedAmount)} dari ${AppFormatters.formatRupiah(goal.targetAmount)}',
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
                  controller: amountCtrl,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  onChanged: (_) {
                    if (submitError != null) {
                      setDialogState(() => submitError = null);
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
                    final latestBalance = finance.totalBalance;
                    if (amt > latestBalance) {
                      return 'Saldo tidak mencukupi. Saldo tersedia: ${AppFormatters.formatRupiah(latestBalance)}.';
                    }
                    return null;
                  },
                ),
                if (submitError != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    submitError!,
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
                  children: presets.map((val) {
                    return InkWell(
                      onTap: () {
                        amountCtrl.text = val.toString();
                        if (submitError != null) {
                          setDialogState(() => submitError = null);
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
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text('Batal', style: TextStyle(color: c.sub)),
            ),
            ElevatedButton(
              onPressed: () async {
                if (!(formKey.currentState?.validate() ?? false)) return;
                final amt = double.tryParse(amountCtrl.text) ?? 0;
                final error = await finance.depositToGoal(goal.id, amt);
                if (!ctx.mounted) return;
                if (error != null) {
                  setDialogState(() => submitError = error);
                  return;
                }
                Navigator.of(ctx).pop();
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Setoran ${AppFormatters.formatRupiah(amt)} ke ${goal.title} berhasil dicatat.',
                    ),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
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
        ),
      ),
    );
  }

  Future<void> _confirmDeleteGoal(
    BuildContext context,
    SavingsGoalModel goal,
  ) async {
    final c = context.sakuColors;
    final confirmed = await showDialog<bool>(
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
    if (confirmed == true && context.mounted) {
      await context.read<FinanceProvider>().deleteSavingsGoal(goal.id);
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
