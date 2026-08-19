import 'package:equatable/equatable.dart';

/// إحصائيات فرع الأدمن — مطابق تماماً لشكل الرد الفعلي المؤكد من
/// GET /admin/super/admins/:adminId/stats
class BranchStatsModel extends Equatable {
  final String branchName;
  final String? branchAddress;
  final bool branchIsActive;
  final int totalCards;
  final int activeCards;
  final int totalCashiers;
  final int activeCashiers;
  final String activeCardsBalanceSum;
  final int transactionsCount;

  const BranchStatsModel({
    required this.branchName,
    this.branchAddress,
    required this.branchIsActive,
    required this.totalCards,
    required this.activeCards,
    required this.totalCashiers,
    required this.activeCashiers,
    required this.activeCardsBalanceSum,
    required this.transactionsCount,
  });

  factory BranchStatsModel.fromJson(Map<String, dynamic> json) {
    final branch = json['branch'] as Map<String, dynamic>?;
    return BranchStatsModel(
      branchName: branch?['name']?.toString() ?? '—',
      branchAddress: branch?['address']?.toString(),
      branchIsActive: branch?['isActive'] as bool? ?? true,
      totalCards: (json['totalCards'] as num?)?.toInt() ?? 0,
      activeCards: (json['activeCards'] as num?)?.toInt() ?? 0,
      totalCashiers: (json['totalCashiers'] as num?)?.toInt() ?? 0,
      activeCashiers: (json['activeCashiers'] as num?)?.toInt() ?? 0,
      activeCardsBalanceSum:
          json['activeCardsBalanceSum']?.toString() ?? '0',
      transactionsCount: (json['transactionsCount'] as num?)?.toInt() ?? 0,
    );
  }

  @override
  List<Object?> get props => [
    branchName,
    branchAddress,
    branchIsActive,
    totalCards,
    activeCards,
    totalCashiers,
    activeCashiers,
    activeCardsBalanceSum,
    transactionsCount,
  ];
}

class AdminModel extends Equatable {
  final String id;
  final String name;
  final String email;
  final String role; // SUPER_ADMIN | BUSINESS_ADMIN | CASHIER
  final String? branchId;
  final String? branchName;
  final bool isActive;
  final int? activeCardsCount; // null لو الأدمن مش مربوط بفرع (SUPER_ADMIN)

  const AdminModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.branchId,
    this.branchName,
    required this.isActive,
    this.activeCardsCount,
  });

  factory AdminModel.fromJson(Map<String, dynamic> json) => AdminModel(
    id: json['id'] as String,
    name: json['name']?.toString() ?? '—',
    email: json['email']?.toString() ?? '—',
    role: json['role']?.toString() ?? '—',
    branchId: json['branchId']?.toString() ?? json['branch']?['id']?.toString(),
    branchName: json['branchName']?.toString() ?? json['branch']?['name']?.toString(),
    isActive: json['isActive'] as bool? ?? true,
    activeCardsCount: json['activeCardsCount'] as int?,
  );

  AdminModel copyWithBranchName(String? name) => AdminModel(
    id: id,
    name: this.name,
    email: email,
    role: role,
    branchId: branchId,
    branchName: name,
    isActive: isActive,
    activeCardsCount: activeCardsCount,
  );

  @override
  List<Object?> get props => [
    id,
    name,
    email,
    role,
    branchId,
    branchName,
    isActive,
    activeCardsCount,
  ];
}

abstract class SuperAdminState extends Equatable {
  const SuperAdminState();
  @override
  List<Object?> get props => [];
}

class SuperAdminLoading extends SuperAdminState {}

class SuperAdminLoaded extends SuperAdminState {
  final List<AdminModel> admins;
  const SuperAdminLoaded(this.admins);
  @override
  List<Object?> get props => [admins];
}

class SuperAdminError extends SuperAdminState {
  final String message;
  const SuperAdminError(this.message);
  @override
  List<Object?> get props => [message];
}
