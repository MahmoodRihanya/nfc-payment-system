import 'package:flutter/material.dart';

/// لوحة ألوان مستوحاة من الهوية البصرية السورية:
/// - أخضر العلم (اللون الأساسي)
/// - ذهبي العقاب (لون التمييز — الأزرار المهمة والعناصر البارزة)
/// - أحمر النجوم (تحذيرات، خصم/سحب)
/// - أسود وأبيض (نصوص وخلفيات محايدة)
class AppColors {
  AppColors._();

  // 🟢 أخضر العلم — اللون الأساسي للتطبيق
  static const Color flagGreen = Color(0xFF007A3D);
  static const Color deepGreen = Color(0xFF0D3B24); // أخضر داكن (خلفية الشعار)
  static const Color lightGreen = Color(0xFFE3F2E9); // خلفيات فاتحة/بطاقات

  // 🟡 ذهبي العقاب — لون التمييز (Accent)
  static const Color eagleGold = Color(0xFFC9A227);
  static const Color eagleGoldLight = Color(0xFFF3E5B0);

  // 🔴 أحمر النجوم — تحذير / خصم
  static const Color starRed = Color(0xFFCE1126);

  // محايد
  static const Color pureBlack = Color(0xFF1A1A1A);
  static const Color offWhite = Color(0xFFFAFAF8);
  static const Color grey = Color(0xFF8A8A8A);
}
