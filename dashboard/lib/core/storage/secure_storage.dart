import 'package:shared_preferences/shared_preferences.dart';

/// تخزين التوكن بالداشبورد — shared_preferences بدل flutter_secure_storage
/// لأن الأخير غير مدعوم بشكل مناسب على الويب. الداشبورد أصلاً بيفتح بمتصفح
/// على جهاز الموظف نفسه (مش موبايل عام)، فمستوى الحماية هذا كافٍ هون.
class SecureStorage {
  SecureStorage._();
  static final SecureStorage instance = SecureStorage._();

  static const _kToken = 'admin_access_token';
  static const _kRole = 'admin_role';
  static const _kEmail = 'admin_email';
  static const _kBranchId = 'admin_branch_id';

  Future<void> saveSession(
    String token,
    String role,
    String email, {
    String? branchId,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kToken, token);
    await prefs.setString(_kRole, role);
    await prefs.setString(_kEmail, email);
    if (branchId != null) {
      await prefs.setString(_kBranchId, branchId);
    } else {
      await prefs.remove(_kBranchId);
    }
  }

  Future<String?> getBranchId() async =>
      (await SharedPreferences.getInstance()).getString(_kBranchId);

  Future<String?> getToken() async =>
      (await SharedPreferences.getInstance()).getString(_kToken);

  Future<String?> getRole() async =>
      (await SharedPreferences.getInstance()).getString(_kRole);

  Future<String?> getEmail() async =>
      (await SharedPreferences.getInstance()).getString(_kEmail);

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kToken);
    await prefs.remove(_kRole);
    await prefs.remove(_kEmail);
    await prefs.remove(_kBranchId);
  }
}
