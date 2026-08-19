import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_endpoints.dart';
import 'balance_inquiry_state.dart';

class BalanceInquiryCubit extends Cubit<BalanceInquiryState> {
  BalanceInquiryCubit() : super(InquiryIdle());

  /// GET /customer/card-by-uid/:uid — يُستخدم فقط لمسح NFC (UID فيزيائي)
  Future<void> inquireByUid(String uid) async {
    if (uid.trim().isEmpty) return;
    emit(InquiryLoading());
    try {
      final response = await ApiClient.instance.get(
        ApiEndpoints.cardByUid(uid.trim()),
      );
      final data = CardBalanceInquiryModel.fromJson(
        response.data as Map<String, dynamic>,
      );
      emit(InquiryLoaded(data));
    } on ApiException catch (e) {
      emit(InquiryError(e.message));
    }
  }

  /// GET /customer/card/:cardNumber — الإدخال اليدوي صار برقم البطاقة
  /// (الرقم القصير المطبوع على البطاقة، مثل 00000001) بدل UID.
  Future<void> inquireByCardNumber(String cardNumber) async {
    if (cardNumber.trim().isEmpty) return;
    emit(InquiryLoading());
    try {
      final response = await ApiClient.instance.get(
        ApiEndpoints.cardByNumber(cardNumber.trim()),
      );
      final data = CardBalanceInquiryModel.fromJson(
        response.data as Map<String, dynamic>,
      );
      emit(InquiryLoaded(data));
    } on ApiException catch (e) {
      emit(InquiryError(e.message));
    }
  }

  void reset() => emit(InquiryIdle());
}
