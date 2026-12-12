import 'dart:math' as math;

import 'package:flutter/material.dart';

enum WorksheetArtKind {
  horse,
  robot,
  robotHand,
  horseHead,
  butterfly,
  butterflyWing,
  rocket,
  cat,
  elephant,
  car,
  carWheel,
  apple,
  circleShape,
  squareShape,
  triangleShape,
  starShape,
}

enum ArtHalf {
  full,
  left,
  right,
}

class WorksheetArt extends StatelessWidget {
  const WorksheetArt({
    super.key,
    required this.kind,
    this.size = 64,
    this.tintOverride,
    this.isShadow = false,
    this.half = ArtHalf.full,
  });

  final WorksheetArtKind kind;
  final double size;
  final Color? tintOverride;
  final bool isShadow;
  final ArtHalf half;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final art = RepaintBoundary(
      child: CustomPaint(
        isComplex: true,
        size: Size.square(size),
        painter: _WorksheetArtPainter(
          kind: kind,
          tintOverride: tintOverride,
          isShadow: isShadow,
          isDark: isDark,
        ),
      ),
    );

    if (half == ArtHalf.full) return art;

    // Show clean left or right half of the illustration for split-body worksheets.
    return SizedBox(
      width: size,
      height: size,
      child: ClipRect(
        clipper: _HalfClipper(isLeft: half == ArtHalf.left),
        child: art,
      ),
    );
  }
}

class _HalfClipper extends CustomClipper<Rect> {
  const _HalfClipper({required this.isLeft});

  final bool isLeft;

  @override
  Rect getClip(Size size) {
    if (isLeft) {
      return Rect.fromLTWH(0, 0, size.width * 0.52, size.height);
    }
    return Rect.fromLTWH(size.width * 0.48, 0, size.width * 0.52, size.height);
  }

  @override
  bool shouldReclip(covariant _HalfClipper oldClipper) =>
      oldClipper.isLeft != isLeft;
}

class _WorksheetArtPainter extends CustomPainter {
  const _WorksheetArtPainter({
    required this.kind,
    required this.tintOverride,
    required this.isShadow,
    required this.isDark,
  });

  final WorksheetArtKind kind;
  final Color? tintOverride;
  final bool isShadow;
  final bool isDark;

  Color _c(Color normal) {
    if (isShadow) {
      return isDark ? const Color(0xFF475569) : const Color(0xFF2B221A);
    }
    return normal;
  }

  Color _main(Color fallback) => _c(tintOverride ?? fallback);

  Paint _stroke(double w) => Paint()
    ..color = isShadow
        ? (isDark ? const Color(0xFF334155) : const Color(0xFF1F1812))
        : const Color(0xFF2B221A)
    ..style = PaintingStyle.stroke
    ..strokeWidth = w
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    switch (kind) {
      case WorksheetArtKind.robot:
        _drawRobot(canvas, w, h);
      case WorksheetArtKind.robotHand:
        _drawRobotHand(canvas, w, h);
      case WorksheetArtKind.horse:
        _drawHorse(canvas, w, h);
      case WorksheetArtKind.horseHead:
        _drawHorseHead(canvas, w, h);
      case WorksheetArtKind.butterfly:
        _drawButterfly(canvas, w, h);
      case WorksheetArtKind.butterflyWing:
        _drawButterflyWing(canvas, w, h);
      case WorksheetArtKind.rocket:
        _drawRocket(canvas, w, h);
      case WorksheetArtKind.cat:
        _drawCat(canvas, w, h);
      case WorksheetArtKind.elephant:
        _drawElephant(canvas, w, h);
      case WorksheetArtKind.car:
        _drawCar(canvas, w, h);
      case WorksheetArtKind.carWheel:
        _drawCarWheel(canvas, w, h);
      case WorksheetArtKind.apple:
        _drawApple(canvas, w, h);
      case WorksheetArtKind.circleShape:
        _drawFriendlyShape(canvas, w, h, 'circle');
      case WorksheetArtKind.squareShape:
        _drawFriendlyShape(canvas, w, h, 'square');
      case WorksheetArtKind.triangleShape:
        _drawFriendlyShape(canvas, w, h, 'triangle');
      case WorksheetArtKind.starShape:
        _drawFriendlyShape(canvas, w, h, 'star');
    }
  }

  void _drawRobot(Canvas canvas, double w, double h) {
    final bodyColor = _main(const Color(0xFF3B9EFF));
    final metalLight = _c(const Color(0xFFDBEAFE));
    final accentYellow = _c(const Color(0xFFFFC226));
    final accentCoral = _c(const Color(0xFFFF6B6B));
    final s = _stroke(w * 0.032);

    // Antenna
    canvas.drawLine(Offset(w * 0.50, h * 0.14), Offset(w * 0.50, h * 0.24), s);
    canvas.drawCircle(Offset(w * 0.50, h * 0.12), w * 0.06, Paint()..color = accentCoral);
    canvas.drawCircle(Offset(w * 0.50, h * 0.12), w * 0.06, s);

    // Arms (mechanical claws)
    final leftArm = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.11, h * 0.50, w * 0.14, h * 0.24),
      Radius.circular(w * 0.06),
    );
    final rightArm = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.75, h * 0.50, w * 0.14, h * 0.24),
      Radius.circular(w * 0.06),
    );
    canvas.drawRRect(leftArm, Paint()..color = accentYellow);
    canvas.drawRRect(rightArm, Paint()..color = accentYellow);
    canvas.drawRRect(leftArm, s);
    canvas.drawRRect(rightArm, s);

    // Legs
    for (final lx in [w * 0.34, w * 0.56]) {
      final leg = RRect.fromRectAndRadius(
        Rect.fromLTWH(lx, h * 0.78, w * 0.11, h * 0.14),
        Radius.circular(w * 0.04),
      );
      canvas.drawRRect(leg, Paint()..color = bodyColor);
      canvas.drawRRect(leg, s);
    }

    // Torso
    final torso = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.25, h * 0.48, w * 0.50, h * 0.32),
      Radius.circular(w * 0.09),
    );
    canvas.drawRRect(torso, Paint()..color = bodyColor);
    canvas.drawRRect(torso, s);

    // Chest control screen
    if (!isShadow) {
      final chest = RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.34, h * 0.55, w * 0.32, h * 0.16),
        Radius.circular(w * 0.04),
      );
      canvas.drawRRect(chest, Paint()..color = metalLight);
      canvas.drawRRect(chest, s);
      canvas.drawCircle(Offset(w * 0.43, h * 0.63), w * 0.032, Paint()..color = accentCoral);
      canvas.drawCircle(Offset(w * 0.57, h * 0.63), w * 0.032, Paint()..color = const Color(0xFF24B47E));
    }

    // Head
    final head = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.24, h * 0.22, w * 0.52, h * 0.26),
      Radius.circular(w * 0.09),
    );
    canvas.drawRRect(head, Paint()..color = bodyColor);
    canvas.drawRRect(head, s);

    if (!isShadow) {
      final visor = RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.30, h * 0.28, w * 0.40, h * 0.13),
        Radius.circular(w * 0.05),
      );
      canvas.drawRRect(visor, Paint()..color = metalLight);
      canvas.drawCircle(Offset(w * 0.40, h * 0.34), w * 0.045, Paint()..color = accentYellow);
      canvas.drawCircle(Offset(w * 0.60, h * 0.34), w * 0.045, Paint()..color = accentYellow);
      canvas.drawCircle(Offset(w * 0.40, h * 0.34), w * 0.02, Paint()..color = const Color(0xFF2B221A));
      canvas.drawCircle(Offset(w * 0.60, h * 0.34), w * 0.02, Paint()..color = const Color(0xFF2B221A));
    }
  }

  void _drawRobotHand(Canvas canvas, double w, double h) {
    final metal = _main(const Color(0xFF3B9EFF));
    final joint = _c(const Color(0xFFFFC226));
    final s = _stroke(w * 0.035);

    // Forearm cuff
    final arm = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.34, h * 0.56, w * 0.32, h * 0.32),
      Radius.circular(w * 0.08),
    );
    canvas.drawRRect(arm, Paint()..color = metal);
    canvas.drawRRect(arm, s);

    // Wrist joint
    canvas.drawCircle(Offset(w * 0.50, h * 0.54), w * 0.11, Paint()..color = joint);
    canvas.drawCircle(Offset(w * 0.50, h * 0.54), w * 0.11, s);

    // Left & right curved mechanical claw pincers
    final leftClaw = Path()
      ..moveTo(w * 0.40, h * 0.48)
      ..quadraticBezierTo(w * 0.16, h * 0.34, w * 0.34, h * 0.16)
      ..lineTo(w * 0.42, h * 0.22)
      ..quadraticBezierTo(w * 0.30, h * 0.34, w * 0.46, h * 0.44)
      ..close();
    final rightClaw = Path()
      ..moveTo(w * 0.60, h * 0.48)
      ..quadraticBezierTo(w * 0.84, h * 0.34, w * 0.66, h * 0.16)
      ..lineTo(w * 0.58, h * 0.22)
      ..quadraticBezierTo(w * 0.70, h * 0.34, w * 0.54, h * 0.44)
      ..close();

    canvas.drawPath(leftClaw, Paint()..color = metal);
    canvas.drawPath(rightClaw, Paint()..color = metal);
    canvas.drawPath(leftClaw, s);
    canvas.drawPath(rightClaw, s);
  }

  void _drawHorse(Canvas canvas, double w, double h) {
    final coat = _main(const Color(0xFFC87D4B));
    final mane = _c(const Color(0xFF5C3317));
    final snout = _c(const Color(0xFFF3D5B5));
    final s = _stroke(w * 0.030);

    // Tail
    final tail = Path()
      ..moveTo(w * 0.78, h * 0.52)
      ..quadraticBezierTo(w * 0.94, h * 0.58, w * 0.86, h * 0.76)
      ..quadraticBezierTo(w * 0.78, h * 0.70, w * 0.76, h * 0.56)
      ..close();
    canvas.drawPath(tail, Paint()..color = mane);
    canvas.drawPath(tail, s);

    // Four sturdy legs
    for (final lx in [w * 0.32, w * 0.44, w * 0.60, w * 0.70]) {
      final leg = RRect.fromRectAndRadius(
        Rect.fromLTWH(lx, h * 0.64, w * 0.09, h * 0.24),
        Radius.circular(w * 0.04),
      );
      canvas.drawRRect(leg, Paint()..color = coat);
      canvas.drawRRect(leg, s);
      // Dark hoof
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(lx, h * 0.82, w * 0.09, h * 0.06),
          Radius.circular(w * 0.02),
        ),
        Paint()..color = mane,
      );
    }

    // Body
    final body = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.28, h * 0.46, w * 0.52, h * 0.24),
      Radius.circular(w * 0.11),
    );
    canvas.drawRRect(body, Paint()..color = coat);
    canvas.drawRRect(body, s);

    // Neck & Mane
    final neck = Path()
      ..moveTo(w * 0.28, h * 0.54)
      ..lineTo(w * 0.22, h * 0.24)
      ..lineTo(w * 0.42, h * 0.26)
      ..lineTo(w * 0.46, h * 0.52)
      ..close();
    canvas.drawPath(neck, Paint()..color = coat);
    canvas.drawPath(neck, s);

    final manePath = Path()
      ..moveTo(w * 0.40, h * 0.22)
      ..quadraticBezierTo(w * 0.52, h * 0.34, w * 0.46, h * 0.48)
      ..lineTo(w * 0.38, h * 0.46)
      ..close();
    canvas.drawPath(manePath, Paint()..color = mane);

    // Ear
    final ear = Path()
      ..moveTo(w * 0.26, h * 0.24)
      ..lineTo(w * 0.31, h * 0.11)
      ..lineTo(w * 0.38, h * 0.23)
      ..close();
    canvas.drawPath(ear, Paint()..color = coat);
    canvas.drawPath(ear, s);

    // Head & muzzle
    final head = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.12, h * 0.22, w * 0.30, h * 0.20),
      Radius.circular(w * 0.09),
    );
    canvas.drawRRect(head, Paint()..color = coat);
    canvas.drawRRect(head, s);

    if (!isShadow) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.12, h * 0.28, w * 0.13, h * 0.14),
          Radius.circular(w * 0.06),
        ),
        Paint()..color = snout,
      );
      canvas.drawCircle(Offset(w * 0.29, h * 0.29), w * 0.032, Paint()..color = const Color(0xFF2B221A));
      canvas.drawCircle(Offset(w * 0.28, h * 0.28), w * 0.011, Paint()..color = Colors.white);
    }
  }

  void _drawHorseHead(Canvas canvas, double w, double h) {
    final coat = _main(const Color(0xFFC87D4B));
    final mane = _c(const Color(0xFF5C3317));
    final snout = _c(const Color(0xFFF3D5B5));
    final s = _stroke(w * 0.034);

    // Mane tuft
    final manePath = Path()
      ..moveTo(w * 0.56, h * 0.22)
      ..quadraticBezierTo(w * 0.84, h * 0.38, w * 0.74, h * 0.76)
      ..lineTo(w * 0.56, h * 0.72)
      ..close();
    canvas.drawPath(manePath, Paint()..color = mane);
    canvas.drawPath(manePath, s);

    // Ears
    final ear = Path()
      ..moveTo(w * 0.42, h * 0.26)
      ..lineTo(w * 0.52, h * 0.10)
      ..lineTo(w * 0.62, h * 0.28)
      ..close();
    canvas.drawPath(ear, Paint()..color = coat);
    canvas.drawPath(ear, s);

    // Neck & head profile
    final head = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.18, h * 0.26, w * 0.54, h * 0.46),
      Radius.circular(w * 0.18),
    );
    canvas.drawRRect(head, Paint()..color = coat);
    canvas.drawRRect(head, s);

    if (!isShadow) {
      canvas.drawOval(
        Rect.fromLTWH(w * 0.18, h * 0.42, w * 0.24, h * 0.28),
        Paint()..color = snout,
      );
      canvas.drawCircle(Offset(w * 0.46, h * 0.42), w * 0.055, Paint()..color = const Color(0xFF2B221A));
      canvas.drawCircle(Offset(w * 0.44, h * 0.40), w * 0.020, Paint()..color = Colors.white);
      canvas.drawCircle(Offset(w * 0.27, h * 0.54), w * 0.024, Paint()..color = mane);
    }
  }

  void _drawButterfly(Canvas canvas, double w, double h) {
    final wingMain = _main(const Color(0xFFFF7A59));
    final wingDot = _c(const Color(0xFFFFD147));
    final body = _c(const Color(0xFF4A3525));
    final s = _stroke(w * 0.030);

    // Upper wings
    canvas.drawOval(
      Rect.fromCenter(center: Offset(w * 0.30, h * 0.38), width: w * 0.36, height: h * 0.34),
      Paint()..color = wingMain,
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(w * 0.70, h * 0.38), width: w * 0.36, height: h * 0.34),
      Paint()..color = wingMain,
    );
    // Lower wings
    canvas.drawOval(
      Rect.fromCenter(center: Offset(w * 0.34, h * 0.64), width: w * 0.28, height: h * 0.26),
      Paint()..color = wingMain,
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(w * 0.66, h * 0.64), width: w * 0.28, height: h * 0.26),
      Paint()..color = wingMain,
    );

    canvas.drawOval(Rect.fromCenter(center: Offset(w * 0.30, h * 0.38), width: w * 0.36, height: h * 0.34), s);
    canvas.drawOval(Rect.fromCenter(center: Offset(w * 0.70, h * 0.38), width: w * 0.36, height: h * 0.34), s);
    canvas.drawOval(Rect.fromCenter(center: Offset(w * 0.34, h * 0.64), width: w * 0.28, height: h * 0.26), s);
    canvas.drawOval(Rect.fromCenter(center: Offset(w * 0.66, h * 0.64), width: w * 0.28, height: h * 0.26), s);

    if (!isShadow) {
      canvas.drawCircle(Offset(w * 0.28, h * 0.37), w * 0.07, Paint()..color = wingDot);
      canvas.drawCircle(Offset(w * 0.72, h * 0.37), w * 0.07, Paint()..color = wingDot);
    }

    // Center body & antennae
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(w * 0.50, h * 0.52), width: w * 0.12, height: h * 0.48),
        Radius.circular(w * 0.06),
      ),
      Paint()..color = body,
    );
    canvas.drawLine(Offset(w * 0.48, h * 0.28), Offset(w * 0.38, h * 0.14), s);
    canvas.drawLine(Offset(w * 0.52, h * 0.28), Offset(w * 0.62, h * 0.14), s);
  }

  void _drawButterflyWing(Canvas canvas, double w, double h) {
    final wingMain = _main(const Color(0xFFFF7A59));
    final wingDot = _c(const Color(0xFFFFD147));
    final s = _stroke(w * 0.034);

    final top = Rect.fromCenter(center: Offset(w * 0.52, h * 0.36), width: w * 0.56, height: h * 0.44);
    final bot = Rect.fromCenter(center: Offset(w * 0.46, h * 0.68), width: w * 0.44, height: h * 0.34);
    canvas.drawOval(top, Paint()..color = wingMain);
    canvas.drawOval(bot, Paint()..color = wingMain);
    canvas.drawOval(top, s);
    canvas.drawOval(bot, s);
    if (!isShadow) {
      canvas.drawCircle(Offset(w * 0.55, h * 0.36), w * 0.11, Paint()..color = wingDot);
    }
  }

  void _drawRocket(Canvas canvas, double w, double h) {
    final hull = _main(const Color(0xFFFF6B6B));
    final white = _c(const Color(0xFFFFF8EA));
    final window = _c(const Color(0xFF62C8FF));
    final flame = _c(const Color(0xFFFFC226));
    final s = _stroke(w * 0.032);

    // Exhaust flame
    final fire = Path()
      ..moveTo(w * 0.38, h * 0.78)
      ..lineTo(w * 0.50, h * 0.94)
      ..lineTo(w * 0.62, h * 0.78)
      ..close();
    canvas.drawPath(fire, Paint()..color = flame);

    // Side fins
    final leftFin = Path()
      ..moveTo(w * 0.34, h * 0.58)
      ..lineTo(w * 0.14, h * 0.80)
      ..lineTo(w * 0.36, h * 0.76)
      ..close();
    final rightFin = Path()
      ..moveTo(w * 0.66, h * 0.58)
      ..lineTo(w * 0.86, h * 0.80)
      ..lineTo(w * 0.64, h * 0.76)
      ..close();
    canvas.drawPath(leftFin, Paint()..color = hull);
    canvas.drawPath(rightFin, Paint()..color = hull);
    canvas.drawPath(leftFin, s);
    canvas.drawPath(rightFin, s);

    // Fuselage
    final body = Path()
      ..moveTo(w * 0.50, h * 0.10)
      ..quadraticBezierTo(w * 0.74, h * 0.32, w * 0.66, h * 0.78)
      ..lineTo(w * 0.34, h * 0.78)
      ..quadraticBezierTo(w * 0.26, h * 0.32, w * 0.50, h * 0.10)
      ..close();
    canvas.drawPath(body, Paint()..color = white);
    canvas.drawPath(body, s);

    if (!isShadow) {
      canvas.drawCircle(Offset(w * 0.50, h * 0.46), w * 0.11, Paint()..color = window);
      canvas.drawCircle(Offset(w * 0.50, h * 0.46), w * 0.11, s);
    }
  }

  void _drawCat(Canvas canvas, double w, double h) {
    final fur = _main(const Color(0xFFFFA94D));
    final earIn = _c(const Color(0xFFFFB5B5));
    final s = _stroke(w * 0.032);

    // Pointy cat ears
    final lEar = Path()
      ..moveTo(w * 0.22, h * 0.42)
      ..lineTo(w * 0.24, h * 0.14)
      ..lineTo(w * 0.44, h * 0.28)
      ..close();
    final rEar = Path()
      ..moveTo(w * 0.78, h * 0.42)
      ..lineTo(w * 0.76, h * 0.14)
      ..lineTo(w * 0.56, h * 0.28)
      ..close();
    canvas.drawPath(lEar, Paint()..color = fur);
    canvas.drawPath(rEar, Paint()..color = fur);
    canvas.drawPath(lEar, s);
    canvas.drawPath(rEar, s);

    // Round face
    final face = Rect.fromCenter(center: Offset(w * 0.50, h * 0.56), width: w * 0.64, height: h * 0.54);
    canvas.drawOval(face, Paint()..color = fur);
    canvas.drawOval(face, s);

    if (!isShadow) {
      canvas.drawCircle(Offset(w * 0.38, h * 0.52), w * 0.045, Paint()..color = const Color(0xFF2B221A));
      canvas.drawCircle(Offset(w * 0.62, h * 0.52), w * 0.045, Paint()..color = const Color(0xFF2B221A));
      canvas.drawCircle(Offset(w * 0.50, h * 0.60), w * 0.04, Paint()..color = earIn);
      // Whiskers
      canvas.drawLine(Offset(w * 0.12, h * 0.58), Offset(w * 0.30, h * 0.60), s);
      canvas.drawLine(Offset(w * 0.70, h * 0.60), Offset(w * 0.88, h * 0.58), s);
    }
  }

  void _drawElephant(Canvas canvas, double w, double h) {
    final skin = _main(const Color(0xFF74C0FC));
    final earIn = _c(const Color(0xFFFFD8E4));
    final s = _stroke(w * 0.032);

    // Big floppy ears
    canvas.drawOval(Rect.fromCenter(center: Offset(w * 0.20, h * 0.46), width: w * 0.30, height: h * 0.42), Paint()..color = skin);
    canvas.drawOval(Rect.fromCenter(center: Offset(w * 0.80, h * 0.46), width: w * 0.30, height: h * 0.42), Paint()..color = skin);
    canvas.drawOval(Rect.fromCenter(center: Offset(w * 0.20, h * 0.46), width: w * 0.30, height: h * 0.42), s);
    canvas.drawOval(Rect.fromCenter(center: Offset(w * 0.80, h * 0.46), width: w * 0.30, height: h * 0.42), s);
    if (!isShadow) {
      canvas.drawOval(Rect.fromCenter(center: Offset(w * 0.20, h * 0.46), width: w * 0.16, height: h * 0.24), Paint()..color = earIn);
      canvas.drawOval(Rect.fromCenter(center: Offset(w * 0.80, h * 0.46), width: w * 0.16, height: h * 0.24), Paint()..color = earIn);
    }

    // Head
    canvas.drawCircle(Offset(w * 0.50, h * 0.46), w * 0.26, Paint()..color = skin);
    canvas.drawCircle(Offset(w * 0.50, h * 0.46), w * 0.26, s);

    // Cute curved trunk
    final trunk = Path()
      ..moveTo(w * 0.44, h * 0.54)
      ..quadraticBezierTo(w * 0.44, h * 0.88, w * 0.62, h * 0.84)
      ..quadraticBezierTo(w * 0.56, h * 0.76, w * 0.56, h * 0.54)
      ..close();
    canvas.drawPath(trunk, Paint()..color = skin);
    canvas.drawPath(trunk, s);

    if (!isShadow) {
      canvas.drawCircle(Offset(w * 0.40, h * 0.42), w * 0.04, Paint()..color = const Color(0xFF2B221A));
      canvas.drawCircle(Offset(w * 0.60, h * 0.42), w * 0.04, Paint()..color = const Color(0xFF2B221A));
    }
  }

  void _drawCar(Canvas canvas, double w, double h) {
    final paint = _main(const Color(0xFFFFC226));
    final win = _c(const Color(0xFFC9EEFF));
    final tire = _c(const Color(0xFF334155));
    final s = _stroke(w * 0.032);

    // Cabin roof
    final roof = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.24, h * 0.24, w * 0.52, h * 0.28),
      Radius.circular(w * 0.12),
    );
    canvas.drawRRect(roof, Paint()..color = paint);
    canvas.drawRRect(roof, s);

    if (!isShadow) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.30, h * 0.30, w * 0.40, h * 0.16),
          Radius.circular(w * 0.06),
        ),
        Paint()..color = win,
      );
    }

    // Lower body
    final body = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.10, h * 0.46, w * 0.80, h * 0.26),
      Radius.circular(w * 0.10),
    );
    canvas.drawRRect(body, Paint()..color = paint);
    canvas.drawRRect(body, s);

    // Wheels
    for (final wx in [w * 0.28, w * 0.72]) {
      canvas.drawCircle(Offset(wx, h * 0.74), w * 0.11, Paint()..color = tire);
      canvas.drawCircle(Offset(wx, h * 0.74), w * 0.11, s);
      if (!isShadow) {
        canvas.drawCircle(Offset(wx, h * 0.74), w * 0.045, Paint()..color = Colors.white);
      }
    }
  }

  void _drawCarWheel(Canvas canvas, double w, double h) {
    final tire = _c(const Color(0xFF334155));
    final rim = _main(const Color(0xFFFFC226));
    final s = _stroke(w * 0.036);

    canvas.drawCircle(Offset(w * 0.50, h * 0.50), w * 0.34, Paint()..color = tire);
    canvas.drawCircle(Offset(w * 0.50, h * 0.50), w * 0.34, s);
    if (!isShadow) {
      canvas.drawCircle(Offset(w * 0.50, h * 0.50), w * 0.17, Paint()..color = rim);
      canvas.drawCircle(Offset(w * 0.50, h * 0.50), w * 0.17, s);
      canvas.drawCircle(Offset(w * 0.50, h * 0.50), w * 0.06, Paint()..color = Colors.white);
    }
  }

  void _drawApple(Canvas canvas, double w, double h) {
    final fruit = _main(const Color(0xFFFF5A5F));
    final leaf = _c(const Color(0xFF24B47E));
    final s = _stroke(w * 0.032);

    canvas.drawLine(Offset(w * 0.50, h * 0.28), Offset(w * 0.52, h * 0.14), s);
    final leafPath = Path()
      ..moveTo(w * 0.52, h * 0.22)
      ..quadraticBezierTo(w * 0.72, h * 0.10, w * 0.76, h * 0.24)
      ..quadraticBezierTo(w * 0.64, h * 0.30, w * 0.52, h * 0.22)
      ..close();
    canvas.drawPath(leafPath, Paint()..color = leaf);
    canvas.drawPath(leafPath, s);

    final body = Rect.fromCenter(center: Offset(w * 0.50, h * 0.58), width: w * 0.64, height: h * 0.58);
    canvas.drawOval(body, Paint()..color = fruit);
    canvas.drawOval(body, s);

    if (!isShadow) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset(w * 0.36, h * 0.48), width: w * 0.10, height: h * 0.18),
        Paint()..color = Colors.white.withValues(alpha: 0.45),
      );
    }
  }

  void _drawFriendlyShape(Canvas canvas, double w, double h, String shape) {
    final fill = _main(const Color(0xFF24B47E));
    final s = _stroke(w * 0.036);

    if (shape == 'circle') {
      canvas.drawCircle(Offset(w * 0.50, h * 0.50), w * 0.36, Paint()..color = fill);
      canvas.drawCircle(Offset(w * 0.50, h * 0.50), w * 0.36, s);
    } else if (shape == 'square') {
      final rect = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(w * 0.50, h * 0.50), width: w * 0.68, height: h * 0.68),
        Radius.circular(w * 0.12),
      );
      canvas.drawRRect(rect, Paint()..color = fill);
      canvas.drawRRect(rect, s);
    } else if (shape == 'triangle') {
      final tri = Path()
        ..moveTo(w * 0.50, h * 0.14)
        ..lineTo(w * 0.86, h * 0.82)
        ..lineTo(w * 0.14, h * 0.82)
        ..close();
      canvas.drawPath(tri, Paint()..color = fill);
      canvas.drawPath(tri, s);
    } else {
      final star = Path();
      final cx = w * 0.50;
      final cy = h * 0.52;
      final outer = w * 0.38;
      final inner = w * 0.18;
      for (var i = 0; i < 10; i++) {
        final r = i.isEven ? outer : inner;
        final angle = -math.pi / 2 + i * math.pi / 5;
        final p = Offset(cx + r * math.cos(angle), cy + r * math.sin(angle));
        if (i == 0) {
          star.moveTo(p.dx, p.dy);
        } else {
          star.lineTo(p.dx, p.dy);
        }
      }
      star.close();
      canvas.drawPath(star, Paint()..color = fill);
      canvas.drawPath(star, s);
    }

    if (!isShadow) {
      final eyeY = shape == 'triangle' ? h * 0.56 : h * 0.48;
      canvas.drawCircle(Offset(w * 0.40, eyeY), w * 0.04, Paint()..color = const Color(0xFF2B221A));
      canvas.drawCircle(Offset(w * 0.60, eyeY), w * 0.04, Paint()..color = const Color(0xFF2B221A));
      final smile = Path()
        ..moveTo(w * 0.44, eyeY + h * 0.08)
        ..quadraticBezierTo(w * 0.50, eyeY + h * 0.15, w * 0.56, eyeY + h * 0.08);
      canvas.drawPath(smile, s);
    }
  }

  @override
  bool shouldRepaint(covariant _WorksheetArtPainter oldDelegate) {
    return oldDelegate.kind != kind ||
        oldDelegate.tintOverride != tintOverride ||
        oldDelegate.isShadow != isShadow ||
        oldDelegate.isDark != isDark;
  }
}
