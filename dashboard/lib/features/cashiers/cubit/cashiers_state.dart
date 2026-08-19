import 'package:equatable/equatable.dart';

class CashierModel extends Equatable {
  final String id;
  final String name;
  final String email;
  final bool canTopup;
  final bool canWithdraw;
  final bool canCreateCard;
  final bool isActive;

  const CashierModel({
    required this.id,
    required this.name,
    required this.email,
    required this.canTopup,
    required this.canWithdraw,
    required this.canCreateCard,
    required this.isActive,
  });

  factory CashierModel.fromJson(Map<String, dynamic> json) => CashierModel(
    id: json['id'] as String,
    name: json['name']?.toString() ?? '—',
    email: json['email']?.toString() ?? '—',
    canTopup: json['canTopup'] as bool? ?? false,
    canWithdraw: json['canWithdraw'] as bool? ?? false,
    canCreateCard: json['canCreateCard'] as bool? ?? false,
    isActive: json['isActive'] as bool? ?? true,
  );

  @override
  List<Object?> get props => [
    id,
    name,
    email,
    canTopup,
    canWithdraw,
    canCreateCard,
    isActive,
  ];
}

abstract class CashiersState extends Equatable {
  const CashiersState();
  @override
  List<Object?> get props => [];
}

class CashiersLoading extends CashiersState {}

class CashiersLoaded extends CashiersState {
  final List<CashierModel> cashiers;
  const CashiersLoaded(this.cashiers);
  @override
  List<Object?> get props => [cashiers];
}

class CashiersError extends CashiersState {
  final String message;
  const CashiersError(this.message);
  @override
  List<Object?> get props => [message];
}
