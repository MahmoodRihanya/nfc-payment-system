import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// يخزّن توكن الموظف بشكل آمن. بما إنه دخول الزبون أُلغي بالكامل (الاستعلام
/// عن الرصيد صار عبر UID مباشرة بدون أي حساب)، ما عاد في داعي لتخزين
/// توكن زبون إطلاقاً.
class SecureStorage {
  SecureStorage._();
  static final SecureStorage instance = SecureStorage._();

  final _storage = const FlutterSecureStorage();

  static const _kAdminToken = 'admin_access_token';
  static const _kAdminRole = 'admin_role';
  static const _kAdminEmail = 'admin_email';
  static const _kAdminBranchId = 'admin_branch_id';
  static const _kCanCreateCard = 'cashier_can_create_card';
  static const _kUserType = 'user_type'; // 'employee' | 'customer'

  /// نوع المستخدم المختار أول مرة بفتح التطبيق — null يعني لسا ما اختار
  Future<String?> getUserType() => _storage.read(key: _kUserType);
  Future<void> setUserType(String type) =>
      _storage.write(key: _kUserType, value: type);
  Future<void> clearUserType() => _storage.delete(key: _kUserType);

  Future<void> saveAdminToken(
    String token,
    String role,
    String email, {
    String? branchId,
  }) async {
    await _storage.write(key: _kAdminToken, value: token);
    await _storage.write(key: _kAdminRole, value: role);
    await _storage.write(key: _kAdminEmail, value: email);
    if (branchId != null) {
      await _storage.write(key: _kAdminBranchId, value: branchId);
    } else {
      await _storage.delete(key: _kAdminBranchId);
    }
  }

  Future<String?> getAdminToken() => _storage.read(key: _kAdminToken);
  Future<String?> getAdminRole() => _storage.read(key: _kAdminRole);
  Future<String?> getAdminEmail() => _storage.read(key: _kAdminEmail);
  Future<String?> getAdminBranchId() => _storage.read(key: _kAdminBranchId);

  /// لا يوجد endpoint حالياً يرجّع صلاحيات الكاشير لنفسه (canCreateCard/
  /// canTopup/canWithdraw) — فبنعتمد أسلوب "تعلّم من أول رفض": أول ما يجرّب
  /// الكاشير إنشاء بطاقة ويرجع 403، نخزّن النتيجة محلياً ونخفي الزر لاحقاً.
  /// null = لسا ما جربنا (نعرض الزر افتراضياً)، true/false = نتيجة مؤكدة.
  Future<void> setCanCreateCard(bool value) =>
      _storage.write(key: _kCanCreateCard, value: value.toString());

  Future<bool?> getCanCreateCard() async {
    final value = await _storage.read(key: _kCanCreateCard);
    if (value == null) return null;
    return value == 'true';
  }

  Future<void> clearAdminToken() async {
    await _storage.delete(key: _kAdminToken);
    await _storage.delete(key: _kAdminRole);
    await _storage.delete(key: _kAdminEmail);
    await _storage.delete(key: _kAdminBranchId);
    await _storage.delete(key: _kCanCreateCard);
  }
}
