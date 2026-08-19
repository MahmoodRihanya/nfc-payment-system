import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_colors.dart';
import '../cubit/transactions_cubit.dart';
import '../cubit/transactions_state.dart';

class TransactionsScreen extends StatelessWidget {
  const TransactionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => TransactionsCubit(),
      child: const _TransactionsView(),
    );
  }
}

class _TransactionsView extends StatefulWidget {
  const _TransactionsView();

  @override
  State<_TransactionsView> createState() => _TransactionsViewState();
}

class _TransactionsViewState extends State<_TransactionsView> {
  String? _selectedType;
  DateTime? _from;
  DateTime? _to;

  String _typeLabel(String type) {
    switch (type) {
      case 'PAYMENT':
        return 'دفع';
      case 'TOPUP':
        return 'شحن';
      case 'WITHDRAWAL':
        return 'سحب';
      default:
        return type;
    }
  }

  Color _typeColor(String type) {
    switch (type) {
      case 'PAYMENT':
        return AppColors.starRed;
      case 'TOPUP':
        return AppColors.flagGreen;
      case 'WITHDRAWAL':
        return AppColors.eagleGold;
      default:
        return AppColors.grey;
    }
  }

  Future<void> _pickDateRange(BuildContext context) async {
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2024),
      lastDate: DateTime.now(),
      initialDateRange: _from != null && _to != null
          ? DateTimeRange(start: _from!, end: _to!)
          : null,
    );
    if (range != null) {
      setState(() {
        _from = range.start;
        _to = range.end;
      });
      _applyFilters(context);
    }
  }

  void _applyFilters(BuildContext context) {
    context.read<TransactionsCubit>().loadTransactions(
      type: _selectedType,
      from: _from,
      to: _to,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'العمليات',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            SizedBox(
              width: 200,
              child: DropdownButtonFormField<String>(
                value: _selectedType,
                decoration: const InputDecoration(labelText: 'نوع العملية'),
                items: const [
                  DropdownMenuItem(value: null, child: Text('الكل')),
                  DropdownMenuItem(value: 'PAYMENT', child: Text('دفع')),
                  DropdownMenuItem(value: 'TOPUP', child: Text('شحن')),
                  DropdownMenuItem(value: 'WITHDRAWAL', child: Text('سحب')),
                ],
                onChanged: (v) {
                  setState(() => _selectedType = v);
                  _applyFilters(context);
                },
              ),
            ),
            const SizedBox(width: 12),
            OutlinedButton.icon(
              onPressed: () => _pickDateRange(context),
              icon: const Icon(Icons.date_range_outlined),
              label: Text(
                _from != null && _to != null
                    ? '${DateFormat('yyyy/MM/dd').format(_from!)} - ${DateFormat('yyyy/MM/dd').format(_to!)}'
                    : 'اختر فترة',
              ),
            ),
            if (_from != null) ...[
              const SizedBox(width: 8),
              IconButton(
                tooltip: 'إلغاء فترة التاريخ',
                icon: const Icon(Icons.clear, size: 20),
                onPressed: () {
                  setState(() {
                    _from = null;
                    _to = null;
                  });
                  _applyFilters(context);
                },
              ),
            ],
          ],
        ),
        const SizedBox(height: 20),
        Expanded(
          child: BlocBuilder<TransactionsCubit, TransactionsState>(
            builder: (context, state) {
              if (state is TransactionsLoading) {
                return const Center(child: CircularProgressIndicator());
              }
              if (state is TransactionsError) {
                return Center(child: Text(state.message));
              }
              if (state is TransactionsLoaded) {
                if (state.transactions.isEmpty) {
                  return const Center(child: Text('لا توجد عمليات مطابقة'));
                }
                return SingleChildScrollView(
                  child: Column(
                    children: [
                      Card(
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: DataTable(
                            columns: const [
                              DataColumn(label: Text('النوع')),
                              DataColumn(label: Text('الزبون')),
                              DataColumn(label: Text('المبلغ')),
                              DataColumn(label: Text('التاريخ والوقت')),
                            ],
                            rows: state.transactions
                                .map(
                                  (tx) => DataRow(
                                    cells: [
                                      DataCell(
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: _typeColor(
                                              tx.type,
                                            ).withValues(alpha: 0.12),
                                            borderRadius: BorderRadius.circular(
                                              20,
                                            ),
                                          ),
                                          child: Text(
                                            _typeLabel(tx.type),
                                            style: TextStyle(
                                              color: _typeColor(tx.type),
                                              fontWeight: FontWeight.bold,
                                              fontSize: 12,
                                            ),
                                          ),
                                        ),
                                      ),
                                      DataCell(Text(tx.customerName ?? '—')),
                                      DataCell(
                                        Text(
                                          tx.amount,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      DataCell(
                                        Text(
                                          DateFormat(
                                            'yyyy/MM/dd - hh:mm a',
                                          ).format(tx.createdAt),
                                        ),
                                      ),
                                    ],
                                  ),
                                )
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
                                  onPressed: () => context
                                      .read<TransactionsCubit>()
                                      .loadMore(),
                                  icon: const Icon(Icons.expand_more),
                                  label: const Text('تحميل المزيد'),
                                ),
                        )
                      else
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Text(
                            'تم عرض كل العمليات (${state.transactions.length})',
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
}
