import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_endpoints.dart';
import 'transactions_state.dart';

class TransactionsCubit extends Cubit<TransactionsState> {
  TransactionsCubit() : super(TransactionsLoading()) {
    loadTransactions();
  }

  static const _pageSize = 50;

  // نخزّن الفلاتر الحالية والخريطة المبنية مرة وحدة، عشان "تحميل المزيد"
  // يستخدمهم بدون ما يعيد جلب كل صفحات البطاقات من جديد كل ضغطة.
  String? _currentType;
  DateTime? _currentFrom;
  DateTime? _currentTo;
  Map<String, String> _cachedNameById = {};

  Future<void> loadTransactions({
    String? type,
    DateTime? from,
    DateTime? to,
  }) async {
    _currentType = type;
    _currentFrom = from;
    _currentTo = to;

    emit(TransactionsLoading());
    try {
      _cachedNameById = await _fetchAllCardNames();

      final response = await ApiClient.instance.get(
        ApiEndpoints.transactions,
        queryParameters: {
          'page': 1,
          'limit': _pageSize,
          if (type != null && type.isNotEmpty) 'type': type,
          if (from != null) 'from': from.toIso8601String(),
          if (to != null) 'to': to.toIso8601String(),
        },
      );
      final data = response.data;
      final List rawList = data is Map
          ? (data['data'] ?? data['items'] ?? [])
          : data;
      final rows = rawList
          .map((e) => TransactionRow.fromJson(e as Map<String, dynamic>))
          .map((tx) => tx.copyWithCustomerName(_cachedNameById[tx.cardId]))
          .toList();

      int totalPages = 1;
      if (data is Map && data['meta'] is Map) {
        totalPages = (data['meta']['totalPages'] as num?)?.toInt() ?? 1;
      }

      emit(
        TransactionsLoaded(rows, currentPage: 1, hasMore: totalPages > 1),
      );
    } on ApiException catch (e) {
      emit(TransactionsError(e.message));
    }
  }

  /// يجيب الصفحة التالية من العمليات (بنفس الفلاتر الحالية) ويضيفها للقائمة.
  Future<void> loadMore() async {
    final current = state;
    if (current is! TransactionsLoaded ||
        !current.hasMore ||
        current.isLoadingMore) {
      return;
    }

    emit(current.copyWith(isLoadingMore: true));
    try {
      final nextPage = current.currentPage + 1;
      final response = await ApiClient.instance.get(
        ApiEndpoints.transactions,
        queryParameters: {
          'page': nextPage,
          'limit': _pageSize,
          if (_currentType != null && _currentType!.isNotEmpty)
            'type': _currentType,
          if (_currentFrom != null) 'from': _currentFrom!.toIso8601String(),
          if (_currentTo != null) 'to': _currentTo!.toIso8601String(),
        },
      );
      final data = response.data;
      final List rawList = data is Map
          ? (data['data'] ?? data['items'] ?? [])
          : data;
      final newRows = rawList
          .map((e) => TransactionRow.fromJson(e as Map<String, dynamic>))
          .map((tx) => tx.copyWithCustomerName(_cachedNameById[tx.cardId]))
          .toList();

      int totalPages = nextPage;
      if (data is Map && data['meta'] is Map) {
        totalPages = (data['meta']['totalPages'] as num?)?.toInt() ?? nextPage;
      }

      emit(
        current.copyWith(
          transactions: [...current.transactions, ...newRows],
          currentPage: nextPage,
          hasMore: nextPage < totalPages,
          isLoadingMore: false,
        ),
      );
    } on ApiException catch (_) {
      emit(current.copyWith(isLoadingMore: false));
    }
  }

  /// يجيب كل صفحات البطاقات (100 بكل طلب، الحد الأقصى المسموح) ويبني
  /// خريطة id -> customerName شاملة، بغض النظر عن عدد البطاقات الكلي.
  Future<Map<String, String>> _fetchAllCardNames() async {
    final nameById = <String, String>{};
    try {
      int page = 1;
      int totalPages = 1;

      do {
        final cardsResponse = await ApiClient.instance.get(
          ApiEndpoints.cards,
          queryParameters: {'page': page, 'limit': 100},
        );
        final cardsData = cardsResponse.data;
        final List rawCards = cardsData is Map
            ? (cardsData['data'] ?? cardsData['items'] ?? [])
            : (cardsData is List ? cardsData : const []);

        for (final raw in rawCards) {
          if (raw is Map) {
            final id = raw['id']?.toString();
            if (id != null) {
              nameById[id] = raw['customerName']?.toString() ?? '—';
            }
          }
        }

        if (cardsData is Map && cardsData['meta'] is Map) {
          totalPages = (cardsData['meta']['totalPages'] as num?)?.toInt() ?? 1;
        }
        page++;
      } while (page <= totalPages);
    } catch (_) {
      // نتجاهل فشل جلب أسماء الزبائن ونعرض العمليات بدونها بدل ما نمنع الشاشة كلها
    }
    return nameById;
  }
}
