import 'package:equatable/equatable.dart';

class CardModel extends Equatable {
  final String id;
  final String cardNumber;
  final String customerName;
  final String? customerPhone;
  final String balance;
  final bool isActive;

  const CardModel({
    required this.id,
    required this.cardNumber,
    required this.customerName,
    this.customerPhone,
    required this.balance,
    required this.isActive,
  });

  factory CardModel.fromJson(Map<String, dynamic> json) => CardModel(
    id: json['id'] as String,
    cardNumber: json['cardNumber']?.toString() ?? '—',
    customerName: json['customerName'] as String? ?? '—',
    customerPhone: json['customerPhone'] as String?,
    balance: json['balance']?.toString() ?? '0',
    isActive: json['isActive'] as bool? ?? true,
  );

  @override
  List<Object?> get props => [
    id,
    cardNumber,
    customerName,
    customerPhone,
    balance,
    isActive,
  ];
}

class CardTransactionModel extends Equatable {
  final String id;
  final String type;
  final String amount;
  final DateTime createdAt;

  const CardTransactionModel({
    required this.id,
    required this.type,
    required this.amount,
    required this.createdAt,
  });

  factory CardTransactionModel.fromJson(Map<String, dynamic> json) =>
      CardTransactionModel(
        id: json['id'] as String? ?? '',
        type: json['type'] as String? ?? '—',
        amount: json['amount']?.toString() ?? '0',
        createdAt:
            DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
            DateTime.now(),
      );

  @override
  List<Object?> get props => [id, type, amount, createdAt];
}

class CardDetailModel extends Equatable {
  final String id;
  final String cardNumber;
  final String customerName;
  final String? customerPhone;
  final String balance;
  final bool isActive;
  final List<CardTransactionModel> transactions;

  const CardDetailModel({
    required this.id,
    required this.cardNumber,
    required this.customerName,
    this.customerPhone,
    required this.balance,
    required this.isActive,
    required this.transactions,
  });

  factory CardDetailModel.fromJson(Map<String, dynamic> json) {
    final rawTx =
        json['transactions'] ?? json['data'] ?? json['items'] ?? const [];
    final txList = (rawTx is List ? rawTx : const [])
        .map((e) => CardTransactionModel.fromJson(e as Map<String, dynamic>))
        .toList();
    return CardDetailModel(
      id: json['id'] as String,
      cardNumber: json['cardNumber']?.toString() ?? '—',
      customerName: json['customerName'] as String? ?? '—',
      customerPhone: json['customerPhone'] as String?,
      balance: json['balance']?.toString() ?? '0',
      isActive: json['isActive'] as bool? ?? true,
      transactions: txList,
    );
  }

  @override
  List<Object?> get props => [
    id,
    cardNumber,
    customerName,
    customerPhone,
    balance,
    isActive,
    transactions,
  ];
}

abstract class CardsState extends Equatable {
  const CardsState();
  @override
  List<Object?> get props => [];
}

class CardsLoading extends CardsState {}

class CardsLoaded extends CardsState {
  final List<CardModel> cards;
  final int currentPage;
  final bool hasMore;
  final bool isLoadingMore;

  const CardsLoaded(
    this.cards, {
    this.currentPage = 1,
    this.hasMore = false,
    this.isLoadingMore = false,
  });

  CardsLoaded copyWith({
    List<CardModel>? cards,
    int? currentPage,
    bool? hasMore,
    bool? isLoadingMore,
  }) => CardsLoaded(
    cards ?? this.cards,
    currentPage: currentPage ?? this.currentPage,
    hasMore: hasMore ?? this.hasMore,
    isLoadingMore: isLoadingMore ?? this.isLoadingMore,
  );

  @override
  List<Object?> get props => [cards, currentPage, hasMore, isLoadingMore];
}

class CardsError extends CardsState {
  final String message;
  const CardsError(this.message);
  @override
  List<Object?> get props => [message];
}
