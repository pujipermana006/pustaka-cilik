part of 'home_appliances_screen.dart';

// All drawing and hit testing use the same 400 × 300 coordinate system.
const _outlet = Offset(330, 134);
const _rest = Offset(245, 244);
const _fanCenter = Offset(123, 107);
const _dark = Color(0xff244451);
const _teal = Color(0xff13796f);
const _gold = Color(0xffffc53e);

class _PowerCordScene extends StatefulWidget {
  const _PowerCordScene({
    super.key,
    required this.appliance,
    required this.connected,
    required this.isOn,
    required this.onConnect,
    required this.onPower,
  });
  final _ApplianceSpec appliance;
  final bool connected;
  final bool isOn;
  final VoidCallback? onConnect;
  final VoidCallback? onPower;

  @override
  State<_PowerCordScene> createState() => _PowerCordSceneState();
}

class _PowerCordSceneState extends State<_PowerCordScene> {
  Offset? _drag;
  bool _selected = false;

  void _finish({bool cancel = false}) {
    final hit = !cancel && _drag != null && (_drag! - _outlet).distance <= 52;
    setState(() {
      _drag = null;
      _selected = false;
    });
    if (hit) widget.onConnect?.call();
  }

  @override
  Widget build(BuildContext context) {
    final id = widget.appliance.id;
    final power = switch (id) {
      _ApplianceId.fan => const Offset(123, 241),
      _ApplianceId.tv => const Offset(332, 241),
      _ => const Offset(330, 48),
    };
    final plug = widget.connected ? _outlet : _drag ?? _rest;
    return LayoutBuilder(
      builder: (context, box) {
        final scale = box.maxWidth / 400;
        Widget target(
          String key,
          Offset center,
          String label,
          VoidCallback? tap, {
          bool draggable = false,
        }) {
          final side = math.max(48.0, 70 * scale);
          return Positioned(
            key: ValueKey(key),
            left: center.dx * scale - side / 2,
            top: center.dy * scale - side / 2,
            width: side,
            height: side,
            child: Semantics(
              button: true,
              enabled: tap != null,
              label: label,
              child: RawGestureDetector(
                gestures: {
                  // Claim motion on the plug before the parent scroll view does.
                  if (draggable)
                    PanGestureRecognizer:
                        GestureRecognizerFactoryWithHandlers<
                          PanGestureRecognizer
                        >(PanGestureRecognizer.new, (pan) {
                          pan
                            ..gestureSettings = const DeviceGestureSettings(
                              touchSlop: 3,
                            )
                            ..dragStartBehavior = DragStartBehavior.down
                            ..onStart = (_) {
                              setState(() => _drag = _rest);
                            }
                            ..onUpdate = (event) {
                              final next =
                                  (_drag ?? _rest) + event.delta / scale;
                              setState(
                                () => _drag = Offset(
                                  next.dx.clamp(29, 371),
                                  next.dy.clamp(37, 264),
                                ),
                              );
                            }
                            ..onEnd = (_) {
                              _finish();
                            }
                            ..onCancel = () {
                              if (_drag != null) _finish(cancel: true);
                            };
                        }),
                },
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: tap,
                  child: MouseRegion(
                    cursor: draggable
                        ? SystemMouseCursors.grab
                        : tap != null
                        ? SystemMouseCursors.click
                        : SystemMouseCursors.basic,
                  ),
                ),
              ),
            ),
          );
        }

        return Stack(
          fit: StackFit.expand,
          children: [
            RepaintBoundary(
              child: CustomPaint(
                painter: _ApplianceScenePainter(id: id, isOn: widget.isOn),
              ),
            ),
            if (id == _ApplianceId.fan)
              Positioned(
                left: (_fanCenter.dx - 97) * scale,
                top: (_fanCenter.dy - 97) * scale,
                width: 194 * scale,
                height: 194 * scale,
                child: _Rotor(on: widget.isOn),
              ),
            CustomPaint(
              painter: _CordPainter(
                plug: plug,
                connected: widget.connected,
                active: _selected || _drag != null,
                power: power,
                id: id,
                on: widget.isOn,
              ),
            ),
            if (widget.onConnect != null) ...[
              target(
                'power-outlet',
                _outlet,
                'Stopkontak',
                _selected
                    ? () {
                        setState(() => _selected = false);
                        widget.onConnect?.call();
                      }
                    : null,
              ),
              target(
                'power-plug',
                plug,
                'Pilih steker kuning',
                () => setState(() => _selected = !_selected),
                draggable: true,
              ),
            ],
            if (widget.onPower != null)
              target(
                'scene-power',
                power,
                widget.isOn
                    ? 'Matikan ${widget.appliance.name}'
                    : widget.appliance.controllerLabel,
                widget.onPower,
              ),
          ],
        );
      },
    );
  }
}

Paint _fill(Color color) => Paint()..color = color;
Paint _line(Color color, double thickness) => _fill(color)
  ..style = PaintingStyle.stroke
  ..strokeWidth = thickness
  ..strokeCap = StrokeCap.round;
void _panel(
  Canvas c,
  Offset center,
  double w,
  double h,
  double radius,
  Color color, {
  Color edge = _dark,
}) {
  final rect = RRect.fromRectAndRadius(
    Rect.fromCenter(center: center, width: w, height: h),
    Radius.circular(radius),
  );
  c.drawRRect(rect.shift(const Offset(0, 3)), _fill(edge));
  c.drawRRect(rect, _fill(color));
  c.drawRRect(rect, _line(edge, 2.5));
}

void _drawStand(Canvas c, bool on) {
  _panel(c, const Offset(123, 203), 28, 72, 12, _teal);
  _panel(c, const Offset(123, 241), 148, 35, 17, const Color(0xff48bb9d));
  for (final dx in [85.0, 161.0]) {
    c.drawCircle(Offset(dx, 242), 5, _fill(on ? _gold : _teal));
  }
}

void _drawLamp(Canvas c, bool on) {
  _panel(c, const Offset(123, 188), 18, 115, 7, _teal);
  _panel(c, const Offset(123, 241), 146, 32, 16, const Color(0xff49b59f));
  const center = Offset(123, 114);
  if (on) {
    c.drawCircle(
      center,
      150,
      Paint()
        ..shader = const RadialGradient(
          colors: [Color(0xfffffdda), Color(0xaaffda46), Color(0x00ffdc55)],
        ).createShader(Rect.fromCircle(center: center, radius: 150)),
    );
    for (int i = 0; i < 12; i++) {
      final v = Offset.fromDirection(i * math.pi / 6);
      c.drawLine(
        center + v * 82,
        center + v * 94,
        _line(const Color(0xfffffbee), 6),
      );
    }
  }
  c.drawCircle(
    center,
    70,
    _fill(on ? const Color(0xfffff9c8) : const Color(0xffedf5f5)),
  );
  c.drawCircle(center, 70, _line(on ? const Color(0xffffbf40) : _dark, 3));
  c.drawArc(
    Rect.fromCircle(center: center, radius: 53),
    3.55,
    .85,
    false,
    _line(Colors.white, 9),
  );
  c.drawPath(
    Path()
      ..moveTo(109, 171)
      ..lineTo(100, 112)
      ..lineTo(113, 122)
      ..lineTo(124, 110)
      ..lineTo(136, 122)
      ..lineTo(147, 112)
      ..lineTo(136, 171),
    _line(on ? const Color(0xffffab0c) : const Color(0xff91aeb4), 4),
  );
  _panel(c, const Offset(123, 177), 60, 30, 9, _teal);
  c.drawLine(
    const Offset(101, 177),
    const Offset(145, 177),
    _line(const Color(0xff8fe0c2), 4),
  );
}

class _CordPainter extends CustomPainter {
  const _CordPainter({
    required this.plug,
    required this.connected,
    required this.active,
    required this.power,
    required this.id,
    required this.on,
  });
  final Offset plug, power;
  final _ApplianceId id;
  final bool connected, active, on;

  @override
  void paint(Canvas c, Size size) {
    c.scale(size.width / 400);
    final near = (plug - _outlet).distance <= 52;
    if (!connected) {
      if (active) {
        c.drawCircle(
          _outlet,
          50,
          _fill(near ? const Color(0xff69d994) : const Color(0xffffdf7d)),
        );
      } else {
        final path = Path()
          ..moveTo(252, 194)
          ..quadraticBezierTo(255, 150, 280, 142);
        c.drawPath(path, _line(_teal, 4));
        c.drawPath(
          Path()
            ..moveTo(267, 136)
            ..lineTo(281, 142)
            ..lineTo(276, 155),
          _line(_teal, 4),
        );
      }
    }
    _panel(c, _outlet, 78, 74, 16, const Color(0xfffffdf3));
    c.drawCircle(_outlet, 27, _fill(const Color(0xffdbe6e4)));
    c.drawCircle(_outlet, 27, _line(const Color(0xff89a4a7), 2));
    for (final dx in [-11.0, 11.0]) {
      c.drawCircle(_outlet + Offset(dx, 0), 5.3, _fill(_dark));
    }
    final start = id == _ApplianceId.tv
        ? const Offset(184, 217)
        : const Offset(164, 255);
    final cable = Path()
      ..moveTo(start.dx, start.dy)
      ..cubicTo(start.dx + 6, 292, plug.dx, 299, plug.dx, plug.dy + 19);
    c.drawPath(
      cable.shift(const Offset(1, 4)),
      _line(const Color(0x301f2528), 10),
    );
    c.drawPath(cable, _line(_dark, 10));
    c.drawPath(cable, _line(const Color(0xff547480), 4));

    final enabled = connected && !on;
    if (enabled) c.drawCircle(power, 32, _fill(const Color(0x99fff3a8)));
    if (id == _ApplianceId.lamp) {
      _panel(c, power, 62, 64, 12, Colors.white);
      _panel(
        c,
        power + Offset(0, on ? -6 : 6),
        36,
        34,
        6,
        on ? _teal : const Color(0xffd7e4e9),
      );
    } else {
      if (id == _ApplianceId.tv) _panel(c, power, 52, 86, 16, _dark);
      c.drawCircle(power, 21, _fill(_dark));
      c.drawCircle(
        power,
        18,
        _fill(
          on
              ? _teal
              : enabled
              ? _gold
              : const Color(0xffdae6e8),
        ),
      );
    }
    final point =
        power + Offset(0, id == _ApplianceId.lamp ? (on ? -6 : 6) : 0);
    final pen = _line(on ? Colors.white : _dark, 3);
    c.drawArc(
      Rect.fromCircle(center: point, radius: 9),
      -math.pi / 4,
      1.5 * math.pi,
      false,
      pen,
    );
    c.drawLine(point - const Offset(0, 11), point, pen);

    if (!connected) {
      c.drawCircle(
        plug,
        36,
        _fill(active ? const Color(0x90fff9d9) : const Color(0x60ffffff)),
      );
      for (final dx in [-11.0, 11.0]) {
        final tip = plug + Offset(dx, -29);
        c.drawLine(tip, tip + const Offset(0, 18), _line(_dark, 9));
        c.drawLine(
          tip,
          tip + const Offset(0, 18),
          _line(const Color(0xffdbe6e4), 4),
        );
      }
    }
    _panel(c, plug + const Offset(0, 20), 20, 16, 5, const Color(0xffea9736));
    _panel(c, plug, 48, 36, 10, _gold);
    for (final y in [-5.0, 3.0]) {
      c.drawLine(
        plug + Offset(-12, y),
        plug + Offset(12, y),
        _line(const Color(0xffb96a20), 3),
      );
    }
    if (connected) {
      c.drawCircle(_outlet + const Offset(34, -30), 14, _fill(_teal));
      c.drawPath(
        Path()
          ..moveTo(357, 104)
          ..lineTo(362, 109)
          ..lineTo(371, 99),
        _line(Colors.white, 3),
      );
    }
  }

  @override
  bool shouldRepaint(_CordPainter old) =>
      old.plug != plug ||
      old.active != active ||
      old.connected != connected ||
      old.on != on ||
      old.id != id;
}

class _Rotor extends StatefulWidget {
  const _Rotor({required this.on});
  final bool on;
  @override
  State<_Rotor> createState() => _RotorState();
}

class _RotorState extends State<_Rotor> with SingleTickerProviderStateMixin {
  late final Ticker _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_tick);
  }

  final _angle = ValueNotifier<double>(0);
  Duration _previous = Duration.zero;
  double _speed = 0;
  bool _reduce = false;
  ScrollPosition? _scroll;
  bool _visible = true;
  bool _pending = false;

  // Check only on scroll/layout changes, never poll on animation frames.
  void _checkVisibility() {
    if (_pending || (!_ticker.isActive && !widget.on)) return;
    _pending = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _pending = false;
      if (!mounted) return;
      final box = context.findRenderObject() as RenderBox;
      final viewport = RenderAbstractViewport.maybeOf(box);
      if (viewport == null || !box.attached || !box.hasSize) return;
      final bounds = MatrixUtils.transformRect(
        box.getTransformTo(viewport),
        box.paintBounds,
      );
      _visible = bounds.overlaps(viewport.paintBounds);
      _sync();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final scroll = Scrollable.maybeOf(context)?.position;
    if (_scroll != scroll) {
      _scroll?.removeListener(_checkVisibility);
      _scroll = scroll;
      _scroll?.addListener(_checkVisibility);
    }
    _reduce = context.reduceMotion;
    MediaQuery.sizeOf(context);
    _checkVisibility();
    _sync();
  }

  @override
  void didUpdateWidget(_Rotor old) {
    super.didUpdateWidget(old);
    if (old.on != widget.on) {
      _sync();
      _checkVisibility();
    }
  }

  void _sync() {
    if (_reduce || !_visible) {
      _ticker.stop();
      if (_reduce || !widget.on) _speed = 0;
    } else if (widget.on && !_ticker.isActive) {
      _previous = Duration.zero;
      _ticker.start();
    }
  }

  void _tick(Duration elapsed) {
    final dt = (elapsed - _previous).inMicroseconds / 1e6;
    _previous = elapsed;
    final target = widget.on ? 10.0 : 0.0;
    final acceleration = widget.on ? 14.0 : -9.0;
    final ramp = math.min(dt, (target - _speed) / acceleration);
    final next = (_speed + acceleration * ramp).clamp(0.0, 10.0);
    _angle.value =
        (_angle.value + (_speed + next) * .5 * ramp + target * (dt - ramp)) %
        (2 * math.pi);
    _speed = next;
    if (!widget.on && _speed < .001) _ticker.stop();
  }

  @override
  void dispose() {
    _scroll?.removeListener(_checkVisibility);
    _ticker.dispose();
    _angle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: DecoratedBox(
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: Color(0xffe9faf7),
        ),
        child: CustomPaint(
          foregroundPainter: _GuardPainter(widget.on),
          child: ValueListenableBuilder<double>(
            valueListenable: _angle,
            builder: (_, angle, child) => Transform.rotate(
              key: const ValueKey('fan-rotation'),
              angle: angle,
              child: child,
            ),
            child: const RepaintBoundary(
              child: CustomPaint(painter: _BladePainter(), size: Size.infinite),
            ),
          ),
        ),
      ),
    );
  }
}

class _BladePainter extends CustomPainter {
  const _BladePainter();
  @override
  void paint(Canvas c, Size size) {
    c.translate(size.width / 2, size.height / 2);
    c.scale(size.width / 194);
    final blade = Path()
      ..moveTo(-7, 0)
      ..cubicTo(-38, -29, -47, -78, -10, -83)
      ..cubicTo(20, -89, 57, -58, 38, -41)
      ..quadraticBezierTo(10, -28, 7, 0)
      ..close();
    final blue = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xff087ba1), Color(0xff47c9dc)],
        begin: Alignment.bottomLeft,
        end: Alignment.topRight,
      ).createShader(blade.getBounds());
    for (int i = 0; i < 3; i++) {
      c.drawPath(blade, blue);
      c.drawPath(blade, _line(const Color(0xff136e88), 2));
      c.drawArc(
        const Rect.fromLTWH(-27, -76, 55, 41),
        3.65,
        1.1,
        false,
        _line(const Color(0x99ffffff), 4),
      );
      c.rotate(math.pi * 2 / 3);
    }
  }

  @override
  bool shouldRepaint(_BladePainter old) => false;
}

class _GuardPainter extends CustomPainter {
  const _GuardPainter(this.on);
  final bool on;
  @override
  void paint(Canvas c, Size size) {
    c.translate(size.width / 2, size.height / 2);
    c.scale(size.width / 194);
    c.drawCircle(Offset.zero, 92, _line(_dark, 10));
    c.drawCircle(Offset.zero, 92, _line(_teal, 5));
    final wire = _line(const Color(0x7d315c67), 1.5);
    for (int i = 0; i < 20; i++) {
      c.drawLine(Offset.zero, Offset.fromDirection(i * math.pi / 10, 88), wire);
    }
    for (final r in [43.0, 68.0]) {
      c.drawCircle(Offset.zero, r, wire);
    }
    c.drawCircle(Offset.zero, 22, _fill(_dark));
    c.drawCircle(Offset.zero, 19, _fill(_teal));
    c.drawCircle(Offset.zero, 10, _fill(on ? _gold : Colors.white));
  }

  @override
  bool shouldRepaint(_GuardPainter old) => old.on != on;
}
