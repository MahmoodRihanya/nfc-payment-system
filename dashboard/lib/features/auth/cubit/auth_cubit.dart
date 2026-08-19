import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_endpoints.dart';
import '../../../core/storage/secure_storage.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit() : super(AuthInitial()) {
    _checkExistingSession();
    ApiClient.instance.onUnauthorized = _handleSessionExpired;
  }

  bool _isHandlingExpiry = false;

  Future<void> _checkExistingSession() async {
    final token = await SecureStorage.instance.getToken();
    final role = await SecureStorage.instance.getRole();
    final email = await SecureStorage.instance.getEmail();
    if (token != null && role != null && email != null) {
      emit(AuthAuthenticated(role: roleFromString(role), email: email));
    } else {
      emit(AuthUnauthenticated());
    }
  }

  Future<void> _handleSessionExpired() async {
    if (_isHandlingExpiry) return;
    _isHandlingExpiry = true;
    await SecureStorage.instance.clear();
    emit(const AuthSessionExpired());
    _isHandlingExpiry = false;
  }

  /// POST /auth/login — الداشبورد مخصص لـ BUSINESS_ADMIN و SUPER_ADMIN فقط.
  /// حسابات CASHIER تُرفض هون بوضوح (هي مخصصة لتطبيق الموبايل حصراً).
  Future<void> login({required String email, required String password}) async {
    emit(AuthLoading());
    try {
      final response = await ApiClient.instance.post(
        ApiEndpoints.adminLogin,
        data: {'email': email, 'password': password},
      );

      final data = response.data as Map<String, dynamic>;
      final token = data['accessToken'] as String;
      final role = data['user']['role'] as String;

      if (role == 'CASHIER') {
        emit(
          const AuthError(
            'هذا الحساب مخصص لتطبيق الموظف على الموبايل، وليس للداشبورد.',
          ),
        );
        return;
      }

      // GET /auth/me لجلب branchId الفعلي — مطلوب حالياً بـ POST /cards
      // رغم إنه موثّق نظرياً إنه يُفرض من التوكن (يبدو التطبيق العملي لسا
      // ما اكتمل بالكامل بالباك اند لهذي النقطة تحديداً).
      String? branchId;
      try {
        final meResponse = await ApiClient.instance.get(ApiEndpoints.adminMe);
        final meData = meResponse.data as Map<String, dynamic>;
        branchId =
            meData['branchId']?.toString() ??
            meData['user']?['branchId']?.toString();
      } catch (_) {
        // لو فشل جلب /auth/me لأي سبب، نكمّل بدون branchId ونعتمد
        // على أي منطق احتياطي بشاشات إنشاء البطاقة
      }

      await SecureStorage.instance.saveSession(
        token,
        role,
        email,
        branchId: branchId,
      );
      emit(AuthAuthenticated(role: roleFromString(role), email: email));
    } on ApiException catch (e) {
      emit(AuthError(e.message));
    }
  }

  Future<void> logout() async {
    await SecureStorage.instance.clear();
    emit(AuthUnauthenticated());
  }
}
