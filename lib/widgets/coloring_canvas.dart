import 'package:flutter/material.dart';

import '../models/coloring_pages.dart';

const Color _inkLine = Color(0xFF3A2718);
const Color _paper = Color(0xFFFFFFFF);

/// Kanvas mewarnai 4:3. Bila [onRegionTap] diisi, setiap bagian gambar bisa
/// diketuk; bila null, kanvas hanya tampilan (misalnya untuk thumbnail).
class ColoringCanvas extends StatelessWidget {
  const ColoringCanvas({
    super.key,
    required this.page,
    required this.fills,
    this.onRegionTap,
    this.lineWidth = 2.6,
  });

  final ColoringPage page;
  final Map<String, Color> fills;
  final ValueChanged<ColoringRegion>? onRegionTap;
  final double lineWidth;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: kColoringCanvasWidth / kColoringCanvasHeight,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final scale = constraints.maxWidth / kColoringCanvasWidth;
          final paint = RepaintBoundary(
            child: CustomPaint(
              isComplex: true,
              size: Size(constraints.maxWidth, constraints.maxHeight),
              painter: ColoringPainter(
                page: page,
                fills: fills,
                lineWidth: lineWidth,
              ),
            ),
          );
          if (onRegionTap == null) return paint;
          return MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapUp: (details) {
                final region = page.hitTest(details.localPosition / scale);
                if (region != null) onRegionTap!(region);
              },
              child: paint,
            ),
          );
        },
      ),
    );
  }
}

class ColoringPainter extends CustomPainter {
  ColoringPainter({
    required this.page,
    required this.fills,
    this.lineWidth = 2.6,
  });

  final ColoringPage page;
  final Map<String, Color> fills;
  final double lineWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / kColoringCanvasWidth;
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.scale(scale);

    final outline = Paint()
      ..color = _inkLine
      ..style = PaintingStyle.stroke
      ..strokeWidth = lineWidth
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;

    for (final region in page.regions) {
      canvas.drawPath(
        region.path,
        Paint()..color = fills[region.id] ?? _paper,
      );
      canvas.drawPath(region.path, outline);
    }

    canvas.drawPath(
      page.details,
      Paint()
        ..color = _inkLine
        ..style = PaintingStyle.stroke
        ..strokeWidth = lineWidth * 0.8
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    if (page.badgeText != null && page.badgeCenter != null) {
      final tp = TextPainter(
        text: TextSpan(
          text: page.badgeText,
          style: const TextStyle(
            color: _inkLine,
            fontSize: 17,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.0,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(
        canvas,
        Offset(
          page.badgeCenter!.dx - tp.width / 2,
          page.badgeCenter!.dy - tp.height / 2,
        ),
      );
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant ColoringPainter oldDelegate) =>
      oldDelegate.page != page ||
      oldDelegate.fills != fills ||
      oldDelegate.lineWidth != lineWidth;
}
