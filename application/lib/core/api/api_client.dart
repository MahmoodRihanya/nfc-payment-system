import 'package:dio/dio.dart';

import '../storage/secure_storage.dart';
import 'api_endpoints.dart';

/// نوع التوكن المستخدم بالطلب — لأنه عندنا نظامي مصادقة منفصلين تماماً
/// (JWT الإدارة و JWT الزبون)، ولازم نبعت الصحيح حسب نوع الطلب.
enum AuthType { admin, none }

/// استثناء موحّد لأخطاء الـ API، مبني على شكل الرد الفعلي من NestJS:
/// { "statusCode": 400, "message": "...", "error": "Bad Request" }
class ApiException implements Exception {
  final int? statusCode;
  final String message;

  ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

class ApiClient {
  ApiClient._internal() {
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiEndpoints.baseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        headers: {'Content-Type': 'application/json'},
      ),
    );
  }

  static final ApiClient instance = ApiClient._internal();
  late final Dio _dio;

  /// يُستدعى تلقائياً كلما رجع السيرفر 401 (توكن منتهي أو غير صالح)
  /// عشان نرجّع المستخدم لشاشة تسجيل الدخول بدل ما يبقى عالق برسائل خطأ غامضة.
  /// AuthCubit بيسجّل هالدالة عند إنشائه (شوف auth_cubit.dart).
  void Function()? onUnauthorized;

  Future<Response> _request(
    String method,
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    AuthType authType = AuthType.none,
    Map<String, dynamic>? extraHeaders,
  }) async {
    try {
      final headers = <String, dynamic>{...?extraHeaders};

      if (authType == AuthType.admin) {
        final token = await SecureStorage.instance.getAdminToken();
        if (token != null) headers['Authorization'] = 'Bearer $token';
      }

      final response = await _dio.request(
        path,
        data: data,
        queryParameters: queryParameters,
        options: Options(method: method, headers: headers),
      );
      return response;
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  ApiException _mapError(DioException e) {
    final response = e.response;
    if (response == null) {
      // لا يوجد اتصال بالسيرفر إطلاقاً
      return ApiException(
        'تعذّر الاتصال بالسيرفر. تأكد إنه الباك اند شغال وإنه عنوان baseUrl صحيح.',
      );
    }

    // توكن منتهي أو غير صالح -> بلّغ AuthCubit عشان يسجل خروج المستخدم تلقائياً
    if (response.statusCode == 401) {
      onUnauthorized?.call();
    }

    final data = response.data;
    String message = 'حدث خطأ غير متوقع';
    if (data is Map && data['message'] != null) {
      final m = data['message'];
      message = m is List ? m.join('، ') : m.toString();
    }

    return ApiException(message, statusCode: response.statusCode);
  }

  Future<Response> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    AuthType authType = AuthType.none,
  }) => _request(
    'GET',
    path,
    queryParameters: queryParameters,
    authType: authType,
  );

  Future<Response> post(
    String path, {
    Object? data,
    AuthType authType = AuthType.none,
    Map<String, dynamic>? extraHeaders,
  }) => _request(
    'POST',
    path,
    data: data,
    authType: authType,
    extraHeaders: extraHeaders,
  );

  Future<Response> patch(
    String path, {
    Object? data,
    AuthType authType = AuthType.none,
  }) => _request('PATCH', path, data: data, authType: authType);
}
