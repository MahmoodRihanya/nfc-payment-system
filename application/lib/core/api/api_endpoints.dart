import 'package:flutter_dotenv/flutter_dotenv.dart';

/// كل مسارات الـ API بمكان واحد. عنوان السيرفر (baseUrl) يُقرأ من ملف
/// .env بجذر المشروع — لتغييره، عدّل قيمة BASE_URL بملف .env وأعد بناء
/// التطبيق (لا يوجد تغيير حي من داخل التطبيق بعد اليوم).
class ApiEndpoints {
  ApiEndpoints._();

  static String get baseUrl => dotenv.env['BASE_URL']!;

  // --- Auth (الإدارة: BUSINESS_ADMIN / CASHIER / SUPER_ADMIN) ---
  static const String adminLogin = '/auth/login';
  static const String adminMe = '/auth/me';

  // --- بحث/شحن/سحب بالـ UID (للموظف — JWT، ضمن فرعه) ---
  static String cardByUidAdmin(String uid) => '/cards/by-uid/$uid';
  static String cardByUidTopup(String uid) => '/cards/by-uid/$uid/topup';
  static String cardByUidWithdraw(String uid) => '/cards/by-uid/$uid/withdraw';

  // --- استعلام عام عن رصيد بطاقة (بدون أي مصادقة) ---
  static String cardByUid(String uid) => '/customer/card-by-uid/$uid';
  static String cardByNumber(String cardNumber) => '/customer/card/$cardNumber';

  // --- البطاقات (JWT إدارة) ---
  static const String cards = '/cards';
  static String cardDetails(String id) => '/cards/$id';
  static String cardDeactivate(String id) => '/cards/$id/deactivate';
  static String cardReactivate(String id) => '/cards/$id/reactivate';
  static String cardTopup(String id) => '/cards/$id/topup';
  static String cardWithdraw(String id) => '/cards/$id/withdraw';

  // --- العمليات ---
  static const String transactions = '/transactions';

  // --- الفروع ---
  static const String branches = '/branches';

  // --- فحص الصحة ---
  static const String health = '/health';
}
