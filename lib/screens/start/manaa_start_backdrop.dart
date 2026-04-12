import 'package:flutter/material.dart';

/// خلفية بيضاء مع تموج زهري/أزرق خفيف جداً (نفس ألوان العلامة في التطبيق).
class ManaaStartBackdrop extends StatelessWidget {
  const ManaaStartBackdrop({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const ColoredBox(color: Colors.white),
        CustomPaint(
          painter: SubtleBrandWavesPainter(),
          child: const SizedBox.expand(),
        ),
        child,
      ],
    );
  }
}

class SubtleBrandWavesPainter extends CustomPainter {
  static const _pink = Color(0xFFF4B5B7);
  static const _blue = Color(0xFF93B8D6);

  @override
  void paint(Canvas canvas, Size size) {
    void softBlob(Offset center, double radius, Color color, double peakAlpha) {
      final paint = Paint()
        ..shader = RadialGradient(
          colors: [
            color.withValues(alpha: peakAlpha),
            color.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: center, radius: radius));
      canvas.drawCircle(center, radius, paint);
    }

    softBlob(
      Offset(size.width * 0.9, size.height * 0.05),
      size.width * 0.58,
      _pink,
      0.11,
    );
    softBlob(
      Offset(size.width * 0.05, size.height * 0.32),
      size.width * 0.52,
      _blue,
      0.09,
    );
    softBlob(
      Offset(size.width * 0.82, size.height * 0.55),
      size.width * 0.48,
      _blue,
      0.07,
    );
    softBlob(
      Offset(size.width * 0.12, size.height * 0.78),
      size.width * 0.44,
      _pink,
      0.08,
    );
    softBlob(
      Offset(size.width * 0.55, size.height * 0.92),
      size.width * 0.5,
      _blue,
      0.06,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
