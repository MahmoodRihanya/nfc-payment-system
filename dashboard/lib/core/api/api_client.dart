import 'package:dio/dio.dart';

import '../storage/secure_storage.dart';
import 'api_endpoints.dart';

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
        receiveTimeout: const Duration(seconds: 15),
        headers: {'Content-Type': 'application/json'},
      ),
    );
  }

  static final ApiClient instance = ApiClient._internal();
  late final Dio _dio;

  /// يُستدعى تلقائياً عند 401 (توكن منتهي) — AuthCubit بيسجّله ليعمل logout
  void Function()? onUnauthorized;

  Future<Response> _request(
    String method,
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    bool auth = true,
  }) async {
    try {
      final headers = <String, dynamic>{};
      if (auth) {
        final token = await SecureStorage.instance.getToken();
        if (token != null) headers['Authorization'] = 'Bearer $token';
      }

      return await _dio.request(
        path,
        data: data,
        queryParameters: queryParameters,
        options: Options(method: method, headers: headers),
      );
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  ApiException _mapError(DioException e) {
    final response = e.response;
    if (response == null) {
      return ApiException(
        'تعذّر الاتصال بالسيرفر. تأكد إنه الباك اند شغال وعنوان baseUrl صحيح.',
      );
    }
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
    bool auth = true,
  }) => _request('GET', path, queryParameters: queryParameters, auth: auth);

  Future<Response> post(String path, {Object? data}) =>
      _request('POST', path, data: data);

  Future<Response> patch(String path, {Object? data}) =>
      _request('PATCH', path, data: data);
}
