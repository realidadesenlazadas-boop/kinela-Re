import 'package:flutter/material.dart';
import 'dart:math' as math;

class TrianglesBackground extends StatelessWidget {
  final Color color;
  final double opacity;
  final double scale;

  const TrianglesBackground({
    super.key,
    required this.color,
    this.opacity = 0.08,
    this.scale = 1.0,
  });

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: CustomPaint(
        painter: _TrianglesPainter(color.withValues(alpha: opacity)),
        isComplex: false,
        willChange: false,
        child: const SizedBox.expand(),
      ),
    );
  }
}

class _TrianglesPainter extends CustomPainter {
  final Color stroke;
  const _TrianglesPainter(this.stroke);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = stroke
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.6;

    // Triángulos isósceles en una malla
    const double step = 42; // separación
    final double h = step * math.sqrt(3) / 2; // altura del triángulo

    for (double y = -h; y <= size.height + h; y += h) {
      // Desfase para filas alternadas
      final double offsetX = ((y / h).floor().isEven) ? 0 : step / 2;
      for (double x = -step; x <= size.width + step; x += step) {
        final double cx = x + offsetX;
        final p1 = Offset(cx, y);
        final p2 = Offset(cx + step / 2, y + h);
        final p3 = Offset(cx - step / 2, y + h);

        final path = Path()
          ..moveTo(p1.dx, p1.dy)
          ..lineTo(p2.dx, p2.dy)
          ..lineTo(p3.dx, p3.dy)
          ..close();

        canvas.drawPath(path, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _TrianglesPainter oldDelegate) => false;
}
