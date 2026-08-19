import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_colors.dart';
import '../cubit/branches_cubit.dart';
import '../cubit/branches_state.dart';

class BranchesScreen extends StatelessWidget {
  const BranchesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => BranchesCubit(),
      child: const _BranchesView(),
    );
  }
}

class _BranchesView extends StatelessWidget {
  const _BranchesView();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'الفروع',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            FilledButton.icon(
              onPressed: () => _showCreateDialog(context),
              icon: const Icon(Icons.add),
              label: const Text('فرع جديد'),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Expanded(
          child: BlocBuilder<BranchesCubit, BranchesState>(
            builder: (context, state) {
              if (state is BranchesLoading) {
                return const Center(child: CircularProgressIndicator());
              }
              if (state is BranchesError) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(state.message),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: () =>
                            context.read<BranchesCubit>().loadBranches(),
                        child: const Text('إعادة المحاولة'),
                      ),
                    ],
                  ),
                );
              }
              if (state is BranchesLoaded) {
                if (state.branches.isEmpty) {
                  return const Center(child: Text('لا توجد فروع بعد'));
                }
                return Card(
                  child: SingleChildScrollView(
                    child: DataTable(
                      columns: const [
                        DataColumn(label: Text('اسم الفرع')),
                        DataColumn(label: Text('العنوان')),
                        DataColumn(label: Text('المعرّف')),
                      ],
                      rows: state.branches
                          .map(
                            (b) => DataRow(
                              cells: [
                                DataCell(Text(b.name)),
                                DataCell(Text(b.address ?? '—')),
                                DataCell(
                                  Text(
                                    b.id,
                                    style: const TextStyle(
                                      fontFamily: 'monospace',
                                      fontSize: 11,
                                      color: AppColors.grey,
                                    ),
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

  void _showCreateDialog(BuildContext context) {
    final nameCtrl = TextEditingController();
    final addressCtrl = TextEditingController();
    final cubit = context.read<BranchesCubit>();

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('إضافة فرع جديد'),
        content: SizedBox(
          width: 380,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'اسم الفرع'),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: addressCtrl,
                decoration: const InputDecoration(
                  labelText: 'العنوان (اختياري)',
                ),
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
              if (nameCtrl.text.trim().isEmpty) return;
              final ok = await cubit.createBranch(
                name: nameCtrl.text.trim(),
                address: addressCtrl.text.trim(),
              );
              if (ok && dialogContext.mounted) Navigator.pop(dialogContext);
            },
            child: const Text('إنشاء'),
          ),
        ],
      ),
    );
  }
}
