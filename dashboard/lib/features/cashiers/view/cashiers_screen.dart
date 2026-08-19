import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_colors.dart';
import '../cubit/cashiers_cubit.dart';
import '../cubit/cashiers_state.dart';

class CashiersScreen extends StatelessWidget {
  const CashiersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => CashiersCubit(),
      child: const _CashiersView(),
    );
  }
}

class _CashiersView extends StatelessWidget {
  const _CashiersView();

  Widget _permBadge(String label, bool value) {
    return Container(
      margin: const EdgeInsets.only(left: 6),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: value
            ? AppColors.lightGreen
            : AppColors.grey.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: value ? AppColors.flagGreen : AppColors.grey,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'إدارة الكاشير',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            FilledButton.icon(
              onPressed: () => _showCreateCashierDialog(context),
              icon: const Icon(Icons.person_add_alt_1),
              label: const Text('كاشير جديد'),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Expanded(
          child: BlocConsumer<CashiersCubit, CashiersState>(
            listener: (context, state) {
              if (state is CashiersError) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.message),
                    backgroundColor: AppColors.starRed,
                  ),
                );
              }
            },
            builder: (context, state) {
              if (state is CashiersLoading) {
                return const Center(child: CircularProgressIndicator());
              }
              if (state is CashiersLoaded) {
                if (state.cashiers.isEmpty) {
                  return const Center(child: Text('لا يوجد كاشيرات بعد'));
                }
                return Card(
                  child: SingleChildScrollView(
                    child: DataTable(
                      columns: const [
                        DataColumn(label: Text('الاسم')),
                        DataColumn(label: Text('البريد الإلكتروني')),
                        DataColumn(label: Text('الصلاحيات')),
                        DataColumn(label: Text('الحالة')),
                        DataColumn(label: Text('إجراءات')),
                      ],
                      rows: state.cashiers
                          .map(
                            (cashier) => DataRow(
                              cells: [
                                DataCell(Text(cashier.name)),
                                DataCell(Text(cashier.email)),
                                DataCell(
                                  Row(
                                    children: [
                                      _permBadge('شحن', cashier.canTopup),
                                      _permBadge('سحب', cashier.canWithdraw),
                                      _permBadge(
                                        'إنشاء بطاقة',
                                        cashier.canCreateCard,
                                      ),
                                    ],
                                  ),
                                ),
                                DataCell(
                                  Text(
                                    cashier.isActive ? 'فعّال' : 'موقوف',
                                    style: TextStyle(
                                      color: cashier.isActive
                                          ? AppColors.flagGreen
                                          : AppColors.starRed,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                DataCell(
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        tooltip: 'تعديل الصلاحيات',
                                        icon: const Icon(
                                          Icons.tune,
                                          size: 20,
                                        ),
                                        onPressed: () =>
                                            _showPermissionsDialog(
                                              context,
                                              cashier,
                                            ),
                                      ),
                                      IconButton(
                                        tooltip: 'تصفير كلمة السر',
                                        icon: const Icon(
                                          Icons.lock_reset,
                                          size: 20,
                                        ),
                                        onPressed: () =>
                                            _showResetPasswordDialog(
                                              context,
                                              cashier,
                                            ),
                                      ),
                                      IconButton(
                                        tooltip: cashier.isActive
                                            ? 'تعطيل'
                                            : 'تفعيل',
                                        icon: Icon(
                                          cashier.isActive
                                              ? Icons.block
                                              : Icons.check_circle_outline,
                                          size: 20,
                                          color: cashier.isActive
                                              ? AppColors.starRed
                                              : AppColors.flagGreen,
                                        ),
                                        onPressed: () => context
                                            .read<CashiersCubit>()
                                            .toggleActive(cashier.id),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          )
                          .toList(),
                    ),
                  ),
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ),
      ],
    );
  }

  void _showCreateCashierDialog(BuildContext context) {
    final nameCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final passwordCtrl = TextEditingController();
    bool canTopup = true;
    bool canWithdraw = true;
    bool canCreateCard = false;
    final cubit = context.read<CashiersCubit>();

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('كاشير جديد'),
          content: SizedBox(
            width: 400,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'الاسم الكامل'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: emailCtrl,
                  decoration: const InputDecoration(
                    labelText: 'البريد الإلكتروني',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: passwordCtrl,
                  decoration: const InputDecoration(labelText: 'كلمة السر'),
                ),
                const SizedBox(height: 16),
                const Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    'الصلاحيات',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                CheckboxListTile(
                  value: canTopup,
                  onChanged: (v) => setState(() => canTopup = v ?? false),
                  title: const Text('شحن رصيد'),
                  controlAffinity: ListTileControlAffinity.leading,
                  dense: true,
                ),
                CheckboxListTile(
                  value: canWithdraw,
                  onChanged: (v) => setState(() => canWithdraw = v ?? false),
                  title: const Text('سحب/خصم رصيد'),
                  controlAffinity: ListTileControlAffinity.leading,
                  dense: true,
                ),
                CheckboxListTile(
                  value: canCreateCard,
                  onChanged: (v) => setState(() => canCreateCard = v ?? false),
                  title: const Text('إنشاء بطاقة جديدة'),
                  controlAffinity: ListTileControlAffinity.leading,
                  dense: true,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              onPressed: () async {
                if (nameCtrl.text.trim().isEmpty ||
                    emailCtrl.text.trim().isEmpty ||
                    passwordCtrl.text.isEmpty) {
                  return;
                }
                final ok = await cubit.createCashier(
                  name: nameCtrl.text.trim(),
                  email: emailCtrl.text.trim(),
                  password: passwordCtrl.text,
                  canTopup: canTopup,
                  canWithdraw: canWithdraw,
                  canCreateCard: canCreateCard,
                );
                if (ok && dialogContext.mounted) Navigator.pop(dialogContext);
              },
              child: const Text('إنشاء'),
            ),
          ],
        ),
      ),
    );
  }

  void _showPermissionsDialog(BuildContext context, CashierModel cashier) {
    bool canTopup = cashier.canTopup;
    bool canWithdraw = cashier.canWithdraw;
    bool canCreateCard = cashier.canCreateCard;
    final cubit = context.read<CashiersCubit>();

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text('صلاحيات — ${cashier.name}'),
          content: SizedBox(
            width: 360,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CheckboxListTile(
                  value: canTopup,
                  onChanged: (v) => setState(() => canTopup = v ?? false),
                  title: const Text('شحن رصيد'),
                  controlAffinity: ListTileControlAffinity.leading,
                ),
                CheckboxListTile(
                  value: canWithdraw,
                  onChanged: (v) => setState(() => canWithdraw = v ?? false),
                  title: const Text('سحب/خصم رصيد'),
                  controlAffinity: ListTileControlAffinity.leading,
                ),
                CheckboxListTile(
                  value: canCreateCard,
                  onChanged: (v) => setState(() => canCreateCard = v ?? false),
                  title: const Text('إنشاء بطاقة جديدة'),
                  controlAffinity: ListTileControlAffinity.leading,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              onPressed: () async {
                await cubit.updatePermissions(
                  cashier.id,
                  canTopup: canTopup,
                  canWithdraw: canWithdraw,
                  canCreateCard: canCreateCard,
                );
                if (dialogContext.mounted) Navigator.pop(dialogContext);
              },
              child: const Text('حفظ'),
            ),
          ],
        ),
      ),
    );
  }

  void _showResetPasswordDialog(BuildContext context, CashierModel cashier) {
    final passwordCtrl = TextEditingController();
    final cubit = context.read<CashiersCubit>();

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('تصفير كلمة سر — ${cashier.name}'),
        content: SizedBox(
          width: 360,
          child: TextField(
            controller: passwordCtrl,
            decoration: const InputDecoration(labelText: 'كلمة سر جديدة'),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () async {
              if (passwordCtrl.text.trim().isEmpty) return;
              final ok = await cubit.resetPassword(
                cashier.id,
                passwordCtrl.text.trim(),
              );
              if (dialogContext.mounted) {
                Navigator.pop(dialogContext);
                if (ok) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('تم تصفير كلمة السر بنجاح'),
                      backgroundColor: AppColors.flagGreen,
                    ),
                  );
                }
              }
            },
            child: const Text('تصفير'),
          ),
        ],
      ),
    );
  }
}
