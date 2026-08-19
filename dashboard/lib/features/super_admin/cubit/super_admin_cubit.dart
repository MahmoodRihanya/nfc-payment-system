import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_endpoints.dart';
import 'super_admin_state.dart';

class SuperAdminCubit extends Cubit<SuperAdminState> {
  SuperAdminCubit() : super(SuperAdminLoading()) {
    loadAdmins();
  }

  Future<void> loadAdmins() async {
    emit(SuperAdminLoading());
    try {
      final response = await ApiClient.instance.get(ApiEndpoints.superAdmins);
      final data = response.data;
      final List rawList = data is Map
          ? (data['data'] ?? data['items'] ?? [])
          : data;
      var admins = rawList
          .map((e) => AdminModel.fromJson(e as Map<String, dynamic>))
          .toList();

      // الرد بيرجع branchId بس (بدون اسم الفرع) — نجيب قائمة الفروع
      // مرة وحدة ونبني خريطة id -> name لربطهم محلياً (نفس نمط ربط
      // اسم الزبون بسجل العمليات).
      try {
        final branchesResponse = await ApiClient.instance.get(
          ApiEndpoints.branches,
        );
        final branchesData = branchesResponse.data;
        final List rawBranches = branchesData is Map
            ? (branchesData['data'] ?? branchesData['items'] ?? [])
            : (branchesData is List ? branchesData : const []);

        final nameById = <String, String>{};
        for (final raw in rawBranches) {
          if (raw is Map) {
            final id = raw['id']?.toString();
            if (id != null) {
              nameById[id] = raw['name']?.toString() ?? '—';
            }
          }
        }

        admins = admins
            .map(
              (a) => a.branchId != null && nameById.containsKey(a.branchId)
                  ? a.copyWithBranchName(nameById[a.branchId])
                  : a,
            )
            .toList();
      } catch (_) {
        // نتجاهل فشل جلب أسماء الفروع ونعرض الأدمنز بدونها بدل ما نمنع الشاشة كلها
      }

      emit(SuperAdminLoaded(admins));
    } on ApiException catch (e) {
      emit(SuperAdminError(e.message));
    }
  }

  /// POST /admin/super/admins { name, email, password, branchId }
  /// ملاحظة مهمة: هذا الـ endpoint مخصص لإنشاء "مدير فرع" (BUSINESS_ADMIN)
  /// فقط — الدور يُحدَّد تلقائياً بالباك اند، وإرسال حقل role يُرفض
  /// بخطأ "property role should not exist" (whitelist validation صارمة).
  Future<bool> createAdmin({
    required String name,
    required String email,
    required String password,
    required String branchId,
  }) async {
    try {
      await ApiClient.instance.post(
        ApiEndpoints.superAdmins,
        data: {
          'name': name,
          'email': email,
          'password': password,
          'branchId': branchId,
        },
      );
      await loadAdmins();
      return true;
    } on ApiException catch (e) {
      emit(SuperAdminError(e.message));
      return false;
    }
  }

  /// يرجع كلمة السر الجديدة لو السيرفر ولّدها ورجّعها، أو null
  Future<String?> resetPassword(String adminId, {String? newPassword}) async {
    try {
      final response = await ApiClient.instance.patch(
        ApiEndpoints.superAdminResetPassword(adminId),
        data: newPassword != null ? {'newPassword': newPassword} : null,
      );
      final data = response.data;
      return data is Map ? data['newPassword']?.toString() : null;
    } on ApiException catch (e) {
      emit(SuperAdminError(e.message));
      return null;
    }
  }

  Future<void> toggleActive(String adminId) async {
    try {
      await ApiClient.instance.patch(
        ApiEndpoints.superAdminToggleActive(adminId),
      );
      await loadAdmins();
    } on ApiException catch (e) {
      emit(SuperAdminError(e.message));
    }
  }

  /// GET /admin/super/admins/:adminId/stats — إحصائيات فرع الأدمن الكاملة
  Future<BranchStatsModel?> fetchStats(String adminId) async {
    try {
      final response = await ApiClient.instance.get(
        ApiEndpoints.superAdminStats(adminId),
      );
      return BranchStatsModel.fromJson(response.data as Map<String, dynamic>);
    } on ApiException catch (e) {
      emit(SuperAdminError(e.message));
      return null;
    }
  }
}
