import 'package:equatable/equatable.dart';

class CashierTransactionModel extends Equatable {
  final String id;
  final String type;
  final String amount;
  final DateTime createdAt;

  const CashierTransactionModel({
    required this.id,
    required this.type,
    required this.amount,
    required this.createdAt,
  });

  factory CashierTransactionModel.fromJson(Map<String, dynamic> json) =>
      CashierTransactionModel(
        id: json['id']?.toString() ?? '',
        type: json['type']?.toString() ?? '—',
        amount: json['amount']?.toString() ?? '0',
        createdAt:
            DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
            DateTime.now(),
      );

  @override
  List<Object?> get props => [id, type, amount, createdAt];
}

/// نموذج مرن — نتأكد من الحقول الدقيقة بعد أول اختبار فعلي
class ScannedCardModel extends Equatable {
  final String id;
  final String customerName;
  final String? customerPhone;
  final String balance;
  final bool isActive;
  final List<CashierTransactionModel> transactions;

  const ScannedCardModel({
    required this.id,
    required this.customerName,
    this.customerPhone,
    required this.balance,
    required this.isActive,
    required this.transactions,
  });

  factory ScannedCardModel.fromJson(Map<String, dynamic> json) {
    final rawTx = json['transactions'] ?? const [];
    final txList = (rawTx is List ? rawTx : const [])
        .map(
          (e) => CashierTransactionModel.fromJson(e as Map<String, dynamic>),
        )
        .toList();

    return ScannedCardModel(
      id: json['id']?.toString() ?? '',
      customerName: json['customerName']?.toString() ?? '—',
      customerPhone: json['customerPhone']?.toString(),
      balance: json['balance']?.toString() ?? '0',
      isActive: json['isActive'] as bool? ?? true,
      transactions: txList,
    );
  }

  ScannedCardModel copyWithBalance(String newBalance) => ScannedCardModel(
    id: id,
    customerName: customerName,
    customerPhone: customerPhone,
    balance: newBalance,
    isActive: isActive,
    transactions: transactions,
  );

  @override
  List<Object?> get props => [
    id,
    customerName,
    customerPhone,
    balance,
    isActive,
    transactions,
  ];
}

abstract class CashierScanState extends Equatable {
  const CashierScanState();
  @override
  List<Object?> get props => [];
}

class ScanIdle extends CashierScanState {}

class ScanLoading extends CashierScanState {}

class ScanLoaded extends CashierScanState {
  final ScannedCardModel card;
  final String uid;
  const ScanLoaded(this.card, this.uid);
  @override
  List<Object?> get props => [card, uid];
}

/// خطأ عام (اتصال، صيغة UID خاطئة...)
class ScanError extends CashierScanState {
  final String message;
  const ScanError(this.message);
  @override
  List<Object?> get props => [message];
}

/// بطاقة غير موجودة بهذا الـ UID (404) — حالة مختلفة عن الخطأ العام
class ScanNotFound extends CashierScanState {
  final String uid;
  const ScanNotFound(this.uid);
  @override
  List<Object?> get props => [uid];
}

/// عملية شحن/سحب فشلت لعدم امتلاك الكاشير الصلاحية (403)
class ScanPermissionDenied extends CashierScanState {
  final ScannedCardModel card;
  final String uid;
  final String message;
  const ScanPermissionDenied(this.card, this.uid, this.message);
  @override
  List<Object?> get props => [card, uid, message];
}
