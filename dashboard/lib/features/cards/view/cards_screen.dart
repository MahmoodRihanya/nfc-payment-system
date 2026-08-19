import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_endpoints.dart';
import '../../../core/theme/app_colors.dart';
import '../../auth/cubit/auth_cubit.dart';
import '../../auth/cubit/auth_state.dart';
import '../cubit/cards_cubit.dart';
import '../cubit/cards_state.dart';

class CardsScreen extends StatelessWidget {
  const CardsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(create: (_) => CardsCubit(), child: const _CardsView());
  }
}

class _CardsView extends StatefulWidget {
  const _CardsView();

  @override
  State<_CardsView> createState() => _CardsViewState();
}

class _CardsViewState extends State<_CardsView> {
  final _searchCtrl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'البطاقات',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            FilledButton.icon(
              onPressed: () => _showCreateCardDialog(context),
              icon: const Icon(Icons.add),
              label: const Text('بطاقة جديدة'),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            SizedBox(
              width: 320,
              child: TextField(
                controller: _searchCtrl,
                style: const TextStyle(fontFamily: 'monospace'),
                decoration: InputDecoration(
                  hintText: 'ابحث برقم البطاقة',
                  prefixIcon: const Icon(Icons.credit_card_outlined),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.arrow_forward),
                    onPressed: () => _searchByCardNumber(context),
                  ),
                ),
                onSubmitted: (_) => _searchByCardNumber(context),
              ),
            ),
            const SizedBox(width: 12),
            OutlinedButton.icon(
              onPressed: () => context.read<CardsCubit>().loadCards(),
              icon: const Icon(Icons.refresh),
              label: const Text('تحديث القائمة'),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Expanded(
          child: BlocConsumer<CardsCubit, CardsState>(
            listener: (context, state) {
              if (state is CardsError) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.message),
                    backgroundColor: AppColors.starRed,
                  ),
                );
              }
            },
            builder: (context, state) {
              if (state is CardsLoading) {
                return const Center(child: CircularProgressIndicator());
              }
              if (state is CardsError) {
                return Center(
                  child: FilledButton(
                    onPressed: () => context.read<CardsCubit>().loadCards(),
                    child: const Text('إعادة المحاولة'),
                  ),
                );
              }
              if (state is CardsLoaded) {
                if (state.cards.isEmpty) {
                  return const Center(child: Text('لا توجد بطاقات'));
                }
                return SingleChildScrollView(
                  child: Column(
                    children: [
                      Card(
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: DataTable(
                            columns: const [
                              DataColumn(label: Text('رقم البطاقة')),
                              DataColumn(label: Text('الاسم')),
                              DataColumn(label: Text('الهاتف')),
                              DataColumn(label: Text('الرصيد')),
                              DataColumn(label: Text('الحالة')),
                              DataColumn(label: Text('إجراءات')),
                            ],
                            rows: state.cards
                                .map((card) => _buildRow(context, card))
                                .toList(),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (state.hasMore)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: state.isLoadingMore
                              ? const CircularProgressIndicator()
                              : OutlinedButton.icon(
                                  onPressed: () =>
                                      context.read<CardsCubit>().loadMore(),
                                  icon: const Icon(Icons.expand_more),
                                  label: const Text('تحميل المزيد'),
                                ),
                        )
                      else
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Text(
                            'تم عرض كل البطاقات (${state.cards.length})',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.grey,
                            ),
                          ),
                        ),
                    ],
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

  DataRow _buildRow(BuildContext context, CardModel card) {
    final cubit = context.read<CardsCubit>();
    return DataRow(
      cells: [
        DataCell(
          Text(
            card.cardNumber,
            style: const TextStyle(fontFamily: 'monospace'),
          ),
        ),
        DataCell(Text(card.customerName)),
        DataCell(Text(card.customerPhone ?? '—')),
        DataCell(
          Text(
            card.balance,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: AppColors.flagGreen,
            ),
          ),
        ),
        DataCell(
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: card.isActive
                  ? AppColors.lightGreen
                  : AppColors.starRed.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              card.isActive ? 'فعّالة' : 'موقوفة',
              style: TextStyle(
                color: card.isActive ? AppColors.flagGreen : AppColors.starRed,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        DataCell(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                tooltip: 'التفاصيل والسجل',
                icon: const Icon(Icons.visibility_outlined, size: 20),
                onPressed: () => _showDetailDialog(context, card, cubit),
              ),
              IconButton(
                tooltip: 'شحن/خصم',
                icon: const Icon(Icons.attach_money, size: 20),
                onPressed: () => _showAmountDialog(context, card, cubit),
              ),
              IconButton(
                tooltip: card.isActive ? 'توقيف' : 'تفعيل',
                icon: Icon(
                  card.isActive ? Icons.block : Icons.check_circle_outline,
                  size: 20,
                  color: card.isActive
                      ? AppColors.starRed
                      : AppColors.flagGreen,
                ),
                onPressed: () => cubit.toggleActive(card.id, !card.isActive),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _searchByCardNumber(BuildContext context) async {
    final cardNumber = _searchCtrl.text.trim();
    if (cardNumber.isEmpty) return;
    final cubit = context.read<CardsCubit>();
    final card = await cubit.lookupByCardNumber(cardNumber);
    if (card != null && context.mounted) {
      _showDetailDialog(context, card, cubit);
    }
  }

  void _showAmountDialog(
    BuildContext context,
    CardModel card,
    CardsCubit cubit,
  ) {
    final amountCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('${card.customerName} — ${card.balance}'),
        content: SizedBox(
          width: 320,
          child: TextField(
            controller: amountCtrl,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(labelText: 'المبلغ'),
          ),
        ),
        actions: [
          OutlinedButton(
            onPressed: () {
              final amount = double.tryParse(amountCtrl.text);
              if (amount != null && amount > 0) {
                cubit.withdraw(card.id, amount);
                Navigator.pop(dialogContext);
              }
            },
            child: const Text('خصم'),
          ),
          FilledButton(
            onPressed: () {
              final amount = double.tryParse(amountCtrl.text);
              if (amount != null && amount > 0) {
                cubit.topup(card.id, amount);
                Navigator.pop(dialogContext);
              }
            },
            child: const Text('شحن'),
          ),
        ],
      ),
    );
  }

  void _showDetailDialog(
    BuildContext context,
    CardModel card,
    CardsCubit cubit,
  ) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('سجل عمليات — ${card.customerName}'),
        content: SizedBox(
          width: 480,
          height: 420,
          child: FutureBuilder<CardDetailModel?>(
            future: cubit.fetchCardDetail(card.id),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              final detail = snapshot.data;
              if (detail == null) {
                return const Center(child: Text('تعذّر جلب البيانات'));
              }
              if (detail.transactions.isEmpty) {
                return const Center(child: Text('لا توجد عمليات بعد'));
              }
              return ListView.builder(
                itemCount: detail.transactions.length,
                itemBuilder: (context, i) {
                  final tx = detail.transactions[i];
                  return ListTile(
                    leading: Icon(
                      tx.type == 'PAYMENT'
                          ? Icons.shopping_cart_outlined
                          : tx.type == 'TOPUP'
                          ? Icons.add_circle_outline
                          : Icons.remove_circle_outline,
                    ),
                    title: Text(
                      tx.type == 'PAYMENT'
                          ? 'دفع'
                          : tx.type == 'TOPUP'
                          ? 'شحن'
                          : tx.type == 'WITHDRAWAL'
                          ? 'سحب'
                          : tx.type,
                    ),
                    subtitle: Text(
                      DateFormat('yyyy/MM/dd - hh:mm a').format(tx.createdAt),
                    ),
                    trailing: Text(
                      tx.amount,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  );
                },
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

  void _showCreateCardDialog(BuildContext context) {
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final balanceCtrl = TextEditingController();
    final uidCtrl = TextEditingController();
    final cubit = context.read<CardsCubit>();

    final authState = context.read<AuthCubit>().state;
    final isSuperAdmin =
        authState is AuthAuthenticated &&
        authState.role == DashboardRole.superAdmin;

    String? selectedBranchId;

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setState) {
          final isUidValid = uidCtrl.text.trim().length == 8;
          final isFormValid =
              nameCtrl.text.trim().isNotEmpty &&
              phoneCtrl.text.trim().isNotEmpty &&
              isUidValid &&
              (!isSuperAdmin || selectedBranchId != null);

          return AlertDialog(
            title: const Text('بطاقة زبون جديد'),
            content: SizedBox(
              width: 400,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isSuperAdmin) ...[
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
                          onChanged: (v) =>
                              setState(() => selectedBranchId = v),
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                  ] else
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.lightGreen,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Row(
                        children: [
                          Icon(
                            Icons.store,
                            color: AppColors.flagGreen,
                            size: 18,
                          ),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'البطاقة ستُنشأ تلقائياً بفرعك الحالي',
                              style: TextStyle(fontSize: 12),
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: nameCtrl,
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(labelText: 'اسم الزبون'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: phoneCtrl,
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(labelText: 'رقم الهاتف'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: balanceCtrl,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'رصيد ابتدائي',
                      hintText: '0',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: uidCtrl,
                    maxLength: 8,
                    onChanged: (_) => setState(() {}),
                    style: const TextStyle(fontFamily: 'monospace'),
                    decoration: const InputDecoration(
                      labelText: 'UID البطاقة (إلزامي)',
                      helperText:
                          '8 أحرف بالضبط — لازم تمسح البطاقة الفيزيائية',
                      prefixIcon: Icon(Icons.nfc_rounded),
                      counterText: '',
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
                onPressed: !isFormValid
                    ? null
                    : () async {
                        final ok = await cubit.createCard(
                          customerName: nameCtrl.text.trim(),
                          customerPhone: phoneCtrl.text.trim(),
                          initialBalance:
                              double.tryParse(balanceCtrl.text) ?? 0,
                          uidFingerprint: uidCtrl.text.trim(),
                          branchId: isSuperAdmin ? selectedBranchId : null,
                        );
                        if (ok && dialogContext.mounted) {
                          Navigator.pop(dialogContext);
                        }
                      },
                child: const Text('إنشاء'),
              ),
            ],
          );
        },
      ),
    );
  }
}
