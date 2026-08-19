import 'package:equatable/equatable.dart';

class TransactionRow extends Equatable {
  final String id;
  final String cardId;
  final String type;
  final String amount;
  final String? customerName;
  final DateTime createdAt;

  const TransactionRow({
    required this.id,
    required this.cardId,
    required this.type,
    required this.amount,
    this.customerName,
    required this.createdAt,
  });

  factory TransactionRow.fromJson(Map<String, dynamic> json) => TransactionRow(
    id: json['id'] as String? ?? '',
    cardId: json['cardId'] as String? ?? '',
    type: json['type'] as String? ?? '—',
    amount: json['amount']?.toString() ?? '0',
    customerName: null, // يُملأ لاحقاً بالكيوبت بعد جلب بيانات البطاقات
    createdAt:
        DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
        DateTime.now(),
  );

  TransactionRow copyWithCustomerName(String? name) => TransactionRow(
    id: id,
    cardId: cardId,
    type: type,
    amount: amount,
    customerName: name,
    createdAt: createdAt,
  );

  @override
  List<Object?> get props => [id, cardId, type, amount, customerName, createdAt];
}

abstract class TransactionsState extends Equatable {
  const TransactionsState();
  @override
  List<Object?> get props => [];
}

class TransactionsLoading extends TransactionsState {}

class TransactionsLoaded extends TransactionsState {
  final List<TransactionRow> transactions;
  final int currentPage;
  final bool hasMore;
  final bool isLoadingMore;

  const TransactionsLoaded(
    this.transactions, {
    this.currentPage = 1,
    this.hasMore = false,
    this.isLoadingMore = false,
  });

  TransactionsLoaded copyWith({
    List<TransactionRow>? transactions,
    int? currentPage,
    bool? hasMore,
    bool? isLoadingMore,
  }) => TransactionsLoaded(
    transactions ?? this.transactions,
    currentPage: currentPage ?? this.currentPage,
    hasMore: hasMore ?? this.hasMore,
    isLoadingMore: isLoadingMore ?? this.isLoadingMore,
  );

  @override
  List<Object?> get props => [
    transactions,
    currentPage,
    hasMore,
    isLoadingMore,
  ];
}

class TransactionsError extends TransactionsState {
  final String message;
  const TransactionsError(this.message);
  @override
  List<Object?> get props => [message];
}
