import 'package:flutter/material.dart';

import '../models/phonics_curriculum.dart';

class IslandSceneBanner extends StatelessWidget {
  const IslandSceneBanner({
    super.key,
    required this.kind,
    this.height = 104,
  });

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

class WordPictureBadge extends StatelessWidget {
  const WordPictureBadge({
    super.key,
    required this.itemId,
    this.size = 76,
  });

  final String itemId;
  final double size;

  @override
  Widget build(BuildContext context) {
    final spec = _resolveSpec(itemId);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: spec.bg,
        borderRadius: BorderRadius.circular(size * 0.28),
        border: Border.all(
          color: spec.accent.withValues(alpha: 0.45),
          width: 3,
        ),
        boxShadow: [
          BoxShadow(
            color: spec.accent.withValues(alpha: 0.22),
            offset: const Offset(0, 5),
            blurRadius: 0,
          ),
        ],
      ),
      child: Icon(
        spec.icon,
        size: size * 0.54,
        color: spec.accent,
      ),
    );
  }

  _PictureSpec _resolveSpec(String id) {
    switch (id) {
      case 'vokal_a':
        return const _PictureSpec(
            Icons.cruelty_free_rounded, Color(0xFFFFECE6), Color(0xFFE85D04));
      case 'vokal_i':
        return const _PictureSpec(
            Icons.set_meal_rounded, Color(0xFFE3F5FF), Color(0xFF1982C4));
      case 'vokal_u':
        return const _PictureSpec(
            Icons.water_rounded, Color(0xFFE0F7FA), Color(0xFF0096C7));
      case 'vokal_e':
        return const _PictureSpec(
            Icons.flutter_dash_rounded, Color(0xFFFFF4D6), Color(0xFFD97706));
      case 'vokal_o':
        return const _PictureSpec(
            Icons.waves_rounded, Color(0xFFE3F2FD), Color(0xFF1D4ED8));
      case 'konsonan_b':
      case 'kata_bola':
        return const _PictureSpec(
            Icons.sports_soccer_rounded, Color(0xFFE8F5E9), Color(0xFF1E8E3E));
      case 'konsonan_m':
        return const _PictureSpec(
            Icons.spa_rounded, Color(0xFFFFF3CD), Color(0xFFD97706));
      case 'konsonan_p':
      case 'suku_po':
        return const _PictureSpec(
            Icons.park_rounded, Color(0xFFE6F9EF), Color(0xFF15803D));
      case 'konsonan_d':
        return const _PictureSpec(
            Icons.eco_rounded, Color(0xFFE6F9EF), Color(0xFF16A34A));
      case 'konsonan_k':
      case 'kata_kuda':
      case 'suku_ku':
        return const _PictureSpec(
            Icons.pets_rounded, Color(0xFFFFEFE0), Color(0xFFC2410C));
      case 'konsonan_l':
        return const _PictureSpec(
            Icons.sailing_rounded, Color(0xFFE0F2FE), Color(0xFF0284C7));
      case 'konsonan_n':
      case 'kata_nasi':
        return const _PictureSpec(
            Icons.rice_bowl_rounded, Color(0xFFFFF7D6), Color(0xFFB45309));
      case 'konsonan_s':
        return const _PictureSpec(
            Icons.bug_report_rounded, Color(0xFFFFE4E6), Color(0xFFE11D48));
      case 'konsonan_t':
        return const _PictureSpec(
            Icons.forest_rounded, Color(0xFFE6F9EF), Color(0xFF0F766E));
      case 'kata_buku':
      case 'suku_bu':
        return const _PictureSpec(
            Icons.menu_book_rounded, Color(0xFFEDE9FE), Color(0xFF6D28D9));
      case 'kata_baju':
        return const _PictureSpec(
            Icons.checkroom_rounded, Color(0xFFFFE4EC), Color(0xFFDB2777));
      case 'kata_meja':
        return const _PictureSpec(
            Icons.table_restaurant_rounded, Color(0xFFFFEDD5), Color(0xFFB45309));
      case 'kata_mata':
      case 'suku_ma':
        return const _PictureSpec(
            Icons.visibility_rounded, Color(0xFFE0F2FE), Color(0xFF0369A1));
      case 'kata_kaki':
      case 'suku_ka':
        return const _PictureSpec(
            Icons.directions_walk_rounded, Color(0xFFE6F9EF), Color(0xFF15803D));
      case 'kata_susu':
      case 'suku_su':
      case 'suku_mi':
        return const _PictureSpec(
            Icons.local_cafe_rounded, Color(0xFFF3E8FF), Color(0xFF7E22CE));
      case 'kata_sapi':
      case 'suku_sa':
        return const _PictureSpec(
            Icons.agriculture_rounded, Color(0xFFFFEDD5), Color(0xFFEA580C));
      case 'kata_padi':
      case 'suku_pa':
        return const _PictureSpec(
            Icons.grass_rounded, Color(0xFFFEF9C3), Color(0xFFA16207));
      case 'kata_batu':
      case 'suku_ba':
        return const _PictureSpec(
            Icons.landscape_rounded, Color(0xFFF1F5F9), Color(0xFF475569));
      default:
        return const _PictureSpec(
            Icons.auto_stories_rounded, Color(0xFFFFF3CD), Color(0xFFD97706));
    }
  }
}

class _PictureSpec {
  const _PictureSpec(this.icon, this.bg, this.accent);

  final IconData icon;
  final Color bg;
  final Color accent;
}
