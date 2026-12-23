part of 'island_map_screen.dart';

class _Place {
  const _Place({
    required this.buildingKind,
    required this.title,
    required this.accentColor,
    required this.onTap,
    this.game,
    this.locked = false,
    this.progress,
    this.recommended = false,
  });
  final Discovery? game;
  final bool locked;
  final MapBuildingKind buildingKind;
  final String title;
  final Color accentColor;
  final VoidCallback onTap;
  final (int, int)? progress;
  final bool recommended;
}

// The painted trails and the travel animation share these exact curves.
class _Trail {
  _Trail(this.width, this.count, TextScaler scaler)
    : columns = width >= 720 ? 4 : 2,
      art = width >= 720
          ? 128
          : width >= 420
          ? 118
          : 90,
      labelHeight =
          scaler.scale(15) *
              (scaler.scale(15) > 21 && width < 460 ? 6.0 : 2.5) +
          34;
  final double width, art, labelHeight;
  final int count, columns;
  double get rowHeight => art + labelHeight + (columns == 4 ? 94 : 64);
  double get cell => width / columns;
  int row(int i) => i ~/ columns;
  int get rows => (count / columns).ceil();
  double get height => rowHeight * rows + 36;
  double get nodeWidth => math.min(cell * .89, 222);
  Offset hub(int r) => Offset(width * .5, r * rowHeight + 60);
  Offset center(int i) => Offset(
    cell * (i % columns + .5),
    hub(row(i)).dy + (columns == 4 ? 82 : 36) + (i.isOdd ? 12 : -12),
  );
  Offset gate(int i) =>
      center(i) +
      Offset((i.isEven ? 1 : -1) * math.min(cell * .32, art * .58), art * .28);
  Offset fork(int i) => columns == 2
      ? hub(row(i))
      : hub(row(i)) + Offset((i % 4 < 2 ? -1 : 1) * cell, 8);

  void trunk(Path path, int r, {bool reverse = false}) {
    final a = hub(r), b = hub(r + 1);
    final bend = Offset((r.isEven ? 1 : -1) * math.min(width * .07, 36), 0);
    final mid = (a + b) / 2 + bend;
    path.quadraticBezierTo(
      mid.dx,
      mid.dy,
      reverse ? a.dx : b.dx,
      reverse ? a.dy : b.dy,
    );
  }

  void branch(Path path, int i, {bool reverse = false}) {
    final a = hub(row(i)), b = fork(i), c = gate(i);
    final control = Offset(b.dx, c.dy - 12);
    if (reverse) {
      path.quadraticBezierTo(control.dx, control.dy, b.dx, b.dy);
      if (columns == 4) path.quadraticBezierTo(b.dx, a.dy - 26, a.dx, a.dy);
    } else {
      if (columns == 4) path.quadraticBezierTo(b.dx, a.dy - 26, b.dx, b.dy);
      path.quadraticBezierTo(control.dx, control.dy, c.dx, c.dy);
    }
  }

  Path route(int? from, int to, int startRow) {
    final origin = from == null ? hub(startRow) : gate(from);
    final path = Path()..moveTo(origin.dx, origin.dy);
    final sameFork = from != null && fork(from) == fork(to);
    if (from != null) {
      if (sameFork && columns == 4) {
        path.quadraticBezierTo(
          fork(from).dx,
          origin.dy - 12,
          fork(from).dx,
          fork(from).dy,
        );
      } else {
        branch(path, from, reverse: true);
      }
    }
    for (var r = startRow; r < row(to); r++) {
      trunk(path, r);
    }
    for (var r = startRow; r > row(to); r--) {
      trunk(path, r - 1, reverse: true);
    }
    if (sameFork && columns == 4) {
      final end = gate(to);
      path.quadraticBezierTo(fork(to).dx, end.dy - 12, end.dx, end.dy);
    } else {
      branch(path, to);
    }
    return path;
  }
}

class _AdventureMap extends StatefulWidget {
  const _AdventureMap({
    super.key,
    required this.places,
    required this.book,
    required this.zoom,
  });
  final AdventureBook book;
  final double zoom;
  final List<_Place> places;
  @override
  State<_AdventureMap> createState() => _AdventureMapState();
}

class _AdventureMapState extends State<_AdventureMap>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final AnimationController _walk = AnimationController(vsync: this);
  int? _here, _target;
  PathMetric? _route;
  final _board = GlobalKey();
  late final _keys = List.generate(widget.places.length, (_) => GlobalKey());
  late _Trail _layout;
  Future<void> visit(int index) async {
    final destination = _keys[index].currentContext;
    if (destination == null || _target != null) return;
    await Scrollable.ensureVisible(
      destination,
      alignment: .5,
      duration: context.reduceMotion
          ? Duration.zero
          : const Duration(milliseconds: 380),
      curve: Curves.easeOut,
    );
    if (mounted) await _go(index, _layout);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed && _target != null) {
      _walk.stop();
      setState(() {
        _target = null;
        _route = null;
      });
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _walk.dispose();
    super.dispose();
  }

  Future<void> _go(int i, _Trail map) async {
    if (_target != null || ModalRoute.of(context)?.isCurrent == false) return;
    if (!context.reduceMotion && _here != i) {
      var from = _here;
      var r = from == null ? 0 : map.row(from);
      final box = _board.currentContext!.findRenderObject()! as RenderBox;
      final vertical = Scrollable.maybeOf(context, axis: Axis.vertical);
      final horizontal = RenderAbstractViewport.maybeOf(box);
      final viewport = horizontal == null
          ? null
          : RenderAbstractViewport.maybeOf(horizontal.parent);
      if (viewport != null) {
        final start = from == null ? map.hub(r) : map.gate(from);
        final visible = viewport.paintBounds.contains(
          MatrixUtils.transformPoint(box.getTransformTo(viewport), start),
        );
        // If the child scrolled far away, enter via the nearest junction.
        if (!visible) {
          from = null;
          r = map.row(i);
        }
      }
      if (viewport != null) {
        final gate = MatrixUtils.transformPoint(
          box.getTransformTo(viewport),
          map.gate(i),
        );
        if (gate.dy < 72 || gate.dy > viewport.paintBounds.bottom - 8) {
          final scroll = vertical!.position;
          final offset =
              scroll.pixels + gate.dy - viewport.paintBounds.height * .45;
          scroll.animateTo(
            offset.clamp(scroll.minScrollExtent, scroll.maxScrollExtent),
            duration: const Duration(milliseconds: 260),
            curve: Curves.easeOut,
          );
        }
      }
      final route = map.route(from, i, r).computeMetrics().first;
      setState(() {
        _target = i;
        _route = route;
      });
      _walk.duration = Duration(
        milliseconds: (680 + route.length * 1.5).round().clamp(780, 1600),
      );
      try {
        await _walk.forward(from: 0).orCancel;
      } on TickerCanceled {
        return;
      }
      if (!mounted) return;
    }
    setState(() {
      _here = i;
      _route = null;
      _target = null;
    });
    if (ModalRoute.of(context)?.isCurrent != false) widget.places[i].onTap();
  }

  @override
  Widget build(BuildContext context) {
    final night = Theme.of(context).brightness == Brightness.dark;
    final scaler = MediaQuery.textScalerOf(context);
    return LayoutBuilder(
      builder: (context, box) {
        final map = _layout = _Trail(
          box.maxWidth / widget.zoom,
          widget.places.length,
          scaler,
        );
        return SizedBox(
          height: map.height * widget.zoom,
          child: FittedBox(
            fit: BoxFit.fill,
            child: SizedBox(
              width: map.width,
              height: map.height,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(32),
                child: SizedBox(
                  key: _board,
                  height: map.height,
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: RepaintBoundary(
                          child: CustomPaint(painter: _Terrain(map, night)),
                        ),
                      ),
                      for (int i = 0; i < widget.places.length; i++)
                        Positioned(
                          left: map.center(i).dx - map.nodeWidth / 2,
                          top: map.center(i).dy - map.art / 2,
                          width: map.nodeWidth,
                          child: _Destination(
                            key: _keys[i],
                            place: widget.places[i],
                            size: map.art,
                            selected: _target == i,
                            onTap: () => _go(i, map),
                          ),
                        ),
                      Positioned(
                        top: 0,
                        left: 0,
                        child: IgnorePointer(
                          child: AnimatedBuilder(
                            animation: _walk,
                            builder: (context, child) {
                              final t = Curves.easeInOut.transform(
                                (_walk.value / .88).clamp(0, 1),
                              );
                              final distance = (_route?.length ?? 0) * t;
                              final tangent = _route?.getTangentForOffset(
                                distance,
                              );
                              final pos =
                                  tangent?.position ??
                                  (_here == null
                                      ? map.hub(0)
                                      : map.gate(_here!));
                              final step =
                                  math.sin(distance / 38 * math.pi * 2) *
                                  math.min(1.0, math.min(t, 1 - t) * 12);
                              return Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  if (_route != null && t < 1)
                                    for (int n = 1; n <= 4; n++)
                                      if (distance > 14 * n)
                                        Transform.translate(
                                          offset:
                                              _route!
                                                  .getTangentForOffset(
                                                    distance - 14 * n,
                                                  )!
                                                  .position -
                                              Offset(n.isEven ? 3 : 8, 6),
                                          child: Icon(
                                            Icons.pets_rounded,
                                            size: 11,
                                            color: const Color(
                                              0xff633318,
                                            ).withValues(alpha: .9 - n * .16),
                                          ),
                                        ),
                                  Transform.translate(
                                    offset: pos - const Offset(36, 64),
                                    child: RepaintBoundary(
                                      child: CustomPaint(
                                        key: const ValueKey('map-walker'),
                                        size: const Size(72, 72),
                                        painter: _Traveler(
                                          step,
                                          (tangent?.vector.dx ?? 1) < 0,
                                          map.width < 420 ? 0.85 : 1,
                                          widget.book,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Destination extends StatelessWidget {
  const _Destination({
    super.key,
    required this.place,
    required this.size,
    required this.selected,
    required this.onTap,
  });
  final _Place place;
  final double size;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final (done, total) = place.progress ?? (0, 0);
    return Semantics(
      button: true,
      label: place.title,
      hint: place.progress == null
          ? 'Buka permainan'
          : '$done dari $total pos selesai',
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(28),
          child: Column(
            children: [
              AnimatedScale(
                duration: context.reduceMotion
                    ? Duration.zero
                    : const Duration(milliseconds: 180),
                scale: selected ? 1.1 : 1,
                child: place.game == null
                    ? MapBuildingArt(kind: place.buildingKind, size: size)
                    : place.locked
                    ? Icon(Icons.lock_rounded, color: p.inkPrimary, size: size)
                    : switch (place.game!) {
                        Discovery.train => Icon(
                          Icons.train_rounded,
                          size: size,
                          color: const Color(0xffb04636),
                        ),
                        Discovery.traffic => Icon(
                          Icons.traffic_rounded,
                          size: size,
                          color: const Color(0xff324560),
                        ),
                        _ => WordPictureBadge(
                          word: place.game!.word,
                          size: size,
                        ),
                      },
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 5),
                decoration: BoxDecoration(
                  color: selected ? p.mangoAccent : p.elevatedSurface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: place.recommended
                        ? p.mangoShadow
                        : place.accentColor,
                    width: place.recommended ? 3 : 1.6,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x33032e31),
                      offset: Offset(0, 3),
                      blurRadius: 3,
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      place.title,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 15,
                        height: 1.15,
                        fontWeight: FontWeight.w900,
                        color: selected ? p.onMangoAccent : p.inkPrimary,
                      ),
                    ),
                    if (total > 0)
                      Wrap(
                        children: [
                          if (place.recommended)
                            Icon(
                              Icons.play_circle_fill_rounded,
                              size: 18,
                              color: p.mangoShadow,
                            ),
                          for (int j = 0; j < total; j++)
                            Icon(
                              j < done
                                  ? Icons.star_rounded
                                  : Icons.star_outline_rounded,
                              size: 18,
                              color: j < done ? p.mangoShadow : p.inkSecondary,
                            ),
                        ],
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Terrain extends CustomPainter {
  const _Terrain(this.map, this.night);
  final _Trail map;
  final bool night;
  @override
  void paint(Canvas canvas, Size size) {
    final brush = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final w = size.width, h = size.height;
    final sea = night ? const Color(0xff16445e) : const Color(0xff72d6d5);
    final bounds = Offset.zero & size;
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            sea,
            night ? const Color(0xff102b50) : const Color(0xff37aeba),
          ],
        ).createShader(bounds),
    );
    final rng = math.Random(17);
    for (var i = 0; i < w * h / 3000; i++) {
      final pt = Offset(rng.nextDouble() * w, rng.nextDouble() * h);
      canvas.drawArc(
        Rect.fromCenter(center: pt, width: 14, height: 7),
        .3,
        2.5,
        false,
        brush
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8
          ..color = Colors.white30,
      );
    }
    final land = Path();
    for (int i = 0; i < map.count; i++) {
      final c = map.center(i);
      land.addOval(
        Rect.fromCenter(
          center: c + Offset(0, map.art * .21),
          width: map.cell * .92,
          height: map.art * 1.25,
        ),
      );
    }
    for (final (width, color) in [
      (18.0, Colors.white38),
      (10.0, night ? const Color(0xffa27d57) : const Color(0xffffdc91)),
      (0.0, night ? const Color(0xff336658) : const Color(0xffa8d879)),
    ]) {
      canvas.drawPath(
        land,
        brush
          ..color = color
          ..style = (width == 0 ? PaintingStyle.fill : PaintingStyle.stroke)
          ..strokeWidth = width,
      );
    }
    for (int i = 0; i < map.count; i++) {
      final c = map.center(i);
      final sign = i.isEven ? -1 : 1;
      for (var j = 0; j < 3; j++) {
        final pos =
            c +
            Offset(
              sign * map.cell * (.26 + j * .055),
              map.art * (.23 - j * .05),
            );
        canvas.drawOval(
          Rect.fromCenter(
            center: pos + const Offset(0, 4),
            width: 20,
            height: 8,
          ),
          brush..color = Colors.black12,
        );
        canvas.drawCircle(
          pos,
          9,
          brush
            ..color = night ? const Color(0xff195444) : const Color(0xff389469),
        );
        canvas.drawCircle(
          pos - const Offset(1, 4),
          7,
          brush
            ..color = night ? const Color(0xff38846c) : const Color(0xff65bd68),
        );
        canvas.drawCircle(
          pos - const Offset(3, 6),
          2,
          brush..color = Colors.white38,
        );
      }
    }
    // Small boats, cascades and trees between islands, painted once at rest.
    for (int row = 0; row < map.rows - 1; row++) {
      final x = w * (row.isEven ? 0.74 : .24);
      final y = map.hub(row + 1).dy - 49;
      canvas.save();
      canvas.translate(x, y);
      final wood = brush
        ..style = PaintingStyle.fill
        ..color = const Color(0xff985034);
      if (row % 3 == 1) {
        for (int n = -1; n <= 1; n++) {
          canvas.drawOval(
            Rect.fromCenter(
              center: Offset(n * 14, -22 + n.abs() * 5),
              width: 28,
              height: 35,
            ),
            wood..color = const Color(0xff4a7868),
          );
          canvas.drawCircle(
            Offset(n * 13, -36),
            11,
            wood..color = const Color(0xff358259),
          );
        }
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(-9, -27, 18, 36),
            const Radius.circular(5),
          ),
          wood..color = const Color(0xff9ceaff),
        );
        for (int j = -1; j <= 1; j++) {
          canvas.drawCircle(Offset(j * 7, 8), 6, wood..color = Colors.white70);
        }
      } else {
        canvas.drawPath(
          Path()
            ..moveTo(-22, 0)
            ..lineTo(22, 0)
            ..lineTo(13, 9)
            ..lineTo(-14, 9)
            ..close(),
          wood,
        );
        canvas.drawLine(
          const Offset(0, -27),
          Offset.zero,
          wood..strokeWidth = 2,
        );
        canvas.drawPath(
          Path()
            ..moveTo(-2, -26)
            ..lineTo(-2, -3)
            ..lineTo(-18, -3)
            ..close(),
          wood..color = Colors.white,
        );
        canvas.drawPath(
          Path()
            ..moveTo(2, -21)
            ..lineTo(2, -3)
            ..lineTo(16, -3)
            ..close(),
          wood..color = const Color(0xffffb839),
        );
      }
      canvas.restore();
    }
    final paths = Path();
    for (int r = 0; r < map.rows; r++) {
      final hub = map.hub(r);
      if (r < map.rows - 1) {
        paths.moveTo(hub.dx, hub.dy);
        map.trunk(paths, r);
      }
      for (
        int i = r * map.columns;
        i < math.min((r + 1) * map.columns, map.count);
        i++
      ) {
        paths.moveTo(hub.dx, hub.dy);
        map.branch(paths, i);
      }
    }
    canvas.drawPath(
      paths,
      brush
        ..style = PaintingStyle.stroke
        ..color = night ? const Color(0xff806040) : const Color(0xffbc8950)
        ..strokeWidth = 20,
    );
    canvas.drawPath(
      paths,
      brush
        ..color = night ? const Color(0xffc19b68) : const Color(0xffffdf9c)
        ..strokeWidth = 15,
    );
    for (final metric in paths.computeMetrics()) {
      for (double d = 7; d < metric.length; d += 13) {
        canvas.drawCircle(
          metric.getTangentForOffset(d)!.position,
          2,
          brush
            ..style = PaintingStyle.fill
            ..color = const Color(0x887e542f),
        );
      }
    }
    for (int r = 0; r < map.rows - 1; r++) {
      final bridge = Path()..moveTo(map.hub(r).dx, map.hub(r).dy);
      map.trunk(bridge, r);
      final metric = bridge.computeMetrics().first;
      for (int j = -3; j <= 3; j++) {
        final center = metric
            .getTangentForOffset(metric.length * .73 + j * 7)!
            .position;
        canvas.drawLine(
          center - const Offset(11, 0),
          center + const Offset(11, 0),
          brush
            ..color = const Color(0xff93542e)
            ..strokeWidth = 6,
        );
        canvas.drawLine(
          center - const Offset(10, 1),
          center + const Offset(10, -1),
          brush
            ..color = const Color(0xffebb16b)
            ..strokeWidth = 4,
        );
      }
    }
    for (int r = 0; r < map.rows; r++) {
      canvas.drawCircle(map.hub(r), 14, brush..color = const Color(0xff996740));
      canvas.drawCircle(map.hub(r), 11, brush..color = const Color(0xffffedac));
      canvas.drawCircle(map.hub(r), 5, brush..color = const Color(0xffed9648));
    }
  }

  @override
  bool shouldRepaint(_Terrain old) =>
      old.night != night ||
      old.map.width != map.width ||
      old.map.rowHeight != map.rowHeight ||
      old.map.count != map.count;
}

class _Traveler extends CustomPainter {
  _Traveler(this.step, this.left, this.scale, AdventureBook book)
    : coat = book.equipped('Jaket'),
      hat = book.equipped('Topi'),
      bag = book.equipped('Tas'),
      companion = book.companion;
  final bool coat, hat, bag;
  final int companion;
  final double step, scale;
  final bool left;

  @override
  void paint(Canvas canvas, Size size) {
    final ink = Paint()..strokeCap = StrokeCap.round;
    const fur = Color(0xffa55a36),
        dark = Color(0xff562e28),
        cream = Color(0xffffda90);
    void oval(double x, double y, double w, double h, Color color) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x, y), width: w, height: h),
        ink
          ..color = color
          ..style = PaintingStyle.fill,
      );
    }

    void line(Offset a, Offset b, double width, Color color) {
      canvas.drawLine(
        a,
        b,
        ink
          ..strokeWidth = width
          ..color = color
          ..style = PaintingStyle.stroke,
      );
    }

    canvas.save();
    canvas.translate(36, 64);
    canvas.scale(left ? -scale : scale, scale);
    oval(0, 1, 36, 8, Colors.black26);
    final bob = -step.abs() * 2;
    final tail = Path()
      ..moveTo(-6, -13 + bob)
      ..cubicTo(-26, -1, -33, -13, -24, -19 + step * 3);
    canvas.drawPath(
      tail,
      ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..color = dark,
    );
    for (final side in [-1.0, 1.0]) {
      final hip = Offset(side * 4, -11 + bob);
      final foot = Offset(
        side * (5 + step * 8),
        -2 - math.max(0, side * step) * 5,
      );
      final knee = (hip + foot) / 2 + const Offset(2, 0);
      line(hip, knee, 6, fur);
      line(knee, foot, 5, dark);
      oval(foot.dx + 1, foot.dy, 10, 5, dark);
    }
    canvas.translate(0, bob);
    oval(0, -16, 23, 22, dark);
    if (bag) oval(-10, -16, 12, 16, const Color(0xffffb32f));
    oval(0, -16, 20, 19, coat ? const Color(0xff157aa9) : fur);
    oval(1, -15, 13, 15, cream);
    for (final side in [-1.0, 1.0]) {
      final paw = Offset(side * (13 - step * 4), -13 + side * step * 3);
      line(Offset(side * 8, -21), paw, 6, fur);
      oval(paw.dx, paw.dy, 6, 6, cream);
      oval(side * 18, -38, 15, 17, dark);
      oval(side * 18, -38, 12, 14, const Color(0xfff89c78));
    }
    line(
      const Offset(-9, -23),
      const Offset(9, -23),
      6,
      const Color(0xffe34936),
    );
    oval(0, -37, 40, 34, dark);
    oval(0, -37, 37, 31, fur);
    for (final side in [-1.0, 1.0]) {
      oval(side * 8, -37, 18, 20, cream);
      oval(side * 8 + 1, -37, 14, 16, const Color(0xff271622));
      oval(side * 8 + 3, -40, 5, 5, Colors.white);
      oval(side * 8 - 2, -34, 2, 2, Colors.white);
    }
    oval(0, -29, 12, 8, cream);
    oval(0, -31, 5, 3, dark);
    canvas.drawArc(
      const Rect.fromLTWH(-3, -31, 6, 5),
      .28,
      2.58,
      false,
      ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = dark,
    );
    oval(-4, -53, 13, 6, const Color(0xff287a48));
    oval(4, -55, 10, 7, const Color(0xff73be47));
    if (hat) {
      oval(0, -52, 38, 7, const Color(0xffbc6325));
      oval(0, -56, 26, 10, const Color(0xffffb934));
    }
    if (companion != 0) {
      final x = -24.0, y = -7 + step.abs() * 2;
      final color = companion == 1
          ? const Color(0xffffbe53)
          : const Color(0xfffef6e4);
      for (final d in [-4.0, 4.0]) {
        oval(x + d, y - 6, 5, companion == 1 ? 8 : 15, color);
      }
      oval(x, y, 17, 14, color);
      for (final d in [-3.0, 3.0]) {
        oval(x + d, y - 1, 3, 4, dark);
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Traveler old) =>
      step != old.step ||
      left != old.left ||
      scale != old.scale ||
      hat != old.hat ||
      bag != old.bag ||
      coat != old.coat ||
      companion != old.companion;
}
