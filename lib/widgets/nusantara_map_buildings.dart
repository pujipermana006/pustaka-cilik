import 'package:flutter/material.dart';

enum MapBuildingKind {
  soundTreehouse,
  syllableLighthouse,
  wordLibraryHut,
  alphabetStudio,
  hijaiyahDome,
  stemWorkshop,
  numberGarden,
  coloringStudio,
  memoryHouse,
  cookingKitchen,
  smartHome,
  codingLab,
}

class MapBuildingArt extends StatelessWidget {
  const MapBuildingArt({
    super.key,
    required this.kind,
    this.size = 104,
  });

  final MapBuildingKind kind;
  final double size;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: CustomPaint(
        isComplex: true,
        size: Size(size * 1.12, size),
        painter: _MapBuildingPainter(kind: kind),
      ),
    );
  }
}

class _MapBuildingPainter extends CustomPainter {
  const _MapBuildingPainter({required this.kind});

  final MapBuildingKind kind;

  Paint _stroke(double w) => Paint()
    ..color = const Color(0xFF3A2718)
    ..style = PaintingStyle.stroke
    ..strokeWidth = w
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Soft island grass / sand mound beneath every building
    final moundColor = switch (kind) {
      MapBuildingKind.syllableLighthouse => const Color(0xFF7DD3FC),
      MapBuildingKind.hijaiyahDome => const Color(0xFFC4B5FD),
      MapBuildingKind.stemWorkshop => const Color(0xFFFED7AA),
      MapBuildingKind.coloringStudio => const Color(0xFFFBCFE8),
      MapBuildingKind.memoryHouse => const Color(0xFFBAE6FD),
      MapBuildingKind.cookingKitchen => const Color(0xFFFED7AA),
      MapBuildingKind.smartHome => const Color(0xFFFEF08A),
      MapBuildingKind.codingLab => const Color(0xFFDDD6FE),
      _ => const Color(0xFF6EE7B7),
    };
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.50, h * 0.87),
        width: w * 0.88,
        height: h * 0.22,
      ),
      Paint()..color = moundColor,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.50, h * 0.87),
        width: w * 0.88,
        height: h * 0.22,
      ),
      _stroke(2.2),
    );

    switch (kind) {
      case MapBuildingKind.soundTreehouse:
        _drawSoundTreehouse(canvas, w, h);
      case MapBuildingKind.syllableLighthouse:
        _drawSyllableLighthouse(canvas, w, h);
      case MapBuildingKind.wordLibraryHut:
        _drawWordLibraryHut(canvas, w, h);
      case MapBuildingKind.alphabetStudio:
        _drawAlphabetStudio(canvas, w, h);
      case MapBuildingKind.hijaiyahDome:
        _drawHijaiyahDome(canvas, w, h);
      case MapBuildingKind.stemWorkshop:
        _drawStemWorkshop(canvas, w, h);
      case MapBuildingKind.numberGarden:
        _drawNumberGarden(canvas, w, h);
      case MapBuildingKind.coloringStudio:
        _drawColoringStudio(canvas, w, h);
      case MapBuildingKind.memoryHouse:
        _drawMemoryHouse(canvas, w, h);
      case MapBuildingKind.cookingKitchen:
        _drawCookingKitchen(canvas, w, h);
      case MapBuildingKind.smartHome:
        _drawSmartHome(canvas, w, h);
      case MapBuildingKind.codingLab:
        _drawCodingLab(canvas, w, h);
    }
  }

  void _drawColoringStudio(Canvas canvas, double w, double h) {
    final s = _stroke(2.6);
    // Kaki kuda-kuda lukis
    canvas.drawLine(Offset(w * 0.34, h * 0.86), Offset(w * 0.44, h * 0.30), s);
    canvas.drawLine(Offset(w * 0.66, h * 0.86), Offset(w * 0.56, h * 0.30), s);
    canvas.drawLine(Offset(w * 0.50, h * 0.84), Offset(w * 0.50, h * 0.30), s);

    // Kanvas putih dengan pelangi & matahari kecil
    final board = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.24, h * 0.14, w * 0.52, h * 0.44),
      const Radius.circular(8),
    );
    canvas.drawRRect(board, Paint()..color = Colors.white);
    canvas.save();
    canvas.clipRRect(board);
    const bands = [Color(0xFFFF6B6B), Color(0xFFFFC226), Color(0xFF24B47E)];
    for (var i = 0; i < bands.length; i++) {
      canvas.drawCircle(
        Offset(w * 0.50, h * 0.62),
        w * (0.26 - i * 0.05),
        Paint()
          ..color = bands[i]
          ..style = PaintingStyle.stroke
          ..strokeWidth = w * 0.05,
      );
    }
    canvas.drawCircle(
      Offset(w * 0.66, h * 0.24),
      w * 0.045,
      Paint()..color = const Color(0xFFFFC226),
    );
    canvas.restore();
    canvas.drawRRect(board, s);

    // Palet cat kayu
    final palette = Path()
      ..addOval(Rect.fromCenter(
        center: Offset(w * 0.74, h * 0.74),
        width: w * 0.34,
        height: h * 0.20,
      ));
    canvas.drawPath(palette, Paint()..color = const Color(0xFFE8B57A));
    canvas.drawPath(palette, s);
    const dots = [
      Color(0xFF2EA3F2),
      Color(0xFFFF6B6B),
      Color(0xFFFFE066),
      Color(0xFF8B6CF6),
    ];
    for (var i = 0; i < dots.length; i++) {
      canvas.drawCircle(
        Offset(w * (0.64 + i * 0.06), h * (0.72 + (i.isEven ? 0 : 0.04))),
        w * 0.022,
        Paint()..color = dots[i],
      );
    }

    // Kuas
    canvas.drawLine(
      Offset(w * 0.16, h * 0.86),
      Offset(w * 0.28, h * 0.64),
      _stroke(4)..color = const Color(0xFF8D5524),
    );
    canvas.drawCircle(
      Offset(w * 0.29, h * 0.62),
      w * 0.03,
      Paint()..color = const Color(0xFFFF6B6B),
    );
  }

  void _drawSoundTreehouse(Canvas canvas, double w, double h) {
    final s = _stroke(2.6);
    // Sturdy tree trunk
    final trunk = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.42, h * 0.54, w * 0.16, h * 0.34),
      const Radius.circular(8),
    );
    canvas.drawRRect(trunk, Paint()..color = const Color(0xFF8D5524));
    canvas.drawRRect(trunk, s);

    // Big leafy canopy
    final leafMain = Paint()..color = const Color(0xFF24B47E);
    canvas.drawCircle(Offset(w * 0.32, h * 0.34), w * 0.20, leafMain);
    canvas.drawCircle(Offset(w * 0.68, h * 0.34), w * 0.20, leafMain);
    canvas.drawCircle(Offset(w * 0.50, h * 0.24), w * 0.23, leafMain);
    canvas.drawCircle(Offset(w * 0.50, h * 0.24), w * 0.23, s);

    // Cozy wooden cabin nestled in canopy
    final cabin = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.30, h * 0.38, w * 0.40, h * 0.28),
      const Radius.circular(10),
    );
    canvas.drawRRect(cabin, Paint()..color = const Color(0xFFFFD166));
    canvas.drawRRect(cabin, s);

    // Cabin roof
    final roof = Path()
      ..moveTo(w * 0.24, h * 0.40)
      ..lineTo(w * 0.50, h * 0.24)
      ..lineTo(w * 0.76, h * 0.40)
      ..close();
    canvas.drawPath(roof, Paint()..color = const Color(0xFFFF6B6B));
    canvas.drawPath(roof, s);

    // Round window
    canvas.drawCircle(
      Offset(w * 0.50, h * 0.52),
      w * 0.08,
      Paint()..color = const Color(0xFFC9EEFF),
    );
    canvas.drawCircle(Offset(w * 0.50, h * 0.52), w * 0.08, s);
  }

  void _drawSyllableLighthouse(Canvas canvas, double w, double h) {
    final s = _stroke(2.6);
    // Lighthouse tower
    final tower = Path()
      ..moveTo(w * 0.36, h * 0.84)
      ..lineTo(w * 0.41, h * 0.28)
      ..lineTo(w * 0.59, h * 0.28)
      ..lineTo(w * 0.64, h * 0.84)
      ..close();
    canvas.drawPath(tower, Paint()..color = const Color(0xFFFFF8EA));
    canvas.drawPath(tower, s);

    // Blue & coral nautical stripes
    canvas.drawRect(
      Rect.fromLTWH(w * 0.39, h * 0.44, w * 0.22, h * 0.12),
      Paint()..color = const Color(0xFF2EA3F2),
    );
    canvas.drawRect(
      Rect.fromLTWH(w * 0.37, h * 0.64, w * 0.26, h * 0.12),
      Paint()..color = const Color(0xFFFF6B6B),
    );
    canvas.drawPath(tower, s);

    // Lantern glass top
    final lantern = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.40, h * 0.18, w * 0.20, h * 0.12),
      const Radius.circular(6),
    );
    canvas.drawRRect(lantern, Paint()..color = const Color(0xFFFFE066));
    canvas.drawRRect(lantern, s);

    // Cone roof
    final roof = Path()
      ..moveTo(w * 0.36, h * 0.19)
      ..lineTo(w * 0.50, h * 0.07)
      ..lineTo(w * 0.64, h * 0.19)
      ..close();
    canvas.drawPath(roof, Paint()..color = const Color(0xFF2EA3F2));
    canvas.drawPath(roof, s);

    // Mini boat next to lighthouse
    final boat = Path()
      ..moveTo(w * 0.68, h * 0.78)
      ..lineTo(w * 0.88, h * 0.78)
      ..lineTo(w * 0.84, h * 0.86)
      ..lineTo(w * 0.72, h * 0.86)
      ..close();
    canvas.drawPath(boat, Paint()..color = const Color(0xFFFFC226));
    canvas.drawPath(boat, s);
  }

  void _drawWordLibraryHut(Canvas canvas, double w, double h) {
    final s = _stroke(2.6);
    // Warm wooden house body
    final body = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.22, h * 0.44, w * 0.56, h * 0.40),
      const Radius.circular(12),
    );
    canvas.drawRRect(body, Paint()..color = const Color(0xFFFFE4B5));
    canvas.drawRRect(body, s);

    // Nusantara Joglo-inspired curved terracotta roof
    final roof = Path()
      ..moveTo(w * 0.12, h * 0.48)
      ..quadraticBezierTo(w * 0.30, h * 0.34, w * 0.50, h * 0.14)
      ..quadraticBezierTo(w * 0.70, h * 0.34, w * 0.88, h * 0.48)
      ..close();
    canvas.drawPath(roof, Paint()..color = const Color(0xFFFF7A59));
    canvas.drawPath(roof, s);

    // Wooden door
    final door = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.42, h * 0.58, w * 0.16, h * 0.26),
      const Radius.circular(8),
    );
    canvas.drawRRect(door, Paint()..color = const Color(0xFF8D5524));
    canvas.drawRRect(door, s);

    // Open book crest above door
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.38, h * 0.34, w * 0.24, h * 0.12),
        const Radius.circular(4),
      ),
      Paint()..color = Colors.white,
    );
    canvas.drawLine(Offset(w * 0.50, h * 0.34), Offset(w * 0.50, h * 0.46), s);
  }

  void _drawAlphabetStudio(Canvas canvas, double w, double h) {
    final s = _stroke(2.6);
    // Bright blue art pavilion
    final walls = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.20, h * 0.42, w * 0.60, h * 0.42),
      const Radius.circular(14),
    );
    canvas.drawRRect(walls, Paint()..color = const Color(0xFF62C8FF));
    canvas.drawRRect(walls, s);

    // Striped awning roof
    final roof = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.14, h * 0.28, w * 0.72, h * 0.18),
      const Radius.circular(12),
    );
    canvas.drawRRect(roof, Paint()..color = const Color(0xFFFFC226));
    canvas.drawRRect(roof, s);

    // Giant pencil flagpole on roof
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.46, h * 0.12, w * 0.08, h * 0.20),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0xFFFF6B6B),
    );
    final tip = Path()
      ..moveTo(w * 0.46, h * 0.12)
      ..lineTo(w * 0.50, h * 0.04)
      ..lineTo(w * 0.54, h * 0.12)
      ..close();
    canvas.drawPath(tip, Paint()..color = const Color(0xFFFFE4B5));

    // White signboard "Aa"
    final board = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.30, h * 0.52, w * 0.40, h * 0.24),
      const Radius.circular(8),
    );
    canvas.drawRRect(board, Paint()..color = Colors.white);
    canvas.drawRRect(board, s);

    final tp = TextPainter(
      text: const TextSpan(
        text: 'Aa',
        style: TextStyle(
          color: Color(0xFF1A77B8),
          fontSize: 18,
          fontWeight: FontWeight.w900,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(w * 0.50 - tp.width / 2, h * 0.64 - tp.height / 2));
  }

  void _drawHijaiyahDome(Canvas canvas, double w, double h) {
    final s = _stroke(2.6);
    // Charming dome pavilion
    final base = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.20, h * 0.48, w * 0.60, h * 0.36),
      const Radius.circular(12),
    );
    canvas.drawRRect(base, Paint()..color = const Color(0xFFEDE9FE));
    canvas.drawRRect(base, s);

    // Rounded purple-gold dome
    final dome = Path()
      ..moveTo(w * 0.24, h * 0.48)
      ..quadraticBezierTo(w * 0.24, h * 0.16, w * 0.50, h * 0.16)
      ..quadraticBezierTo(w * 0.76, h * 0.16, w * 0.76, h * 0.48)
      ..close();
    canvas.drawPath(dome, Paint()..color = const Color(0xFF8B6CF6));
    canvas.drawPath(dome, s);

    // Golden finial star/crescent on top
    canvas.drawCircle(
      Offset(w * 0.50, h * 0.11),
      w * 0.06,
      Paint()..color = const Color(0xFFFFC226),
    );
    canvas.drawCircle(Offset(w * 0.50, h * 0.11), w * 0.06, s);

    // Archway door with 'ب'
    final arch = RRect.fromRectAndCorners(
      Rect.fromLTWH(w * 0.36, h * 0.54, w * 0.28, h * 0.30),
      topLeft: const Radius.circular(18),
      topRight: const Radius.circular(18),
    );
    canvas.drawRRect(arch, Paint()..color = const Color(0xFFFFC226));
    canvas.drawRRect(arch, s);

    final tp = TextPainter(
      text: const TextSpan(
        text: 'ب',
        style: TextStyle(
          color: Color(0xFF3A2500),
          fontSize: 20,
          fontWeight: FontWeight.w900,
        ),
      ),
      textDirection: TextDirection.rtl,
    )..layout();
    tp.paint(canvas, Offset(w * 0.50 - tp.width / 2, h * 0.68 - tp.height / 2));
  }

  void _drawStemWorkshop(Canvas canvas, double w, double h) {
    final s = _stroke(2.6);
    // Coral-orange inventor workshop building
    final body = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.20, h * 0.42, w * 0.60, h * 0.42),
      const Radius.circular(14),
    );
    canvas.drawRRect(body, Paint()..color = const Color(0xFFFF8A4C));
    canvas.drawRRect(body, s);

    // Gear dome / robot roof
    final roof = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.28, h * 0.22, w * 0.44, h * 0.22),
      const Radius.circular(12),
    );
    canvas.drawRRect(roof, Paint()..color = const Color(0xFF3B9EFF));
    canvas.drawRRect(roof, s);

    // Antenna
    canvas.drawLine(Offset(w * 0.50, h * 0.12), Offset(w * 0.50, h * 0.22), s);
    canvas.drawCircle(
      Offset(w * 0.50, h * 0.11),
      w * 0.055,
      Paint()..color = const Color(0xFFFFC226),
    );
    canvas.drawCircle(Offset(w * 0.50, h * 0.11), w * 0.055, s);

    // Robot-like glowing eyes on workshop facade
    canvas.drawCircle(
      Offset(w * 0.41, h * 0.33),
      w * 0.045,
      Paint()..color = const Color(0xFFFFE066),
    );
    canvas.drawCircle(
      Offset(w * 0.59, h * 0.33),
      w * 0.045,
      Paint()..color = const Color(0xFFFFE066),
    );

    // Workshop garage door
    final garage = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.34, h * 0.56, w * 0.32, h * 0.28),
      const Radius.circular(8),
    );
    canvas.drawRRect(garage, Paint()..color = const Color(0xFFFFF8EA));
    canvas.drawRRect(garage, s);
  }

  void _drawNumberGarden(Canvas canvas, double w, double h) {
    final s = _stroke(2.6);
    // Warm sunny yellow garden pavilion
    final walls = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.20, h * 0.44, w * 0.60, h * 0.40),
      const Radius.circular(14),
    );
    canvas.drawRRect(walls, Paint()..color = const Color(0xFFFFE066));
    canvas.drawRRect(walls, s);

    // Leafy emerald peaked roof
    final roof = Path()
      ..moveTo(w * 0.14, h * 0.46)
      ..lineTo(w * 0.50, h * 0.16)
      ..lineTo(w * 0.86, h * 0.46)
      ..close();
    canvas.drawPath(roof, Paint()..color = const Color(0xFF24B47E));
    canvas.drawPath(roof, s);

    // Red ripe apple / sun ornament on top
    canvas.drawCircle(
      Offset(w * 0.50, h * 0.14),
      w * 0.065,
      Paint()..color = const Color(0xFFFF6B6B),
    );
    canvas.drawCircle(Offset(w * 0.50, h * 0.14), w * 0.065, s);

    // White "123" signboard
    final board = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.28, h * 0.52, w * 0.44, h * 0.24),
      const Radius.circular(8),
    );
    canvas.drawRRect(board, Paint()..color = Colors.white);
    canvas.drawRRect(board, s);

    final tp = TextPainter(
      text: const TextSpan(
        text: '123',
        style: TextStyle(
          color: Color(0xFF17845A),
          fontSize: 17,
          fontWeight: FontWeight.w900,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(w * 0.50 - tp.width / 2, h * 0.64 - tp.height / 2));
  }

  void _drawMemoryHouse(Canvas canvas, double w, double h) {
    final s = _stroke(2.6);
    // Warm cream pavilion walls
    final walls = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.20, h * 0.44, w * 0.60, h * 0.40),
      const Radius.circular(14),
    );
    canvas.drawRRect(walls, Paint()..color = const Color(0xFFFFF8EA));
    canvas.drawRRect(walls, s);

    // Bright ocean-blue arched roof
    final roof = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.14, h * 0.28, w * 0.72, h * 0.18),
      const Radius.circular(12),
    );
    canvas.drawRRect(roof, Paint()..color = const Color(0xFF2EA3F2));
    canvas.drawRRect(roof, s);

    // Two playful matching cards peeking above the roof
    final leftCard = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.28, h * 0.10, w * 0.20, h * 0.22),
      const Radius.circular(6),
    );
    canvas.drawRRect(leftCard, Paint()..color = const Color(0xFFFFC226));
    canvas.drawRRect(leftCard, s);

    final rightCard = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.52, h * 0.10, w * 0.20, h * 0.22),
      const Radius.circular(6),
    );
    canvas.drawRRect(rightCard, Paint()..color = const Color(0xFFFF6B6B));
    canvas.drawRRect(rightCard, s);

    // Matching stars on both cards
    canvas.drawCircle(
      Offset(w * 0.38, h * 0.21),
      w * 0.045,
      Paint()..color = Colors.white,
    );
    canvas.drawCircle(
      Offset(w * 0.62, h * 0.21),
      w * 0.045,
      Paint()..color = Colors.white,
    );

    // Friendly twin windows on the house facade
    final w1 = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.28, h * 0.54, w * 0.18, h * 0.22),
      const Radius.circular(6),
    );
    final w2 = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.54, h * 0.54, w * 0.18, h * 0.22),
      const Radius.circular(6),
    );
    canvas.drawRRect(w1, Paint()..color = const Color(0xFF7DD3FC));
    canvas.drawRRect(w1, s);
    canvas.drawRRect(w2, Paint()..color = const Color(0xFF7DD3FC));
    canvas.drawRRect(w2, s);
  }

  void _drawCookingKitchen(Canvas canvas, double w, double h) {
    final s = _stroke(2.6);
    // Warm cozy kitchen walls
    final walls = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.18, h * 0.44, w * 0.64, h * 0.40),
      const Radius.circular(14),
    );
    canvas.drawRRect(walls, Paint()..color = const Color(0xFFFFF5E1));
    canvas.drawRRect(walls, s);

    // Coral striped awning roof
    final awning = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.14, h * 0.30, w * 0.72, h * 0.16),
      const Radius.circular(12),
    );
    canvas.drawRRect(awning, Paint()..color = const Color(0xFFFF7A59));
    canvas.drawRRect(awning, s);

    // Cute white chef hat on top of the kitchen roof!
    canvas.drawCircle(
      Offset(w * 0.40, h * 0.18),
      w * 0.10,
      Paint()..color = Colors.white,
    );
    canvas.drawCircle(
      Offset(w * 0.50, h * 0.14),
      w * 0.12,
      Paint()..color = Colors.white,
    );
    canvas.drawCircle(
      Offset(w * 0.60, h * 0.18),
      w * 0.10,
      Paint()..color = Colors.white,
    );
    final hatBand = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.36, h * 0.21, w * 0.28, h * 0.10),
      const Radius.circular(4),
    );
    canvas.drawRRect(hatBand, Paint()..color = Colors.white);
    canvas.drawRRect(hatBand, s);

    // Kitchen counter window with a steaming pot inside
    final counter = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.28, h * 0.52, w * 0.44, h * 0.26),
      const Radius.circular(8),
    );
    canvas.drawRRect(counter, Paint()..color = const Color(0xFFFFE5A3));
    canvas.drawRRect(counter, s);

    // Cute little orange cooking pot
    final pot = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.38, h * 0.62, w * 0.24, h * 0.14),
      const Radius.circular(6),
    );
    canvas.drawRRect(pot, Paint()..color = const Color(0xFFFF5A5F));
    canvas.drawRRect(pot, s);
  }

  void _drawSmartHome(Canvas canvas, double w, double h) {
    final s = _stroke(2.6);
    // Bright cheerful smart-home walls
    final walls = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.20, h * 0.44, w * 0.60, h * 0.40),
      const Radius.circular(14),
    );
    canvas.drawRRect(walls, Paint()..color = const Color(0xFFE0F2FE));
    canvas.drawRRect(walls, s);

    // Peaked sunny roof
    final roof = Path()
      ..moveTo(w * 0.14, h * 0.46)
      ..lineTo(w * 0.50, h * 0.22)
      ..lineTo(w * 0.86, h * 0.46)
      ..close();
    canvas.drawPath(roof, Paint()..color = const Color(0xFF2EA3F2));
    canvas.drawPath(roof, s);

    // Glowing yellow lightbulb ornament above roof!
    canvas.drawCircle(
      Offset(w * 0.50, h * 0.14),
      w * 0.085,
      Paint()..color = const Color(0xFFFFE066),
    );
    canvas.drawCircle(Offset(w * 0.50, h * 0.14), w * 0.085, s);

    // Warm lit window + mini door
    final win = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.28, h * 0.54, w * 0.20, h * 0.18),
      const Radius.circular(6),
    );
    canvas.drawRRect(win, Paint()..color = const Color(0xFFFFE066));
    canvas.drawRRect(win, s);

    final door = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.56, h * 0.56, w * 0.16, h * 0.28),
      const Radius.circular(8),
    );
    canvas.drawRRect(door, Paint()..color = const Color(0xFFFF8A4C));
    canvas.drawRRect(door, s);
  }

  void _drawCodingLab(Canvas canvas, double w, double h) {
    final s = _stroke(2.6);
    // Playful indigo-cyan coding lab walls
    final walls = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.18, h * 0.42, w * 0.64, h * 0.42),
      const Radius.circular(14),
    );
    canvas.drawRRect(walls, Paint()..color = const Color(0xFF8B6CF6));
    canvas.drawRRect(walls, s);

    // Rounded computer-dome roof
    final roof = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.24, h * 0.24, w * 0.52, h * 0.20),
      const Radius.circular(12),
    );
    canvas.drawRRect(roof, Paint()..color = const Color(0xFF38BDF8));
    canvas.drawRRect(roof, s);

    // Cute glowing antenna
    canvas.drawLine(Offset(w * 0.50, h * 0.12), Offset(w * 0.50, h * 0.24), s);
    canvas.drawCircle(
      Offset(w * 0.50, h * 0.11),
      w * 0.055,
      Paint()..color = const Color(0xFFFFE066),
    );
    canvas.drawCircle(Offset(w * 0.50, h * 0.11), w * 0.055, s);

    // Bright white code screen signboard "</>"
    final screen = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.26, h * 0.50, w * 0.48, h * 0.26),
      const Radius.circular(8),
    );
    canvas.drawRRect(screen, Paint()..color = const Color(0xFF0F172A));
    canvas.drawRRect(screen, s);

    final tp = TextPainter(
      text: const TextSpan(
        text: '</>',
        style: TextStyle(
          color: Color(0xFF4ADE80),
          fontSize: 16,
          fontWeight: FontWeight.w900,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(w * 0.50 - tp.width / 2, h * 0.63 - tp.height / 2));
  }

  @override
  bool shouldRepaint(covariant _MapBuildingPainter oldDelegate) =>
      oldDelegate.kind != kind;
}

class MapAdventurePathPainter extends CustomPainter {
  const MapAdventurePathPainter({required this.isDark});

  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Gentle winding dotted trail connecting the map zones
    final path = Path()
      ..moveTo(w * 0.24, h * 0.14)
      ..quadraticBezierTo(w * 0.78, h * 0.24, w * 0.74, h * 0.44)
      ..quadraticBezierTo(w * 0.22, h * 0.56, w * 0.28, h * 0.76)
      ..quadraticBezierTo(w * 0.54, h * 0.90, w * 0.76, h * 0.86);

    final metrics = path.computeMetrics();
    final dotPaint = Paint()
      ..color = isDark
          ? const Color(0xFFFFCC3D).withValues(alpha: 0.35)
          : const Color(0xFFD49200).withValues(alpha: 0.45)
      ..style = PaintingStyle.fill;

    for (final metric in metrics) {
      for (double dist = 0; dist < metric.length; dist += 22) {
        final tangent = metric.getTangentForOffset(dist);
        if (tangent != null) {
          canvas.drawCircle(tangent.position, 4.5, dotPaint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant MapAdventurePathPainter oldDelegate) =>
      oldDelegate.isDark != isDark;
}
