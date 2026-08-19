import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/nfc/nfc_service.dart';
import '../../../core/theme/app_colors.dart';
import '../cubit/create_card_cubit.dart';
import '../cubit/create_card_state.dart';

class CreateCardScreen extends StatelessWidget {
  const CreateCardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => CreateCardCubit(),
      child: const _CreateCardView(),
    );
  }
}

class _CreateCardView extends StatefulWidget {
  const _CreateCardView();

  @override
  State<_CreateCardView> createState() => _CreateCardViewState();
}

class _CreateCardViewState extends State<_CreateCardView> {
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _balanceCtrl = TextEditingController();
  String? _scannedUid;
  bool _isScanning = false;

  Future<void> _scanCard() async {
    setState(() => _isScanning = true);
    try {
      final uid = await NfcService.scanCardUid();
      final normalized = uid.length > 8 ? uid.substring(0, 8) : uid;
      setState(() => _scannedUid = normalized);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم مسح البطاقة بنجاح'),
            backgroundColor: AppColors.flagGreen,
          ),
        );
      }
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

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _balanceCtrl.dispose();
    super.dispose();
  }

  bool get _isFormValid =>
      _nameCtrl.text.trim().isNotEmpty &&
      _phoneCtrl.text.trim().isNotEmpty &&
      _scannedUid != null;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('بطاقة زبون جديد')),
      body: BlocConsumer<CreateCardCubit, CreateCardState>(
        listener: (context, state) {
          if (state is CreateCardError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.starRed,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is CreateCardSuccess) {
            return _buildSuccessView(context, state);
          }

          final isSubmitting = state is CreateCardSubmitting;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.lightGreen,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.store, color: AppColors.flagGreen, size: 20),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'البطاقة ستُنشأ تلقائياً بفرعك الحالي',
                          style: TextStyle(fontSize: 12.5),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // --- مسح البطاقة الفيزيائية (NFC بس، بدون إدخال يدوي) ---
                Material(
                  color: _scannedUid != null
                      ? AppColors.lightGreen
                      : AppColors.deepGreen,
                  borderRadius: BorderRadius.circular(18),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: _isScanning ? null : _scanCard,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 26,
                        horizontal: 16,
                      ),
                      child: Column(
                        children: [
                          Icon(
                            _scannedUid != null
                                ? Icons.check_circle_rounded
                                : Icons.nfc_rounded,
                            color: _scannedUid != null
                                ? AppColors.flagGreen
                                : AppColors.eagleGold,
                            size: 40,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            _isScanning
                                ? 'جاري المسح...'
                                : _scannedUid != null
                                ? 'تم ربط البطاقة الفيزيائية'
                                : 'اضغط لمسح البطاقة',
                            style: GoogleFonts.cairo(
                              color: _scannedUid != null
                                  ? AppColors.deepGreen
                                  : Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          if (_scannedUid == null && !_isScanning) ...[
                            const SizedBox(height: 4),
                            Text(
                              'قرّب البطاقة من ظهر الهاتف',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.7),
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: _nameCtrl,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    labelText: 'اسم الزبون',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _phoneCtrl,
                  keyboardType: TextInputType.phone,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    labelText: 'رقم الهاتف',
                    hintText: '+963900000000',
                    prefixIcon: Icon(Icons.phone_outlined),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _balanceCtrl,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'رصيد ابتدائي (اختياري)',
                    hintText: '0',
                    prefixIcon: Icon(Icons.attach_money),
                  ),
                ),
                const SizedBox(height: 28),
                if (_nameCtrl.text.trim().isNotEmpty &&
                    _phoneCtrl.text.trim().isNotEmpty &&
                    _scannedUid == null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      children: const [
                        Icon(
                          Icons.info_outline,
                          size: 16,
                          color: AppColors.starRed,
                        ),
                        SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'لازم تمسح البطاقة الفيزيائية أولاً قبل الإنشاء',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.starRed,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                FilledButton.icon(
                  onPressed: (!_isFormValid || isSubmitting)
                      ? null
                      : () {
                          final balance =
                              double.tryParse(_balanceCtrl.text) ?? 0;
                          context.read<CreateCardCubit>().createCard(
                            customerName: _nameCtrl.text.trim(),
                            customerPhone: _phoneCtrl.text.trim(),
                            initialBalance: balance,
                            uidFingerprint: _scannedUid,
                          );
                        },
                  icon: isSubmitting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.credit_card_rounded),
                  label: const Text('إنشاء البطاقة'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSuccessView(BuildContext context, CreateCardSuccess state) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.check_circle_rounded,
            color: AppColors.flagGreen,
            size: 64,
          ),
          const SizedBox(height: 16),
          const Text(
            'تم إنشاء البطاقة بنجاح',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            '${state.customerName} — ${state.customerPhone}',
            style: const TextStyle(color: AppColors.grey),
          ),
          const SizedBox(height: 28),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.deepGreen, AppColors.flagGreen],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                const Text(
                  'رقم البطاقة',
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
                const SizedBox(height: 8),
                Text(
                  state.cardNumber,
                  style: GoogleFonts.cairo(
                    color: AppColors.eagleGold,
                    fontSize: 36,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).pop((
                    customerName: state.customerName,
                    cardNumber: state.cardNumber,
                  )),
                  child: const Text('رجوع'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: () {
                    _nameCtrl.clear();
                    _phoneCtrl.clear();
                    _balanceCtrl.clear();
                    setState(() => _scannedUid = null);
                    context.read<CreateCardCubit>().resetForm();
                  },
                  child: const Text('بطاقة أخرى'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
