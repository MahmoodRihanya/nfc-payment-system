import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_endpoints.dart';
import '../../../core/theme/app_colors.dart';
import '../cubit/super_admin_cubit.dart';
import '../cubit/super_admin_state.dart';

class SuperAdminScreen extends StatelessWidget {
  const SuperAdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SuperAdminCubit(),
      child: const _SuperAdminView(),
    );
  }
}

class _SuperAdminView extends StatelessWidget {
  const _SuperAdminView();

  String _roleLabel(String role) {
    switch (role) {
      case 'SUPER_ADMIN':
        return 'مدير النظام';
      case 'BUSINESS_ADMIN':
        return 'مدير الشركة';
      case 'CASHIER':
        return 'كاشير';
      default:
        return role;
    }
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
              'إدارة المدراء والموظفين',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            FilledButton.icon(
              onPressed: () => _showCreateAdminDialog(context),
              icon: const Icon(Icons.person_add_alt_1),
              label: const Text('حساب جديد'),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Expanded(
          child: BlocConsumer<SuperAdminCubit, SuperAdminState>(
            listener: (context, state) {
              if (state is SuperAdminError) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.message),
                    backgroundColor: AppColors.starRed,
                  ),
                );
              }
            },
            builder: (context, state) {
              if (state is SuperAdminLoading) {
                return const Center(child: CircularProgressIndicator());
              }
              if (state is SuperAdminLoaded) {
                if (state.admins.isEmpty) {
                  return const Center(child: Text('لا يوجد حسابات بعد'));
                }
                return Card(
                  child: SingleChildScrollView(
                    child: DataTable(
                      columns: const [
                        DataColumn(label: Text('الاسم')),
                        DataColumn(label: Text('البريد الإلكتروني')),
                        DataColumn(label: Text('الدور')),
                        DataColumn(label: Text('الفرع')),
                        DataColumn(label: Text('بطاقات فعّالة')),
                        DataColumn(label: Text('الحالة')),
                        DataColumn(label: Text('إجراءات')),
                      ],
                      rows: state.admins
                          .map(
                            (admin) => DataRow(
                              cells: [
                                DataCell(Text(admin.name)),
                                DataCell(Text(admin.email)),
                                DataCell(
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.lightGreen,
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      _roleLabel(admin.role),
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.flagGreen,
                                      ),
                                    ),
                                  ),
                                ),
                                DataCell(Text(admin.branchName ?? '—')),
                                DataCell(
                                  Text(
                                    admin.activeCardsCount?.toString() ?? '—',
                                  ),
                                ),
                                DataCell(
                                  Text(
                                    admin.isActive ? 'فعّال' : 'موقوف',
                                    style: TextStyle(
                                      color: admin.isActive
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
                                        tooltip: 'إحصائيات الفرع',
                                        icon: const Icon(
                                          Icons.bar_chart_rounded,
                                          size: 20,
                                        ),
                                        onPressed: () => _showStatsDialog(
                                          context,
                                          admin,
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
                                              admin,
                                            ),
                                      ),
                                      IconButton(
                                        tooltip: admin.isActive
                                            ? 'تعطيل'
                                            : 'تفعيل',
                                        icon: Icon(
                                          admin.isActive
                                              ? Icons.block
                                              : Icons.check_circle_outline,
                                          size: 20,
                                          color: admin.isActive
                                              ? AppColors.starRed
                                              : AppColors.flagGreen,
                                        ),
                                        onPressed: () => context
                                            .read<SuperAdminCubit>()
                                            .toggleActive(admin.id),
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

  void _showStatsDialog(BuildContext context, AdminModel admin) {
    final cubit = context.read<SuperAdminCubit>();

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('إحصائيات — ${admin.name}'),
        content: SizedBox(
          width: 380,
          child: FutureBuilder<BranchStatsModel?>(
            future: cubit.fetchStats(admin.id),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 32),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              final stats = snapshot.data;
              if (stats == null) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Text('تعذّر جلب الإحصائيات'),
                );
              }
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.store,
                        size: 18,
                        color: stats.branchIsActive
                            ? AppColors.flagGreen
                            : AppColors.starRed,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          stats.branchName,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: stats.branchIsActive
                              ? AppColors.lightGreen
                              : AppColors.starRed.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          stats.branchIsActive ? 'فعّال' : 'موقوف',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: stats.branchIsActive
                                ? AppColors.flagGreen
                                : AppColors.starRed,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (stats.branchAddress != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      stats.branchAddress!,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.grey,
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: _statBox(
                          'بطاقات فعّالة',
                          '${stats.activeCards}',
                          AppColors.flagGreen,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _statBox(
                          'إجمالي البطاقات',
                          '${stats.totalCards}',
                          AppColors.eagleGold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _statBox(
                          'كاشيرات فعّالين',
                          '${stats.activeCashiers}',
                          AppColors.flagGreen,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _statBox(
                          'إجمالي الكاشيرات',
                          '${stats.totalCashiers}',
                          AppColors.eagleGold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _statBox(
                          'مجموع أرصدة البطاقات الفعّالة',
                          stats.activeCardsBalanceSum,
                          AppColors.flagGreen,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _statBox(
                          'عدد العمليات',
                          '${stats.transactionsCount}',
                          AppColors.eagleGold,
                        ),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('إغلاق'),
          ),
        ],
      ),
    );
  }

  Widget _statBox(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 11, color: AppColors.grey),
          ),
        ],
      ),
    );
  }

  void _showResetPasswordDialog(BuildContext context, AdminModel admin) {
    final passwordCtrl = TextEditingController();
    final cubit = context.read<SuperAdminCubit>();

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('تصفير كلمة سر — ${admin.name}'),
        content: SizedBox(
          width: 360,
          child: TextField(
            controller: passwordCtrl,
            decoration: const InputDecoration(
              labelText: 'كلمة سر جديدة',
              helperText: 'اتركه فارغاً ليتم توليد كلمة سر تلقائياً',
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () async {
              final newPassword = await cubit.resetPassword(
                admin.id,
                newPassword: passwordCtrl.text.trim().isEmpty
                    ? null
                    : passwordCtrl.text.trim(),
              );
              if (dialogContext.mounted) {
                Navigator.pop(dialogContext);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      newPassword != null
                          ? 'كلمة السر الجديدة: $newPassword'
                          : 'تم تصفير كلمة السر بنجاح',
                    ),
                    backgroundColor: AppColors.flagGreen,
                    duration: const Duration(seconds: 8),
                  ),
                );
              }
            },
            child: const Text('تصفير'),
          ),
        ],
      ),
    );
  }

  void _showCreateAdminDialog(BuildContext context) {
    final nameCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final passwordCtrl = TextEditingController();
    String? selectedBranchId;
    final cubit = context.read<SuperAdminCubit>();

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('مدير فرع جديد'),
          content: SizedBox(
            width: 400,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.lightGreen,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.info_outline,
                        color: AppColors.flagGreen,
                        size: 18,
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'هذا الحساب سيكون "مدير فرع" (BUSINESS_ADMIN) — الدور يُحدَّد تلقائياً',
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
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
                const SizedBox(height: 12),
                FutureBuilder(
                  future: ApiClient.instance.get(ApiEndpoints.branches),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: CircularProgressIndicator(),
                      );
                    }
                    final data = snapshot.data!.data;
                    final List rawList = data is Map
                        ? (data['data'] ?? data['items'] ?? [])
                        : data;
                    final branches = rawList
                        .map(
                          (e) => (
                            id: e['id'] as String,
                            name: e['name'] as String? ?? '—',
                          ),
                        )
                        .toList();
                    return DropdownButtonFormField<String>(
                      value: selectedBranchId,
                      decoration: const InputDecoration(labelText: 'الفرع'),
                      items: branches
                          .map(
                            (b) => DropdownMenuItem(
                              value: b.id,
                              child: Text(b.name),
                            ),
                          )
                          .toList(),
                      onChanged: (v) => setState(() => selectedBranchId = v),
                    );
                  },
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
                    passwordCtrl.text.isEmpty ||
                    selectedBranchId == null) {
                  return;
                }
                final ok = await cubit.createAdmin(
                  name: nameCtrl.text.trim(),
                  email: emailCtrl.text.trim(),
                  password: passwordCtrl.text,
                  branchId: selectedBranchId!,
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
}
