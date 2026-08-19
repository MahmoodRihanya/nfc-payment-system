import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// العنصر المُوقّع للهوية البصرية — شريط زخرفي من خطوط متقاطعة متكررة
/// (مستوحى من النقوش الهندسية بالفن الزخرفي الشرقي)، يُستخدم أسفل الهيدرز
/// الرئيسية بكل شاشة عشان يعطي بصمة بصرية موحّدة ومميزة عبر التطبيق كامل.
class GeometricDivider extends StatelessWidget {
  final double height;
  final Color color;

  const GeometricDivider({
    super.key,
    this.height = 14,
    this.color = AppColors.eagleGold,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: height,
      child: CustomPaint(painter: _GeometricPainter(color: color)),
    );
  }
}

class _GeometricPainter extends CustomPainter {
  final Color color;
  _GeometricPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withValues(alpha: 0.55)
      ..strokeWidth = 1.6
      ..style = PaintingStyle.stroke;

    const unit = 18.0; // عرض كل وحدة زخرفية متكررة
    final count = (size.width / unit).ceil() + 1;

    for (int i = 0; i < count; i++) {
      final x = i * unit;
      // كل وحدة: خط قطري صاعد + خط قطري هابط، يشكّلوا نمط "زجزاج" هندسي
      final path = Path()
        ..moveTo(x, size.height)
        ..lineTo(x + unit / 2, 0)
        ..lineTo(x + unit, size.height);
      canvas.drawPath(path, paint);

      // نقطة صغيرة بأعلى كل قمة كلمسة زخرفية إضافية
      canvas.drawCircle(Offset(x + unit / 2, 2), 1.4, Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(covariant _GeometricPainter oldDelegate) =>
      oldDelegate.color != color;
}
