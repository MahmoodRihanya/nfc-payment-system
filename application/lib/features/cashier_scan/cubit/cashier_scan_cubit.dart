import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/api/api_client.dart';
import '../../../core/api/api_endpoints.dart';
import 'cashier_scan_state.dart';

class CashierScanCubit extends Cubit<CashierScanState> {
  CashierScanCubit() : super(ScanIdle());

  /// GET /cards/by-uid/:uid — بحث إداري ضمن فرع الكاشير
  Future<void> lookupByUid(String uid) async {
    if (uid.trim().isEmpty) return;
    emit(ScanLoading());
    try {
      final response = await ApiClient.instance.get(
        ApiEndpoints.cardByUidAdmin(uid.trim()),
        authType: AuthType.admin,
      );
      final card = ScannedCardModel.fromJson(
        response.data as Map<String, dynamic>,
      );
      emit(ScanLoaded(card, uid.trim()));
    } on ApiException catch (e) {
      if (e.statusCode == 404) {
        emit(ScanNotFound(uid.trim()));
      } else {
        emit(ScanError(e.message));
      }
    }
  }

  /// POST /cards/by-uid/:uid/topup { amount } — يتطلب canTopup=true
  Future<void> topup(String uid, ScannedCardModel card, double amount) async {
    emit(ScanLoading());
    try {
      final response = await ApiClient.instance.post(
        ApiEndpoints.cardByUidTopup(uid),
        data: {'amount': amount},
        authType: AuthType.admin,
      );
      final updated = _mergeBalance(card, response.data);
      emit(ScanLoaded(updated, uid));
    } on ApiException catch (e) {
      if (e.statusCode == 403) {
        emit(
          ScanPermissionDenied(card, uid, 'لا تملك صلاحية الشحن — راجع مديرك'),
        );
      } else {
        emit(ScanError(e.message));
      }
    }
  }

  /// POST /cards/by-uid/:uid/withdraw { amount } — يتطلب canWithdraw=true
  Future<void> withdraw(
    String uid,
    ScannedCardModel card,
    double amount,
  ) async {
    emit(ScanLoading());
    try {
      final response = await ApiClient.instance.post(
        ApiEndpoints.cardByUidWithdraw(uid),
        data: {'amount': amount},
        authType: AuthType.admin,
      );
      final updated = _mergeBalance(card, response.data);
      emit(ScanLoaded(updated, uid));
    } on ApiException catch (e) {
      if (e.statusCode == 403) {
        emit(
          ScanPermissionDenied(card, uid, 'لا تملك صلاحية السحب — راجع مديرك'),
        );
      } else {
        emit(ScanError(e.message));
      }
    }
  }

  ScannedCardModel _mergeBalance(ScannedCardModel old, dynamic responseData) {
    if (responseData is Map && responseData['balance'] != null) {
      return old.copyWithBalance(responseData['balance'].toString());
    }
    return old;
  }

  void reset() => emit(ScanIdle());
}
