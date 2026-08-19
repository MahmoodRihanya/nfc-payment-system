import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_endpoints.dart';
import '../../../core/storage/secure_storage.dart';
import 'create_card_state.dart';

class CreateCardCubit extends Cubit<CreateCardState> {
  CreateCardCubit() : super(CreateCardInitial());

  /// POST /cards { customerName, customerPhone, initialBalance, branchId, uidFingerprint? }
  /// تأكيد جديد: uidFingerprint صار مقبولاً فعلياً بهذا الـ endpoint (8 أحرف).
  /// activationCode لم يعد موجوداً بالرد إطلاقاً (نظام تفعيل الزبون أُلغي بالكامل).
  Future<void> createCard({
    required String customerName,
    required String customerPhone,
    required double initialBalance,
    String? uidFingerprint,
  }) async {
    emit(CreateCardSubmitting());
    try {
      final branchId = await SecureStorage.instance.getAdminBranchId();
      final response = await ApiClient.instance.post(
        ApiEndpoints.cards,
        data: {
          'customerName': customerName,
          'customerPhone': customerPhone,
          'initialBalance': initialBalance,
          if (branchId != null) 'branchId': branchId,
          if (uidFingerprint != null && uidFingerprint.isNotEmpty)
            'uidFingerprint': uidFingerprint,
        },
        authType: AuthType.admin,
      );

      final data = response.data as Map<String, dynamic>;
      final cardNumber = data['cardNumber']?.toString() ?? '—';

      // نجحت العملية فعلياً — يعني الكاشير يملك الصلاحية، نأكدها محلياً
      await SecureStorage.instance.setCanCreateCard(true);

      emit(
        CreateCardSuccess(
          customerName: customerName,
          customerPhone: customerPhone,
          cardNumber: cardNumber,
        ),
      );
    } on ApiException catch (e) {
      if (e.statusCode == 403) {
        // تأكيد رسمي من السيرفر: هذا الكاشير لا يملك صلاحية إنشاء البطاقة
        await SecureStorage.instance.setCanCreateCard(false);
      }
      emit(CreateCardError(e.message));
    }
  }

  /// لإعادة تعيين الفورم بعد إنشاء بطاقة والرغبة بإنشاء واحدة جديدة
  void resetForm() {
    emit(CreateCardInitial());
  }
}
