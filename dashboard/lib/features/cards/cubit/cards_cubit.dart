import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_endpoints.dart';
import '../../../core/storage/secure_storage.dart';
import 'cards_state.dart';

class CardsCubit extends Cubit<CardsState> {
  CardsCubit() : super(CardsLoading()) {
    loadCards();
  }

  static const _pageSize = 50;

  /// GET /cards — يدعم بس page/limit (وid كفلتر اختياري). لا يوجد بحث نصي
  /// بالاسم/الهاتف حالياً (مؤكد: "property search should not exist").
  Future<void> loadCards() async {
    emit(CardsLoading());
    try {
      final response = await ApiClient.instance.get(
        ApiEndpoints.cards,
        queryParameters: {'page': 1, 'limit': _pageSize},
      );
      final data = response.data;
      final List rawList = data is Map
          ? (data['data'] ?? data['items'] ?? [])
          : data;
      final cards = rawList
          .map((e) => CardModel.fromJson(e as Map<String, dynamic>))
          .toList();

      int totalPages = 1;
      if (data is Map && data['meta'] is Map) {
        totalPages = (data['meta']['totalPages'] as num?)?.toInt() ?? 1;
      }

      emit(CardsLoaded(cards, currentPage: 1, hasMore: totalPages > 1));
    } on ApiException catch (e) {
      emit(CardsError(e.message));
    }
  }

  /// يجيب الصفحة التالية ويضيفها لآخر القائمة الحالية (بدل استبدالها).
  Future<void> loadMore() async {
    final current = state;
    if (current is! CardsLoaded || !current.hasMore || current.isLoadingMore) {
      return;
    }

    emit(current.copyWith(isLoadingMore: true));
    try {
      final nextPage = current.currentPage + 1;
      final response = await ApiClient.instance.get(
        ApiEndpoints.cards,
        queryParameters: {'page': nextPage, 'limit': _pageSize},
      );
      final data = response.data;
      final List rawList = data is Map
          ? (data['data'] ?? data['items'] ?? [])
          : data;
      final newCards = rawList
          .map((e) => CardModel.fromJson(e as Map<String, dynamic>))
          .toList();

      int totalPages = nextPage;
      if (data is Map && data['meta'] is Map) {
        totalPages = (data['meta']['totalPages'] as num?)?.toInt() ?? nextPage;
      }

      emit(
        current.copyWith(
          cards: [...current.cards, ...newCards],
          currentPage: nextPage,
          hasMore: nextPage < totalPages,
          isLoadingMore: false,
        ),
      );
    } on ApiException catch (_) {
      // نفشل بصمت هون (ما نستبدل الحالة بـ CardsError) عشان ما نفقد
      // القائمة المحمّلة أصلاً — بس نوقف مؤشر التحميل.
      emit(current.copyWith(isLoadingMore: false));
    }
  }

  /// GET /customer/card/:cardNumber — endpoint عام (بدون توكن) بالرقم
  /// القصير المطبوع على البطاقة (مثل 00000001)، مش UID فيزيائي.
  Future<CardModel?> lookupByCardNumber(String cardNumber) async {
    try {
      final response = await ApiClient.instance.get(
        ApiEndpoints.customerCardByNumber(cardNumber.trim()),
        auth: false,
      );
      return CardModel.fromJson(response.data as Map<String, dynamic>);
    } on ApiException catch (e) {
      emit(CardsError(e.message));
      return null;
    }
  }

  /// POST /cards { customerName, customerPhone, initialBalance, branchId, uidFingerprint }
  /// - branchId: لو انبعت صراحة (اختيار Super Admin يدوي) نستخدمه، وإلا
  ///   نستخدم فرع المستخدم الحالي المحفوظ محلياً (Business Admin).
  /// - uidFingerprint إلزامي الآن — ما نبعت طلب أبداً بدونه.
  Future<bool> createCard({
    required String customerName,
    required String customerPhone,
    required double initialBalance,
    required String uidFingerprint,
    String? branchId,
  }) async {
    try {
      final effectiveBranchId =
          branchId ?? await SecureStorage.instance.getBranchId();
      await ApiClient.instance.post(
        ApiEndpoints.cards,
        data: {
          'customerName': customerName,
          'customerPhone': customerPhone,
          'initialBalance': initialBalance,
          if (effectiveBranchId != null) 'branchId': effectiveBranchId,
          'uidFingerprint': uidFingerprint,
        },
      );
      await loadCards();
      return true;
    } on ApiException catch (e) {
      emit(CardsError(e.message));
      return false;
    }
  }

  Future<CardDetailModel?> fetchCardDetail(String cardId) async {
    try {
      final response = await ApiClient.instance.get(
        ApiEndpoints.cardDetails(cardId),
      );
      return CardDetailModel.fromJson(response.data as Map<String, dynamic>);
    } on ApiException catch (e) {
      emit(CardsError(e.message));
      return null;
    }
  }

  Future<bool> topup(String cardId, double amount) async {
    try {
      await ApiClient.instance.post(
        ApiEndpoints.cardTopup(cardId),
        data: {'amount': amount},
      );
      await loadCards();
      return true;
    } on ApiException catch (e) {
      emit(CardsError(e.message));
      return false;
    }
  }

  Future<bool> withdraw(String cardId, double amount) async {
    try {
      await ApiClient.instance.post(
        ApiEndpoints.cardWithdraw(cardId),
        data: {'amount': amount},
      );
      await loadCards();
      return true;
    } on ApiException catch (e) {
      emit(CardsError(e.message));
      return false;
    }
  }

  Future<bool> toggleActive(String cardId, bool activate) async {
    try {
      final path = activate
          ? ApiEndpoints.cardReactivate(cardId)
          : ApiEndpoints.cardDeactivate(cardId);
      await ApiClient.instance.patch(path);
      await loadCards();
      return true;
    } on ApiException catch (e) {
      emit(CardsError(e.message));
      return false;
    }
  }
}
