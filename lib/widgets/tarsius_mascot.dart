import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

enum TarsiusMood {
  calm,
  speaking,
  happy,
}

class TarsiusMascot extends StatefulWidget {
  const TarsiusMascot({
    super.key,
    this.size = 92,
    this.mood = TarsiusMood.calm,
    this.semanticLabel,
    this.onTap,
  });

  final double size;
  final TarsiusMood mood;
  final String? semanticLabel;
  final VoidCallback? onTap;

  @override
  State<TarsiusMascot> createState() => _TarsiusMascotState();
}

class _TarsiusMascotState extends State<TarsiusMascot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 750),
    );
    // Play a single gentle greeting hop on mount, then rest at 0fps to save battery.
    _controller.forward(from: 0);
  }

  @override
  void didUpdateWidget(covariant TarsiusMascot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.mood != widget.mood) {
      _playBounce();
    }
  }

  void _playBounce() {
    if (!mounted) return;
    _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final reduce = context.reduceMotion;

    Widget art = RepaintBoundary(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final t = reduce ? 0.0 : _controller.value;
          // Single smooth sine-wave hop (0 -> peak -> 0) that settles cleanly to rest.
          final wave = math.sin(t * math.pi);
          final bob = reduce
              ? 0.0
              : -wave * (widget.mood == TarsiusMood.happy ? 5.5 : 3.0);
          final wiggle = reduce ? 0.0 : math.sin(t * math.pi * 2) * 0.06;
          return Transform.translate(
            offset: Offset(0, bob),
            child: CustomPaint(
              size: Size.square(widget.size),
              painter: _TarsiusPainter(
                mood: widget.mood,
                isDark: isDark,
                earWiggle: wiggle,
              ),
            ),
          );
        },
      ),
    );

    if (widget.onTap != null) {
      art = GestureDetector(
        onTap: () {
          _playBounce();
          widget.onTap!();
        },
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: art,
        ),
      );
    }

    if (widget.semanticLabel == null) {
      return ExcludeSemantics(child: art);
    }
    return Semantics(
      image: true,
      button: widget.onTap != null,
      label: widget.semanticLabel,
      child: art,
    );
  }
}

class _TarsiusPainter extends CustomPainter {
  const _TarsiusPainter({
    required this.mood,
    required this.isDark,
    required this.earWiggle,
  });

  final TarsiusMood mood;
  final bool isDark;
  final double earWiggle;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final furMain = isDark ? const Color(0xFFC59367) : const Color(0xFFB87F4F);
    final furBelly = isDark ? const Color(0xFFF2DEC6) : const Color(0xFFFFEED9);
    final earInner = const Color(0xFFFFA08C);
    final cheekBlush = const Color(0xFFFF8A8A).withValues(alpha: 0.45);
    final outline = const Color(0xFF3E2918);
    final scarfColor = const Color(0xFFFFC226);
    final leafFill = const Color(0xFF29C486);
    final eyeAmber = const Color(0xFFFFB703);

    final stroke = Paint()
      ..color = outline
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.032
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Soft ground shadow
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.50, h * 0.93),
        width: w * 0.52,
        height: h * 0.09,
      ),
      Paint()..color = outline.withValues(alpha: 0.14),
    );

    // Cute small chubby body
    final bodyRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(w * 0.50, h * 0.78),
        width: w * 0.46,
        height: h * 0.30,
      ),
      Radius.circular(w * 0.20),
    );
    canvas.drawRRect(bodyRect, Paint()..color = furMain);
    canvas.drawRRect(bodyRect, stroke);

    // Belly patch
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.50, h * 0.81),
        width: w * 0.26,
        height: h * 0.18,
      ),
      Paint()..color = furBelly,
    );

    // Explorer yellow neckerchief
    final scarf = Path()
      ..moveTo(w * 0.31, h * 0.67)
      ..quadraticBezierTo(w * 0.50, h * 0.78, w * 0.69, h * 0.67)
      ..quadraticBezierTo(w * 0.50, h * 0.73, w * 0.31, h * 0.67)
      ..close();
    canvas.drawPath(scarf, Paint()..color = scarfColor);
    canvas.drawPath(scarf, stroke);

    // Cute ears with gentle wiggle
    canvas.save();
    canvas.translate(w * 0.20, h * 0.33);
    canvas.rotate(-0.18 + earWiggle);
    final leftEar = Rect.fromCenter(
      center: Offset.zero,
      width: w * 0.28,
      height: h * 0.33,
    );
    canvas.drawOval(leftEar, Paint()..color = furMain);
    canvas.drawOval(leftEar, stroke);
    canvas.drawOval(leftEar.deflate(w * 0.055), Paint()..color = earInner);
    canvas.restore();

    canvas.save();
    canvas.translate(w * 0.80, h * 0.33);
    canvas.rotate(0.18 - earWiggle);
    final rightEar = Rect.fromCenter(
      center: Offset.zero,
      width: w * 0.28,
      height: h * 0.33,
    );
    canvas.drawOval(rightEar, Paint()..color = furMain);
    canvas.drawOval(rightEar, stroke);
    canvas.drawOval(rightEar.deflate(w * 0.055), Paint()..color = earInner);
    canvas.restore();

    // Tropical Nusantara leaf sprout on top of head
    final leafPath = Path()
      ..moveTo(w * 0.56, h * 0.17)
      ..quadraticBezierTo(w * 0.70, h * 0.02, w * 0.85, h * 0.10)
      ..quadraticBezierTo(w * 0.76, h * 0.25, w * 0.56, h * 0.17)
      ..close();
    canvas.drawPath(leafPath, Paint()..color = leafFill);
    canvas.drawPath(leafPath, stroke);
    canvas.drawLine(
      Offset(w * 0.58, h * 0.16),
      Offset(w * 0.78, h * 0.12),
      stroke,
    );

    // Big adorable rounded head
    final headRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(w * 0.50, h * 0.44),
        width: w * 0.68,
        height: h * 0.56,
      ),
      Radius.circular(w * 0.30),
    );
    canvas.drawRRect(headRect, Paint()..color = furMain);
    canvas.drawRRect(headRect, stroke);

    // Cream face mask
    final maskPaint = Paint()..color = furBelly;
    canvas.drawOval(
      Rect.fromCircle(center: Offset(w * 0.36, h * 0.43), radius: w * 0.165),
      maskPaint,
    );
    canvas.drawOval(
      Rect.fromCircle(center: Offset(w * 0.64, h * 0.43), radius: w * 0.165),
      maskPaint,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.50, h * 0.55),
        width: w * 0.34,
        height: h * 0.20,
      ),
      maskPaint,
    );

    // Rosy cheeks
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.25, h * 0.54),
        width: w * 0.11,
        height: h * 0.065,
      ),
      Paint()..color = cheekBlush,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.75, h * 0.54),
        width: w * 0.11,
        height: h * 0.065,
      ),
      Paint()..color = cheekBlush,
    );

    // Signature glossy big tarsier eyes
    for (final cx in [w * 0.36, w * 0.64]) {
      final cy = h * 0.42;
      canvas.drawCircle(Offset(cx, cy), w * 0.122, Paint()..color = eyeAmber);
      canvas.drawCircle(Offset(cx, cy), w * 0.122, stroke);
      canvas.drawCircle(Offset(cx, cy), w * 0.075, Paint()..color = outline);
      // Sparkle highlights
      canvas.drawCircle(
        Offset(cx - w * 0.032, cy - h * 0.030),
        w * 0.032,
        Paint()..color = Colors.white,
      );
      canvas.drawCircle(
        Offset(cx + w * 0.028, cy + h * 0.025),
        w * 0.015,
        Paint()..color = Colors.white,
      );
    }

    // Little pink-brown button nose
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.50, h * 0.52),
        width: w * 0.085,
        height: h * 0.055,
      ),
      Paint()..color = outline,
    );

    // Expressive mouth
    if (mood == TarsiusMood.speaking) {
      final openMouth = Rect.fromCenter(
        center: Offset(w * 0.50, h * 0.60),
        width: w * 0.12,
        height: h * 0.09,
      );
      canvas.drawOval(openMouth, Paint()..color = const Color(0xFFFF7A7A));
      canvas.drawOval(openMouth, stroke);
    } else if (mood == TarsiusMood.happy) {
      final happyMouth = Path()
        ..moveTo(w * 0.41, h * 0.57)
        ..quadraticBezierTo(w * 0.50, h * 0.68, w * 0.59, h * 0.57)
        ..close();
      canvas.drawPath(happyMouth, Paint()..color = const Color(0xFFFF7A7A));
      canvas.drawPath(happyMouth, stroke);
    } else {
      final smile = Path()
        ..moveTo(w * 0.43, h * 0.58)
        ..quadraticBezierTo(w * 0.50, h * 0.635, w * 0.57, h * 0.58);
      canvas.drawPath(smile, stroke);
    }
  }

  @override
  bool shouldRepaint(covariant _TarsiusPainter oldDelegate) {
    return oldDelegate.mood != mood ||
        oldDelegate.isDark != isDark ||
        oldDelegate.earWiggle != earWiggle;
  }
}

class TropicalWorldBackdrop extends StatelessWidget {
  const TropicalWorldBackdrop({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Stack(
      children: [
        Positioned.fill(
          child: RepaintBoundary(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      palette.skyTop,
                      palette.skyBottom,
                      palette.paperBackground,
                    ],
                    stops: const [0.0, 0.35, 1.0],
                  ),
                ),
                child: CustomPaint(
                  isComplex: true,
                  painter: _WorldSceneryPainter(isDark: isDark),
                ),
              ),
            ),
          ),
        ),
        child,
      ],
    );
  }
}

class _WorldSceneryPainter extends CustomPainter {
  const _WorldSceneryPainter({required this.isDark});

  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    if (isDark) {
      // Soft glowing crescent moon & tiny starry sky
      final moonPaint = Paint()..color = const Color(0xFFFFE58F);
      canvas.drawCircle(Offset(w * 0.88, 76), 26, moonPaint);
      canvas.drawCircle(
        Offset(w * 0.88 + 10, 70),
        22,
        Paint()..color = const Color(0xFF0E1B2E),
      );
      final starPaint = Paint()
        ..color = const Color(0xFFFFF4C2).withValues(alpha: 0.55);
      final stars = [
        Offset(w * 0.12, 62),
        Offset(w * 0.28, 96),
        Offset(w * 0.45, 52),
        Offset(w * 0.67, 88),
        Offset(w * 0.78, 44),
        Offset(w * 0.18, 155),
        Offset(w * 0.92, 160),
      ];
      for (var i = 0; i < stars.length; i++) {
        canvas.drawCircle(stars[i], i.isEven ? 3.2 : 2.1, starPaint);
      }
    } else {
      // Warm cheerful sun glow + fluffy storybook clouds
      canvas.drawCircle(
        Offset(w * 0.88, 68),
        46,
        Paint()..color = const Color(0xFFFFE47A).withValues(alpha: 0.45),
      );
      canvas.drawCircle(
        Offset(w * 0.88, 68),
        28,
        Paint()..color = const Color(0xFFFFD147),
      );

      _drawCloud(canvas, Offset(w * 0.16, 78), 1.0);
      _drawCloud(canvas, Offset(w * 0.62, 58), 0.78);
    }

    // Soft layered tropical hills along the bottom
    final backHill = Path()
      ..moveTo(0, h)
      ..lineTo(0, h - 110)
      ..quadraticBezierTo(w * 0.28, h - 180, w * 0.58, h - 105)
      ..quadraticBezierTo(w * 0.82, h - 55, w, h - 125)
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(
      backHill,
      Paint()
        ..color = isDark
            ? const Color(0xFF1A3A3A).withValues(alpha: 0.55)
            : const Color(0xFFA7E9C4).withValues(alpha: 0.42),
    );

    final frontHill = Path()
      ..moveTo(0, h)
      ..lineTo(0, h - 60)
      ..quadraticBezierTo(w * 0.35, h - 125, w * 0.72, h - 55)
      ..quadraticBezierTo(w * 0.88, h - 25, w, h - 68)
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(
      frontHill,
      Paint()
        ..color = isDark
            ? const Color(0xFF142E30).withValues(alpha: 0.75)
            : const Color(0xFF7ADBA5).withValues(alpha: 0.38),
    );
  }

  void _drawCloud(Canvas canvas, Offset center, double scale) {
    final paint = Paint()..color = Colors.white.withValues(alpha: 0.78);
    canvas.drawCircle(center, 22 * scale, paint);
    canvas.drawCircle(center + Offset(-22 * scale, 6 * scale), 16 * scale, paint);
    canvas.drawCircle(center + Offset(24 * scale, 6 * scale), 17 * scale, paint);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: center + Offset(1 * scale, 12 * scale),
          width: 64 * scale,
          height: 22 * scale,
        ),
        Radius.circular(12 * scale),
      ),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _WorldSceneryPainter oldDelegate) {
    return oldDelegate.isDark != isDark;
  }
}

class LeafTrailDivider extends StatelessWidget {
  const LeafTrailDivider({super.key, this.label});

  final String? label;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Row(
      children: [
        Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: palette.junglePrimary.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(10),
          ),
          child: ExcludeSemantics(
            child: Icon(
              Icons.eco_rounded,
              size: 18,
              color: palette.junglePrimary,
            ),
          ),
        ),
        const SizedBox(width: 10),
        if (label != null) ...[
          Flexible(
            child: Text(
              label!,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: palette.inkPrimary,
                  ),
            ),
          ),
          const SizedBox(width: 12),
        ],
        Expanded(
          child: Container(
            height: 2,
            decoration: BoxDecoration(
              color: palette.controlBorder,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
      ],
    );
  }
}
