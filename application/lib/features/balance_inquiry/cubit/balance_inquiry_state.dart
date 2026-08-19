import 'package:equatable/equatable.dart';

class InquiryTransactionModel extends Equatable {
  final String id;
  final String type; // PAYMENT | TOPUP | WITHDRAWAL
  final String amount;
  final DateTime createdAt;

  const InquiryTransactionModel({
    required this.id,
    required this.type,
    required this.amount,
    required this.createdAt,
  });

  factory InquiryTransactionModel.fromJson(Map<String, dynamic> json) =>
      InquiryTransactionModel(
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

/// نموذج بيانات الاستعلام — مطابق تماماً للتوثيق الرسمي:
/// { isActive, cardNumber, balance, customerName, transactions }
/// ملاحظة مهمة: لو البطاقة موقوفة، السيرفر يرجع 200 (مو خطأ!) مع
/// isActive=false وحقل message يشرح السبب، وbalance/transactions فاضيين.
class CardBalanceInquiryModel extends Equatable {
  final String customerName;
  final String cardNumber;
  final String? balance;
  final bool isActive;
  final String? message;
  final List<InquiryTransactionModel> transactions;

  const CardBalanceInquiryModel({
    required this.customerName,
    required this.cardNumber,
    required this.balance,
    required this.isActive,
    this.message,
    required this.transactions,
  });

  factory CardBalanceInquiryModel.fromJson(Map<String, dynamic> json) {
    final rawTx = json['transactions'] ?? const [];
    final txList = (rawTx is List ? rawTx : const [])
        .map(
          (e) => InquiryTransactionModel.fromJson(e as Map<String, dynamic>),
        )
        .toList();

    return CardBalanceInquiryModel(
      customerName: json['customerName']?.toString() ?? '—',
      cardNumber: json['cardNumber']?.toString() ?? '—',
      balance: json['balance']?.toString(),
      isActive: json['isActive'] as bool? ?? true,
      message: json['message']?.toString(),
      transactions: txList,
    );
  }

  @override
  List<Object?> get props => [
    customerName,
    cardNumber,
    balance,
    isActive,
    message,
    transactions,
  ];
}

abstract class BalanceInquiryState extends Equatable {
  const BalanceInquiryState();
  @override
  List<Object?> get props => [];
}

class InquiryIdle extends BalanceInquiryState {}

class InquiryLoading extends BalanceInquiryState {}

class InquiryLoaded extends BalanceInquiryState {
  final CardBalanceInquiryModel data;
  const InquiryLoaded(this.data);
  @override
  List<Object?> get props => [data];
}

class InquiryError extends BalanceInquiryState {
  final String message;
  const InquiryError(this.message);
  @override
  List<Object?> get props => [message];
}
