import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

enum TarsiusMood { calm, speaking, happy, curious, thinking }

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
  }

  bool? _reduce;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final initial = _reduce == null;
    _reduce = context.reduceMotion;
    if (_reduce!) {
      _controller.stop();
    } else if (initial) {
      _playBounce();
    }
  }

  @override
  void didUpdateWidget(covariant TarsiusMascot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.mood != widget.mood) {
      _playBounce();
    }
  }

  void _playBounce() {
    if (!mounted || _reduce == true) return;
    _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduce = context.reduceMotion;

    final curious = widget.mood == TarsiusMood.curious;
    final thinking = widget.mood == TarsiusMood.thinking;
    final pose = curious
        ? TarsiusMood.speaking
        : thinking
        ? TarsiusMood.calm
        : widget.mood;
    Widget art = RepaintBoundary(
      child: AnimatedBuilder(
        animation: _controller,
        child: Image.asset(
          'assets/images/story/${pose.name}.webp',
          width: widget.size,
          height: widget.size,
          fit: BoxFit.contain,
          gaplessPlayback: true,
        ),
        builder: (context, child) {
          final t = reduce ? 0.0 : _controller.value;
          // Single smooth sine-wave hop (0 -> peak -> 0) that settles cleanly to rest.
          final wave = math.sin(t * math.pi);
          final bob = reduce
              ? 0.0
              : -wave * (widget.mood == TarsiusMood.happy ? 5.5 : 3.0);
          return Transform.translate(offset: Offset(0, bob), child: child);
        },
      ),
    );

    if (curious || thinking) {
      art = Stack(
        clipBehavior: Clip.none,
        children: [
          Transform.rotate(angle: curious ? 0.10 : -0.10, child: art),
          Positioned(
            top: -3,
            right: -2,
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: context.palette.mangoAccent,
              ),
              child: Padding(
                padding: const EdgeInsets.all(3),
                child: Icon(
                  curious
                      ? Icons.question_mark_rounded
                      : Icons.lightbulb_rounded,
                  color: context.palette.onMangoAccent,
                  size: widget.size * .24,
                ),
              ),
            ),
          ),
        ],
      );
    }
    if (widget.onTap != null) {
      art = GestureDetector(
        onTap: () {
          _playBounce();
          widget.onTap!();
        },
        child: MouseRegion(cursor: SystemMouseCursors.click, child: art),
      );
    }

    if (widget.semanticLabel == null && widget.onTap == null) {
      return ExcludeSemantics(child: art);
    }
    return Semantics(
      image: true,
      button: widget.onTap != null,
      label: widget.semanticLabel ?? 'Dengarkan Tarsius',
      child: art,
    );
  }
}

class TropicalWorldBackdrop extends StatelessWidget {
  const TropicalWorldBackdrop({super.key, required this.child});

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
                    stops: const [0.0, 0.58, 1.0],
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
        Offset(w * 0.88, 136),
        46,
        Paint()..color = const Color(0xFFFFE47A).withValues(alpha: 0.45),
      );
      canvas.drawCircle(
        Offset(w * 0.88, 136),
        28,
        Paint()..color = const Color(0xFFFFD147),
      );

      _drawCloud(canvas, Offset(w * 0.13, 144), 1.0);
      _drawCloud(canvas, Offset(w * 0.60, 88), 0.78);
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
            : const Color(0xFFB7DCA0).withValues(alpha: 0.42),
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
            : const Color(0xFF76BE99).withValues(alpha: 0.38),
    );
  }

  void _drawCloud(Canvas canvas, Offset center, double scale) {
    final paint = Paint()..color = Colors.white.withValues(alpha: 0.78);
    canvas.drawCircle(center, 22 * scale, paint);
    canvas.drawCircle(
      center + Offset(-22 * scale, 6 * scale),
      16 * scale,
      paint,
    );
    canvas.drawCircle(
      center + Offset(24 * scale, 6 * scale),
      17 * scale,
      paint,
    );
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
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(color: palette.inkPrimary),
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
