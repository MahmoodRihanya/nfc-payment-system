import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../../core/nfc/nfc_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/geometric_divider.dart';
import '../cubit/balance_inquiry_cubit.dart';
import '../cubit/balance_inquiry_state.dart';

class BalanceInquiryScreen extends StatelessWidget {
  final VoidCallback? onSwitchRole;

  const BalanceInquiryScreen({super.key, this.onSwitchRole});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => BalanceInquiryCubit(),
      child: _BalanceInquiryView(onSwitchRole: onSwitchRole),
    );
  }
}

class _BalanceInquiryView extends StatefulWidget {
  final VoidCallback? onSwitchRole;

  const _BalanceInquiryView({this.onSwitchRole});

  @override
  State<_BalanceInquiryView> createState() => _BalanceInquiryViewState();
}

class _BalanceInquiryViewState extends State<_BalanceInquiryView> {
  final _cardNumberCtrl = TextEditingController();
  bool _isScanning = false;

  @override
  void dispose() {
    _cardNumberCtrl.dispose();
    super.dispose();
  }

  /// المسح يبقى بالـ UID الفيزيائي (مافي تغيير هون) — endpoint منفصل
  /// تماماً عن البحث اليدوي برقم البطاقة.
  Future<void> _scanCard(BuildContext context) async {
    setState(() => _isScanning = true);
    try {
      final uid = await NfcService.scanCardUid();
      if (mounted) context.read<BalanceInquiryCubit>().inquireByUid(uid);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceFirst('Exception: ', '')),
            backgroundColor: AppColors.starRed,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isScanning = false);
    }
  }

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('استعلام عن رصيد بطاقة'),
        actions: [
          if (widget.onSwitchRole != null)
            IconButton(
              icon: const Icon(Icons.sync_alt_rounded),
              tooltip: 'تبديل الوضع (موظف/زبون)',
              onPressed: widget.onSwitchRole,
            ),
        ],
      ),
      body: BlocConsumer<BalanceInquiryCubit, BalanceInquiryState>(
        listener: (context, state) {
          if (state is InquiryError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.starRed,
              ),
            );
          }
        },
        builder: (context, state) {
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              TextField(
                controller: _cardNumberCtrl,
                keyboardType: TextInputType.number,
                style: const TextStyle(fontFamily: 'monospace'),
                decoration: const InputDecoration(
                  labelText: 'رقم البطاقة',
                  hintText: 'مثال: 00000001',
                  prefixIcon: Icon(Icons.credit_card_outlined),
                ),
                onSubmitted: (v) => context
                    .read<BalanceInquiryCubit>()
                    .inquireByCardNumber(v),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => context
                          .read<BalanceInquiryCubit>()
                          .inquireByCardNumber(_cardNumberCtrl.text),
                      icon: const Icon(Icons.search),
                      label: const Text('استعلام'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _isScanning ? null : () => _scanCard(context),
                      icon: _isScanning
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.nfc_rounded),
                      label: Text(_isScanning ? 'جاري المسح...' : 'مسح NFC'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),
              if (state is InquiryLoading)
                const Center(child: CircularProgressIndicator()),
              if (state is InquiryLoaded) ...[
                _buildBalanceCard(state.data),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Container(
                      width: 4,
                      height: 20,
                      decoration: BoxDecoration(
                        color: AppColors.eagleGold,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'سجل العمليات',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (state.data.transactions.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Center(child: Text('لا توجد عمليات بعد')),
                  )
                else
                  ...state.data.transactions.map(
                    (tx) => Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: _typeColor(
                            tx.type,
                          ).withValues(alpha: 0.12),
                          child: Icon(
                            tx.type == 'PAYMENT'
                                ? Icons.shopping_cart_outlined
                                : tx.type == 'TOPUP'
                                ? Icons.add_circle_outline
                                : Icons.remove_circle_outline,
                            color: _typeColor(tx.type),
                            size: 20,
                          ),
                        ),
                        title: Text(
                          _typeLabel(tx.type),
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          DateFormat(
                            'yyyy/MM/dd - hh:mm a',
                          ).format(tx.createdAt),
                          style: const TextStyle(fontSize: 12),
                        ),
                        trailing: Text(
                          tx.amount,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: _typeColor(tx.type),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
              if (state is InquiryIdle)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 40),
                  child: Column(
                    children: [
                      Icon(
                        Icons.credit_card_outlined,
                        size: 48,
                        color: AppColors.grey.withValues(alpha: 0.4),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'أدخل UID البطاقة أو امسحها لعرض الرصيد',
                        style: TextStyle(color: AppColors.grey),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildBalanceCard(CardBalanceInquiryModel data) {
    // بطاقة موقوفة: نعرض رسالة التوقيف بدل الرصيد (السيرفر يرجع 200 مع
    // isActive=false وbalance=null بهالحالة — مو خطأ فعلي).
    if (!data.isActive) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppColors.starRed.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.starRed.withValues(alpha: 0.3)),
        ),
        child: Column(
          children: [
            const Icon(Icons.block_rounded, color: AppColors.starRed, size: 40),
            const SizedBox(height: 12),
            Text(
              data.customerName,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 8),
            Text(
              data.message ?? 'هذه البطاقة موقوفة حالياً',
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.starRed),
            ),
          ],
        ),
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.deepGreen, AppColors.flagGreen],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                data.customerName,
                style: const TextStyle(color: Colors.white70, fontSize: 15),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.eagleGold.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'فعّالة',
                  style: TextStyle(
                    color: AppColors.eagleGold,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Text(
            'الرصيد الحالي',
            style: TextStyle(color: Colors.white60, fontSize: 12),
          ),
          const SizedBox(height: 4),
          Text(
            data.balance ?? '0',
            style: GoogleFonts.cairo(
              color: AppColors.eagleGold,
              fontSize: 40,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 16),
          const GeometricDivider(height: 12),
        ],
      ),
    );
  }
}
