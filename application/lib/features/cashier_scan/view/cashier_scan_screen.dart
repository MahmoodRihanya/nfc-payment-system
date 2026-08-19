import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../../core/nfc/nfc_service.dart';
import '../../../core/storage/secure_storage.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/geometric_divider.dart';
import '../../admin/view/create_card_screen.dart';
import '../../auth/cubit/auth_cubit.dart';
import '../cubit/cashier_scan_cubit.dart';
import '../cubit/cashier_scan_state.dart';

class CashierScanScreen extends StatelessWidget {
  const CashierScanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => CashierScanCubit(),
      child: const _CashierScanView(),
    );
  }
}

class _CashierScanView extends StatefulWidget {
  const _CashierScanView();

  @override
  State<_CashierScanView> createState() => _CashierScanViewState();
}

class _CashierScanViewState extends State<_CashierScanView> {
  bool _isScanning = false;
  bool? _canCreateCard; // null = لسا غير مؤكد (نعرض الزر افتراضياً)

  @override
  void initState() {
    super.initState();
    _loadCreateCardPermission();
  }

  Future<void> _loadCreateCardPermission() async {
    final value = await SecureStorage.instance.getCanCreateCard();
    if (mounted) setState(() => _canCreateCard = value);
  }

  Future<void> _scanCard(BuildContext context) async {
    setState(() => _isScanning = true);
    try {
      final uid = await NfcService.scanCardUid();
      if (mounted) context.read<CashierScanCubit>().lookupByUid(uid);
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
        title: const Text('مسح بطاقة'),
        actions: [
          // نعرض الزر افتراضياً (null = لسا ما تأكدنا)، ونخفيه فقط لو
          // تأكد فعلياً من السيرفر إنه هذا الكاشير بدون صلاحية (403 سابقاً).
          if (_canCreateCard != false)
            IconButton(
              icon: const Icon(Icons.person_add_alt_1),
              tooltip: 'بطاقة زبون جديد',
              onPressed: () async {
                final result = await Navigator.of(context)
                    .push<({String customerName, String cardNumber})>(
                      MaterialPageRoute(
                        builder: (_) => const CreateCardScreen(),
                      ),
                    );
                // بعد الرجوع، نعيد فحص الحالة (ممكن تكون تغيّرت لو جرّب
                // الإنشاء ورجعله 403 لأول مرة).
                _loadCreateCardPermission();
                if (result != null && mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'تم إنشاء بطاقة "${result.customerName}" — '
                        'رقم البطاقة: ${result.cardNumber}',
                      ),
                      backgroundColor: AppColors.flagGreen,
                    ),
                  );
                }
              },
            ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'تسجيل خروج',
            onPressed: () => context.read<AuthCubit>().logout(),
          ),
        ],
      ),
      body: BlocConsumer<CashierScanCubit, CashierScanState>(
        listener: (context, state) {
          if (state is ScanError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.starRed,
              ),
            );
          }
          if (state is ScanPermissionDenied) {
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
              _buildScanButton(context),
              const SizedBox(height: 28),
              if (state is ScanLoading)
                const Center(child: CircularProgressIndicator()),
              if (state is ScanNotFound)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 32),
                    child: Column(
                      children: [
                        Icon(
                          Icons.credit_card_off_outlined,
                          size: 48,
                          color: AppColors.grey.withValues(alpha: 0.5),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'لا توجد بطاقة بالرقم "${state.uid}"',
                          style: const TextStyle(color: AppColors.grey),
                        ),
                      ],
                    ),
                  ),
                ),
              if (state is ScanLoaded || state is ScanPermissionDenied) ...[
                _buildCardWithActions(context, state),
              ],
              if (state is ScanIdle)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 40),
                  child: Column(
                    children: [
                      Icon(
                        Icons.nfc_rounded,
                        size: 48,
                        color: AppColors.grey.withValues(alpha: 0.4),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'قرّب البطاقة من ظهر الهاتف للبدء',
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

  Widget _buildScanButton(BuildContext context) {
    return Material(
      color: AppColors.deepGreen,
      borderRadius: BorderRadius.circular(20),
      elevation: 2,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: _isScanning ? null : () => _scanCard(context),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 20),
          child: Column(
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.12),
                  border: Border.all(color: AppColors.eagleGold, width: 2),
                ),
                child: _isScanning
                    ? const Padding(
                        padding: EdgeInsets.all(20),
                        child: CircularProgressIndicator(
                          color: AppColors.eagleGold,
                        ),
                      )
                    : const Icon(
                        Icons.nfc_rounded,
                        color: AppColors.eagleGold,
                        size: 36,
                      ),
              ),
              const SizedBox(height: 14),
              Text(
                _isScanning ? 'جاري المسح...' : 'مسح البطاقة',
                style: GoogleFonts.cairo(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'قرّب البطاقة من ظهر الهاتف',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.7),
                  fontSize: 12.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCardWithActions(BuildContext context, CashierScanState state) {
    final ScannedCardModel card;
    final String uid;
    if (state is ScanLoaded) {
      card = state.card;
      uid = state.uid;
    } else if (state is ScanPermissionDenied) {
      card = state.card;
      uid = state.uid;
    } else {
      return const SizedBox.shrink();
    }

    return Column(
      children: [
        _buildBalanceCard(card),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                icon: const Icon(Icons.remove_circle_outline),
                label: const Text('سحب'),
                onPressed: () => _showAmountDialog(
                  context,
                  card,
                  uid,
                  isTopup: false,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton.icon(
                icon: const Icon(Icons.add_circle_outline),
                label: const Text('شحن'),
                onPressed: () =>
                    _showAmountDialog(context, card, uid, isTopup: true),
              ),
            ),
          ],
        ),
        if (card.transactions.isNotEmpty) ...[
          const SizedBox(height: 24),
          const Align(
            alignment: Alignment.centerRight,
            child: Text(
              'آخر العمليات',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 8),
          ...card.transactions.map(
            (tx) => Card(
              child: ListTile(
                leading: Icon(
                  Icons.receipt_long_outlined,
                  color: _typeColor(tx.type),
                ),
                title: Text(_typeLabel(tx.type)),
                subtitle: Text(
                  DateFormat('yyyy/MM/dd - hh:mm a').format(tx.createdAt),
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
      ],
    );
  }

  Widget _buildBalanceCard(ScannedCardModel card) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: card.isActive
              ? const [AppColors.deepGreen, AppColors.flagGreen]
              : [AppColors.starRed.withValues(alpha: 0.7), AppColors.starRed],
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
                card.customerName,
                style: const TextStyle(color: Colors.white70, fontSize: 15),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  card.isActive ? 'فعّالة' : 'موقوفة',
                  style: const TextStyle(
                    color: Colors.white,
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
            card.balance,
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

  void _showAmountDialog(
    BuildContext context,
    ScannedCardModel card,
    String uid, {
    required bool isTopup,
  }) {
    final amountCtrl = TextEditingController();
    final cubit = context.read<CashierScanCubit>();

    showDialog(
      context: context,
      builder: (dialogContext) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                isTopup ? 'شحن رصيد' : 'خصم رصيد',
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${card.customerName} — الرصيد الحالي: ${card.balance}',
                style: const TextStyle(color: AppColors.grey),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              TextField(
                controller: amountCtrl,
                autofocus: true,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'المبلغ',
                  prefixIcon: Icon(Icons.attach_money),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () {
                    final amount = double.tryParse(amountCtrl.text);
                    if (amount != null && amount > 0) {
                      if (isTopup) {
                        cubit.topup(uid, card, amount);
                      } else {
                        cubit.withdraw(uid, card, amount);
                      }
                      Navigator.pop(dialogContext);
                    }
                  },
                  child: Text(isTopup ? 'تأكيد الشحن' : 'تأكيد الخصم'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
