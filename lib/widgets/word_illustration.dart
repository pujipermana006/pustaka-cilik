import 'package:flutter/material.dart';

import '../models/phonics_curriculum.dart';

class IslandSceneBanner extends StatelessWidget {
  const IslandSceneBanner({super.key, required this.kind, this.height = 104});

  final IslandKind kind;
  final double height;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: RepaintBoundary(
          child: CustomPaint(
            isComplex: true,
            painter: _IslandScenePainter(kind: kind),
          ),
        ),
      ),
    );
  }
}

class _IslandScenePainter extends CustomPainter {
  const _IslandScenePainter({required this.kind});

  final IslandKind kind;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    switch (kind) {
      case IslandKind.phoneme:
        // Pulau Bunyi Rimba: emerald rainforest, sunny sky, palm & music notes
        canvas.drawRect(
          Offset.zero & size,
          Paint()
            ..shader = const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF6CE0B3), Color(0xFF24B47E)],
            ).createShader(Offset.zero & size),
        );
        // Sunburst circle
        canvas.drawCircle(
          Offset(w * 0.84, h * 0.28),
          24,
          Paint()..color = const Color(0xFFFFE066).withValues(alpha: 0.9),
        );
        // Layered jungle hills
        final hill1 = Path()
          ..moveTo(0, h)
          ..lineTo(0, h * 0.62)
          ..quadraticBezierTo(w * 0.25, h * 0.28, w * 0.56, h * 0.66)
          ..quadraticBezierTo(w * 0.78, h * 0.88, w, h * 0.54)
          ..lineTo(w, h)
          ..close();
        canvas.drawPath(hill1, Paint()..color = const Color(0xFF178E62));
        // Cute rounded trees
        for (final tx in [w * 0.14, w * 0.28, w * 0.72]) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(
                center: Offset(tx, h * 0.76),
                width: 8,
                height: 26,
              ),
              const Radius.circular(4),
            ),
            Paint()..color = const Color(0xFF7D4E2D),
          );
          canvas.drawCircle(
            Offset(tx, h * 0.54),
            18,
            Paint()..color = const Color(0xFF34D399),
          );
          canvas.drawCircle(
            Offset(tx - 6, h * 0.50),
            6,
            Paint()..color = const Color(0xFF8EF0C6),
          );
        }

      case IslandKind.syllable:
        // Pulau Suku Kata Teluk: ocean lagoon, turquoise waves & sailboat
        canvas.drawRect(
          Offset.zero & size,
          Paint()
            ..shader = const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF62C8FF), Color(0xFF228BE6)],
            ).createShader(Offset.zero & size),
        );
        // Fluffy clouds
        canvas.drawCircle(
          Offset(w * 0.20, h * 0.26),
          14,
          Paint()..color = Colors.white.withValues(alpha: 0.65),
        );
        canvas.drawCircle(
          Offset(w * 0.26, h * 0.29),
          11,
          Paint()..color = Colors.white.withValues(alpha: 0.65),
        );
        // Cute sailboat
        final sail = Path()
          ..moveTo(w * 0.72, h * 0.20)
          ..lineTo(w * 0.83, h * 0.60)
          ..lineTo(w * 0.72, h * 0.60)
          ..close();
        canvas.drawPath(sail, Paint()..color = const Color(0xFFFFD147));
        final hull = Path()
          ..moveTo(w * 0.64, h * 0.62)
          ..lineTo(w * 0.87, h * 0.62)
          ..lineTo(w * 0.82, h * 0.76)
          ..lineTo(w * 0.69, h * 0.76)
          ..close();
        canvas.drawPath(hull, Paint()..color = const Color(0xFFFF6B6B));
        // Ocean wave
        final wave = Path()
          ..moveTo(0, h)
          ..lineTo(0, h * 0.72)
          ..quadraticBezierTo(w * 0.25, h * 0.58, w * 0.50, h * 0.72)
          ..quadraticBezierTo(w * 0.75, h * 0.86, w, h * 0.70)
          ..lineTo(w, h)
          ..close();
        canvas.drawPath(wave, Paint()..color = const Color(0xFF1971C2));

      case IslandKind.wordBuilder:
        // Pulau Kata Dermaga: warm golden sunset, wooden dock & cozy hut
        canvas.drawRect(
          Offset.zero & size,
          Paint()
            ..shader = const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFFFB74D), Color(0xFFFF7A59)],
            ).createShader(Offset.zero & size),
        );
        // Golden sunset glow
        canvas.drawCircle(
          Offset(w * 0.22, h * 0.56),
          28,
          Paint()..color = const Color(0xFFFFF3B0).withValues(alpha: 0.85),
        );
        // Warm sandy island shore
        final shore = Path()
          ..moveTo(0, h)
          ..lineTo(0, h * 0.72)
          ..quadraticBezierTo(w * 0.45, h * 0.54, w, h * 0.76)
          ..lineTo(w, h)
          ..close();
        canvas.drawPath(shore, Paint()..color = const Color(0xFFE67E22));
        // Cozy storybook wooden hut roof
        final hutRoof = Path()
          ..moveTo(w * 0.66, h * 0.48)
          ..lineTo(w * 0.78, h * 0.24)
          ..lineTo(w * 0.90, h * 0.48)
          ..close();
        canvas.drawPath(hutRoof, Paint()..color = const Color(0xFF8D4925));
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.70, h * 0.48, w * 0.16, h * 0.28),
            const Radius.circular(6),
          ),
          Paint()..color = const Color(0xFFFFF0D4),
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.755, h * 0.56, w * 0.05, h * 0.20),
            const Radius.circular(4),
          ),
          Paint()..color = const Color(0xFF7D4E2D),
        );
    }
  }

  @override
  bool shouldRepaint(covariant _IslandScenePainter oldDelegate) {
    return oldDelegate.kind != kind;
  }
}

/// The same picture accompanies a word in reading, tracing and memory games.
class WordPictureBadge extends StatelessWidget {
  const WordPictureBadge({super.key, required this.word, this.size = 76});

  final String word;
  final double size;

  static String assetFor(String word) => switch (word.toLowerCase()) {
    'rumah' => 'assets/images/story/smartHome.webp',
    'tarsius' => 'assets/images/story/happy.webp',
    'susu' ||
    'nasi' ||
    'mangga' ||
    'pisang' ||
    'wortel' => 'assets/images/cooking/3d/ing_${word.toLowerCase()}.webp',
    _ => 'assets/images/words/${word.toLowerCase()}.webp',
  };

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: switch (word) {
        'kiri' => Icon(Icons.arrow_back_rounded, size: size * .9),
        'biru' => const DecoratedBox(
          decoration: BoxDecoration(
            color: Color(0xff1672ee),
            shape: BoxShape.circle,
          ),
        ),
        _ => Image.asset(
          assetFor(word),
          fit: BoxFit.contain,
          excludeFromSemantics: true,
        ),
      },
    );
  }
}
