import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_endpoints.dart';
import 'cashiers_state.dart';

class CashiersCubit extends Cubit<CashiersState> {
  CashiersCubit() : super(CashiersLoading()) {
    loadCashiers();
  }

  /// GET /cashiers?page&limit — كاشيرات فرع الأدمن الحالي فقط
  Future<void> loadCashiers() async {
    emit(CashiersLoading());
    try {
      final response = await ApiClient.instance.get(
        ApiEndpoints.cashiers,
        queryParameters: {'page': 1, 'limit': 50},
      );
      final data = response.data;
      final List rawList = data is Map
          ? (data['data'] ?? data['items'] ?? [])
          : data;
      final cashiers = rawList
          .map((e) => CashierModel.fromJson(e as Map<String, dynamic>))
          .toList();
      emit(CashiersLoaded(cashiers));
    } on ApiException catch (e) {
      emit(CashiersError(e.message));
    }
  }

  /// POST /cashiers { name, email, password, canTopup, canWithdraw, canCreateCard }
  /// branchId يُؤخذ من التوكن تلقائياً — لا يُرسل.
  Future<bool> createCashier({
    required String name,
    required String email,
    required String password,
    required bool canTopup,
    required bool canWithdraw,
    required bool canCreateCard,
  }) async {
    try {
      await ApiClient.instance.post(
        ApiEndpoints.cashiers,
        data: {
          'name': name,
          'email': email,
          'password': password,
          'canTopup': canTopup,
          'canWithdraw': canWithdraw,
          'canCreateCard': canCreateCard,
        },
      );
      await loadCashiers();
      return true;
    } on ApiException catch (e) {
      emit(CashiersError(e.message));
      return false;
    }
  }

  /// PATCH /cashiers/:id/permissions — يحدّث فقط الصلاحيات المرسلة
  Future<void> updatePermissions(
    String cashierId, {
    bool? canTopup,
    bool? canWithdraw,
    bool? canCreateCard,
  }) async {
    try {
      await ApiClient.instance.patch(
        ApiEndpoints.cashierPermissions(cashierId),
        data: {
          if (canTopup != null) 'canTopup': canTopup,
          if (canWithdraw != null) 'canWithdraw': canWithdraw,
          if (canCreateCard != null) 'canCreateCard': canCreateCard,
        },
      );
      await loadCashiers();
    } on ApiException catch (e) {
      emit(CashiersError(e.message));
    }
  }

  Future<void> toggleActive(String cashierId) async {
    try {
      await ApiClient.instance.patch(
        ApiEndpoints.cashierToggleActive(cashierId),
      );
      await loadCashiers();
    } on ApiException catch (e) {
      emit(CashiersError(e.message));
    }
  }

  Future<bool> resetPassword(String cashierId, String newPassword) async {
    try {
      await ApiClient.instance.patch(
        ApiEndpoints.cashierResetPassword(cashierId),
        data: {'newPassword': newPassword},
      );
      return true;
    } on ApiException catch (e) {
      emit(CashiersError(e.message));
      return false;
    }
  }
}
