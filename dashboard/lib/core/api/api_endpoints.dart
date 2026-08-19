import 'package:flutter_dotenv/flutter_dotenv.dart';


class ApiEndpoints {
  ApiEndpoints._();

  static String get baseUrl => dotenv.env['BASE_URL']!;

  static const String adminLogin = '/auth/login';
  static const String adminMe = '/auth/me';

  static const String branches = '/branches';

  static const String cards = '/cards';
  static String cardDetails(String id) => '/cards/$id';
  static String cardByUidAdmin(String uid) => '/cards/by-uid/$uid';
  static String customerCardByNumber(String cardNumber) =>
      '/customer/card/$cardNumber';
  static String cardDeactivate(String id) => '/cards/$id/deactivate';
  static String cardReactivate(String id) => '/cards/$id/reactivate';
  static String cardTopup(String id) => '/cards/$id/topup';
  static String cardWithdraw(String id) => '/cards/$id/withdraw';

  static const String transactions = '/transactions';

  static const String devices = '/devices';

  static const String topupOffers = '/admin/topup-offers';
  static String topupOfferById(String id) => '/admin/topup-offers/$id';
  static const String electronicTopupSettings =
      '/admin/settings/electronic-topup';

  // --- Super Admin: إدارة الأدمنز عبر الشركة ---
  static const String superAdmins = '/admin/super/admins';
  static String superAdminResetPassword(String id) =>
      '/admin/super/admins/$id/reset-password';
  static String superAdminToggleActive(String id) =>
      '/admin/super/admins/$id/toggle-active';
  static String superAdminStats(String adminId) =>
      '/admin/super/admins/$adminId/stats';

  // --- إدارة الكاشير (مدير الفرع) ---
  static const String cashiers = '/cashiers';
  static String cashierById(String id) => '/cashiers/$id';
  static String cashierPermissions(String id) => '/cashiers/$id/permissions';
  static String cashierToggleActive(String id) => '/cashiers/$id/toggle-active';
  static String cashierResetPassword(String id) =>
      '/cashiers/$id/reset-password';

  static const String health = '/health';
}
