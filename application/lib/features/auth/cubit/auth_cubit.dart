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
    final token = await SecureStorage.instance.getAdminToken();
    final email = await SecureStorage.instance.getAdminEmail();
    if (token != null && email != null) {
      emit(AuthAuthenticated(email: email));
    } else {
      emit(AuthUnauthenticated());
    }
  }

  Future<void> _handleSessionExpired() async {
    if (_isHandlingExpiry) return;
    _isHandlingExpiry = true;
    await SecureStorage.instance.clearAdminToken();
    emit(const AuthSessionExpired());
    _isHandlingExpiry = false;
  }

  /// تسجيل دخول الموظف (Cashier بشكل أساسي بهاد التطبيق)
  /// POST /auth/login -> { accessToken, user: { role, email, ... } }
  Future<void> loginAsEmployee({
    required String email,
    required String password,
  }) async {
    emit(AuthLoading());
    try {
      final response = await ApiClient.instance.post(
        ApiEndpoints.adminLogin,
        data: {'email': email, 'password': password},
      );

      final data = response.data as Map<String, dynamic>;
      final token = data['accessToken'] as String;
      final role = data['user']['role'] as String;

      // هذا التطبيق مخصص للكاشير فقط — الداشبورد هو المكان الصحيح
      // لحسابات Business Admin و Super Admin (نفس الفصل يلي مطبّق بالداشبورد
      // بالاتجاه المعاكس، حيث يُرفض دخول الكاشير هناك).
      if (role != 'CASHIER') {
        emit(
          const AuthError(
            'هذا حساب مدير ولديه صلاحية الوصول إلى الداشبورد — '
            'الرجاء استخدام الداشبورد بدل تطبيق الموبايل.',
          ),
        );
        return;
      }

      // نحفظ التوكن أول (بدون branchId مؤقتاً) عشان نقدر نستخدمه بطلب
      // GET /auth/me مباشرة (الـ ApiClient بياخد التوكن من التخزين).
      await SecureStorage.instance.saveAdminToken(token, role, email);

      String? branchId;
      try {
        final meResponse = await ApiClient.instance.get(
          ApiEndpoints.adminMe,
          authType: AuthType.admin,
        );
        final meData = meResponse.data as Map<String, dynamic>;
        branchId =
            meData['branchId']?.toString() ??
            meData['user']?['branchId']?.toString();
      } catch (_) {
        // لو فشل جلب /auth/me لأي سبب، نكمّل بدون branchId
      }

      if (branchId != null) {
        await SecureStorage.instance.saveAdminToken(
          token,
          role,
          email,
          branchId: branchId,
        );
      }

      emit(AuthAuthenticated(email: email));
    } on ApiException catch (e) {
      emit(AuthError(e.message));
    }
  }

  Future<void> logout() async {
    await SecureStorage.instance.clearAdminToken();
    emit(AuthUnauthenticated());
  }
}
