import 'package:flutter/material.dart';

/// A quiet seascape behind the recommended island.
class IslandHorizon extends CustomPainter {
  IslandHorizon(bool dark)
    : hour = DateTime.now().hour,
      night = dark || DateTime.now().hour < 6 || DateTime.now().hour >= 18;
  final int hour;
  final bool night;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final paint = Paint();
    final sky = night
        ? const Color(0xff26366a)
        : hour >= 15
        ? const Color(0xffae5263)
        : hour < 11
        ? const Color(0xff4daacc)
        : const Color(0xff268888);
    final sea = night ? const Color(0xff154059) : const Color(0xff087172);
    final bounds = Offset.zero & size;
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            sky,
            night ? const Color(0xff996995) : const Color(0xffffcd83),
          ],
        ).createShader(bounds),
    );
    final sun = Offset(w - 48, h * .32);
    for (final r in [49.0, 36.0, 25.0]) {
      canvas.drawCircle(
        sun,
        r,
        paint
          ..color = r == 25
              ? (night ? Colors.white : const Color(0xffffedab))
              : Colors.white.withValues(alpha: .13),
      );
    }
    for (final i in [0, 1]) {
      final y = h * (.56 + i * .10);
      final hills = Path()
        ..moveTo(0, h)
        ..lineTo(0, y);
      for (var x = 0.0; x < w; x += 160) {
        hills.cubicTo(x + 55, y - 85 + i * 24, x + 100, y + 10, x + 160, y);
      }
      canvas.drawPath(
        hills
          ..lineTo(w, h)
          ..close(),
        paint..color = Color.lerp(sky, sea, i * .8)!,
      );
    }
    canvas.drawRect(Rect.fromLTWH(0, h * .68, w, h * .32), paint..color = sea);
    for (var i = 0; i < 18; i++) {
      final x = w - (i * 83) % w;
      canvas.drawLine(
        Offset(x, h * .71 + i % 6 * 8),
        Offset(x + 12 + i % 4 * 7, h * .71 + i % 6 * 8),
        paint
          ..color = Colors.white24
          ..strokeWidth = 2
          ..strokeCap = StrokeCap.round,
      );
    }
    final shade = night ? const Color(0xff142443) : const Color(0xff064842);
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = LinearGradient(
          colors: [
            shade,
            shade.withValues(alpha: .92),
            shade.withValues(alpha: 0),
          ],
          stops: [0, .48, 1],
        ).createShader(bounds),
    );
  }

  @override
  bool shouldRepaint(IslandHorizon oldDelegate) =>
      night != oldDelegate.night || hour != oldDelegate.hour;
}
