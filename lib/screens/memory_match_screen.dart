import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../services/foreground_timer.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/story_controls.dart';
import '../widgets/tarsius_mascot.dart';
import '../widgets/word_illustration.dart';

enum _MemoryTheme { fruits, animals, vehicles }

enum _MemoryLevel {
  easy(label: 'Mudah (6)', pairs: 3),
  medium(label: 'Sedang (8)', pairs: 4),
  fun(label: 'Seru (12)', pairs: 6);

  const _MemoryLevel({required this.label, required this.pairs});
  final String label;
  final int pairs;
}

class _CardSpec {
  const _CardSpec({
    required this.id,
    required this.label,
    required this.color,
    this.badge,
    this.busAudioKey,
  });

  final String id;
  final String label;
  final Color color;
  final String? badge;
  final String? busAudioKey;
}

class _MemoryTile {
  _MemoryTile({required this.uid, required this.spec});

  final int uid;
  final _CardSpec spec;
  bool isFaceUp = false;
  bool isMatched = false;
}

const Map<_MemoryTheme, List<_CardSpec>> _kThemeDecks = {
  _MemoryTheme.fruits: [
    _CardSpec(id: 'apel', label: 'Apel', color: Color(0xFFFF5A5F)),
    _CardSpec(id: 'pisang', label: 'Pisang', color: Color(0xFFFFC226)),
    _CardSpec(id: 'bintang', label: 'Bintang', color: Color(0xFFFF9F1C)),
    _CardSpec(id: 'bunga', label: 'Bunga', color: Color(0xFFFF7EB6)),
    _CardSpec(id: 'daun', label: 'Daun', color: Color(0xFF24B47E)),
    _CardSpec(id: 'awan', label: 'Awan', color: Color(0xFF2EA3F2)),
  ],
  _MemoryTheme.animals: [
    _CardSpec(id: 'kucing', label: 'Kucing', color: Color(0xFFFF8A4C)),
    _CardSpec(id: 'ikan', label: 'Ikan', color: Color(0xFF2EA3F2)),
    _CardSpec(id: 'kupu', label: 'Kupu-kupu', color: Color(0xFF8B6CF6)),
    _CardSpec(id: 'kumbang', label: 'Kumbang', color: Color(0xFFFF5A5F)),
    _CardSpec(id: 'kelinci', label: 'Kelinci', color: Color(0xFFFF7EB6)),
    _CardSpec(id: 'kura', label: 'Kura-kura', color: Color(0xFF24B47E)),
  ],
  _MemoryTheme.vehicles: [
    _CardSpec(
      id: 'tayo',
      label: 'Tayo',
      badge: '120',
      busAudioKey: 'bus_tayo',
      color: Color(0xFF2EA3F2),
    ),
    _CardSpec(
      id: 'lani',
      label: 'Lani',
      badge: '02',
      busAudioKey: 'bus_lani',
      color: Color(0xFFFFC226),
    ),
    _CardSpec(
      id: 'rogi',
      label: 'Rogi',
      badge: '1000',
      busAudioKey: 'bus_rogi',
      color: Color(0xFF24B47E),
    ),
    _CardSpec(
      id: 'gani',
      label: 'Gani',
      badge: '1339',
      busAudioKey: 'bus_gani',
      color: Color(0xFFFF5A5F),
    ),
    _CardSpec(id: 'kapal', label: 'Kapal', color: Color(0xFF0EA5E9)),
    _CardSpec(id: 'pesawat', label: 'Pesawat', color: Color(0xFF8B6CF6)),
  ],
};

class MemoryMatchScreen extends StatefulWidget {
  const MemoryMatchScreen({super.key, required this.controller});

  final AppController controller;

  @override
  State<MemoryMatchScreen> createState() => _MemoryMatchScreenState();
}

class _MemoryMatchScreenState extends State<MemoryMatchScreen> {
  final math.Random _rng = math.Random();

  _MemoryTheme _theme = _MemoryTheme.vehicles;
  _MemoryLevel _level = _MemoryLevel.easy;
  List<_MemoryTile> _tiles = [];
  int? _firstIndex;
  bool _isLocked = false;
  bool _isPeeking = false;
  int _moves = 0;
  int _matchedPairs = 0;
  ForegroundTimer? _flipBackTimer;
  ForegroundTimer? _peekTimer;
  String _feedback = 'Ketuk 2 kartu untuk mencari pasangan yang sama!';
  TarsiusMood _mood = TarsiusMood.happy;

  @override
  void initState() {
    super.initState();
    _level =
        _MemoryLevel.values[widget.controller.book
            .done('memory')
            .clamp(0, _MemoryLevel.values.length - 1)];
    _startNewRound(speakIntro: false);
  }

  @override
  void dispose() {
    _flipBackTimer?.cancel();
    _peekTimer?.cancel();
    super.dispose();
  }

  bool get _isRoundComplete => _matchedPairs == _level.pairs;

  void _startNewRound({bool speakIntro = true}) {
    _flipBackTimer?.cancel();
    _peekTimer?.cancel();

    final source = _kThemeDecks[_theme]!.take(_level.pairs).toList();
    final deck = <_MemoryTile>[];
    var uid = 0;
    for (final spec in source) {
      deck.add(_MemoryTile(uid: uid++, spec: spec));
      deck.add(_MemoryTile(uid: uid++, spec: spec));
    }
    deck.shuffle(_rng);

    setState(() {
      _tiles = deck;
      _firstIndex = null;
      _isLocked = false;
      _isPeeking = false;
      _moves = 0;
      _matchedPairs = 0;
      _mood = TarsiusMood.happy;
      _feedback = 'Ketuk 2 kartu untuk mencari pasangan yang sama!';
    });

    if (speakIntro) {
      widget.controller.speech.playGameAudio(
        'mem_intro',
        'Ayo cari pasangan kartu yang sama!',
      );
    }
  }

  void _peekCards() {
    if (_isLocked || _isPeeking || _isRoundComplete) return;
    _peekTimer?.cancel();
    setState(() {
      _isPeeking = true;
      _mood = TarsiusMood.speaking;
      _feedback = 'Ingat baik-baik letak gambarnya ya!';
    });
    _peekTimer = ForegroundTimer(const Duration(milliseconds: 1800), () {
      if (!mounted) return;
      setState(() {
        _isPeeking = false;
        _mood = TarsiusMood.calm;
        _feedback = 'Sekarang ketuk 2 kartu yang sama!';
      });
    });
  }

  void _onTileTap(int index) {
    if (_isLocked || _isPeeking) return;
    final tile = _tiles[index];
    if (tile.isFaceUp || tile.isMatched) return;

    setState(() {
      tile.isFaceUp = true;
    });

    // Speak the card name using Gemini TTS MP3
    widget.controller.speech.playGameAudio(
      'mem_${tile.spec.id}',
      tile.spec.label,
    );

    if (_firstIndex == null) {
      setState(() {
        _firstIndex = index;
        _mood = TarsiusMood.calm;
        _feedback = 'Itu ${tile.spec.label}! Cari satu lagi yang sama ya.';
      });
      return;
    }

    final firstIdx = _firstIndex!;
    final firstTile = _tiles[firstIdx];
    _moves++;

    if (firstTile.spec.id == tile.spec.id) {
      // Matched!
      setState(() {
        firstTile.isMatched = true;
        tile.isMatched = true;
        _firstIndex = null;
        _matchedPairs++;
        _mood = TarsiusMood.happy;
        if (_isRoundComplete) {
          _feedback =
              'Hore! Semua ${_level.pairs} pasangan ditemukan dalam $_moves langkah! Hebat sekali!';
        } else {
          _feedback = 'Cocok! Kamu menemukan pasangan ${tile.spec.label}!';
        }
      });

      if (_isRoundComplete) {
        widget.controller.reward('memory');
        widget.controller.speech.playClip(
          'sfx_lesson_done',
          'Hore! Semua pasangan kartu sudah ditemukan! Kamu hebat sekali!',
        );
      } else {
        widget.controller.speech.playClip(
          'sfx_correct',
          'Cocok! Pasangan ${tile.spec.label}!',
        );
      }
    } else {
      // Not matched — flip back gently after short delay
      setState(() {
        _isLocked = true;
        _firstIndex = null;
        _mood = TarsiusMood.calm;
        _feedback =
            '${firstTile.spec.label} dan ${tile.spec.label} belum sama. Ingat letaknya ya!';
      });
      _flipBackTimer?.cancel();
      _flipBackTimer = ForegroundTimer(const Duration(milliseconds: 850), () {
        if (!mounted) return;
        setState(() {
          firstTile.isFaceUp = false;
          tile.isFaceUp = false;
          _isLocked = false;
        });
      });
    }
  }

  void _selectTheme(_MemoryTheme theme) {
    if (theme == _theme) return;
    _theme = theme;
    _startNewRound(speakIntro: false);
  }

  void _selectLevel(_MemoryLevel level) {
    if (level == _level) return;
    _level = level;
    _startNewRound(speakIntro: false);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return TropicalWorldBackdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          leading: Padding(
            padding: const EdgeInsets.all(6),
            child: IconButton(
              tooltip: 'Kembali ke Peta Pulau',
              icon: const Icon(Icons.arrow_back_rounded, size: 28),
              onPressed: () {
                widget.controller.speech.stop();
                Navigator.of(context).pop();
              },
            ),
          ),
          title: const Text('Rumah Kartu Memori', maxLines: 2),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: StatusTag(
                label: '$_matchedPairs/${_level.pairs} Pasang',
                icon: Icons.style_rounded,
                emphasized: _isRoundComplete,
              ),
            ),
          ],
        ),
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final pad = constraints.maxWidth >= 640 ? 28.0 : 14.0;
              final crossAxisCount = _level == _MemoryLevel.easy
                  ? 3
                  : (constraints.maxWidth >= 560 ? 4 : 3);

              return SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(pad, 8, pad, 36),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 960),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Theme switcher
                        StoryModes(
                          children: [
                            StoryActionButton(
                              label: 'Bus & Kendaraan',
                              icon: Icons.directions_bus_rounded,
                              variant: _theme == _MemoryTheme.vehicles
                                  ? StoryButtonVariant.ocean
                                  : StoryButtonVariant.secondary,
                              onPressed: () =>
                                  _selectTheme(_MemoryTheme.vehicles),
                            ),
                            StoryActionButton(
                              label: 'Hewan Lucu',
                              icon: Icons.pets_rounded,
                              variant: _theme == _MemoryTheme.animals
                                  ? StoryButtonVariant.coral
                                  : StoryButtonVariant.secondary,
                              onPressed: () =>
                                  _selectTheme(_MemoryTheme.animals),
                            ),
                            StoryActionButton(
                              label: 'Buah & Alam',
                              icon: Icons.eco_rounded,
                              variant: _theme == _MemoryTheme.fruits
                                  ? StoryButtonVariant.jungle
                                  : StoryButtonVariant.secondary,
                              onPressed: () =>
                                  _selectTheme(_MemoryTheme.fruits),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        // Level switcher
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          alignment: WrapAlignment.center,
                          children: [
                            for (final lvl in _MemoryLevel.values)
                              ChoiceChip(
                                label: Text(
                                  lvl.label,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                selected: _level == lvl,
                                onSelected: (_) => _selectLevel(lvl),
                              ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Main board card
                        Container(
                          padding: const EdgeInsets.all(18),
                          decoration: AppTheme.paper(palette),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // Tarsius guide + controls
                              Row(
                                children: [
                                  TarsiusMascot(size: 56, mood: _mood),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Langkah: $_moves',
                                          style: Theme.of(
                                            context,
                                          ).textTheme.titleMedium,
                                        ),
                                        const SizedBox(height: 2),
                                        Semantics(
                                          liveRegion: true,
                                          child: Text(
                                            _feedback,
                                            style: Theme.of(
                                              context,
                                            ).textTheme.bodyMedium,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),

                              // Card Grid
                              GridView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: _tiles.length,
                                gridDelegate:
                                    SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: crossAxisCount,
                                      crossAxisSpacing: 12,
                                      mainAxisSpacing: 12,
                                      childAspectRatio: 0.92,
                                    ),
                                itemBuilder: (context, index) {
                                  final tile = _tiles[index];
                                  final showFront =
                                      tile.isFaceUp ||
                                      tile.isMatched ||
                                      _isPeeking;
                                  return _MemoryCardWidget(
                                    key: ValueKey('memory-card-$index'),
                                    tile: tile,
                                    showFront: showFront,
                                    onTap: () => _onTileTap(index),
                                  );
                                },
                              ),
                              const SizedBox(height: 18),

                              // Action buttons
                              Wrap(
                                spacing: 10,
                                runSpacing: 10,
                                alignment: WrapAlignment.center,
                                children: [
                                  StoryActionButton(
                                    label: 'Intip Sebentar',
                                    icon: Icons.visibility_rounded,
                                    variant: StoryButtonVariant.accent,
                                    onPressed: (_isPeeking || _isRoundComplete)
                                        ? null
                                        : _peekCards,
                                  ),
                                  StoryActionButton(
                                    label: _isRoundComplete
                                        ? 'Main Lagi!'
                                        : 'Acak Ulang',
                                    icon: Icons.refresh_rounded,
                                    variant: _isRoundComplete
                                        ? StoryButtonVariant.jungle
                                        : StoryButtonVariant.secondary,
                                    onPressed: () =>
                                        _startNewRound(speakIntro: true),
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
            },
          ),
        ),
      ),
    );
  }
}

class _MemoryCardWidget extends StatelessWidget {
  const _MemoryCardWidget({
    super.key,
    required this.tile,
    required this.showFront,
    required this.onTap,
  });

  final _MemoryTile tile;
  final bool showFront;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final spec = tile.spec;

    return Semantics(
      button: true,
      label: showFront ? 'Kartu ${spec.label}' : 'Kartu tertutup',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: AnimatedContainer(
            duration: context.reduceMotion
                ? Duration.zero
                : const Duration(milliseconds: 200),
            curve: Curves.easeOutBack,
            decoration: BoxDecoration(
              color: showFront
                  ? (tile.isMatched
                        ? spec.color.withValues(alpha: 0.16)
                        : Colors.white)
                  : palette.oceanBlue,
              gradient: showFront
                  ? null
                  : const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xff258ba1), Color(0xff24537f)],
                    ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: tile.isMatched
                    ? const Color(0xFF24B47E)
                    : (showFront ? spec.color : palette.oceanShadow),
                width: tile.isMatched ? 3.5 : 2.6,
              ),
              boxShadow: [
                BoxShadow(
                  color: showFront
                      ? spec.color.withValues(alpha: 0.28)
                      : palette.oceanShadow,
                  offset: const Offset(0, 5),
                  blurRadius: 0,
                ),
              ],
            ),
            child: showFront
                ? Stack(
                    children: [
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(8, 8, 8, 6),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Expanded(
                                child: Center(
                                  child: AspectRatio(
                                    aspectRatio: 1.25,
                                    child:
                                        spec.badge == null && spec.id != 'awan'
                                        ? Image.asset(
                                            WordPictureBadge.assetFor(spec.id),
                                            fit: BoxFit.contain,
                                            excludeFromSemantics: true,
                                          )
                                        : RepaintBoundary(
                                            child: CustomPaint(
                                              isComplex: true,
                                              painter: _MemoryCardArtPainter(
                                                spec: spec,
                                              ),
                                            ),
                                          ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                spec.badge != null
                                    ? '${spec.label} ${spec.badge}'
                                    : spec.label,
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontWeight: FontWeight.w900,
                                  fontSize: 14,
                                  color: palette.inkPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (tile.isMatched)
                        const Positioned(
                          top: 6,
                          right: 6,
                          child: Icon(
                            Icons.star_rounded,
                            color: Color(0xFFFFC226),
                            size: 22,
                          ),
                        ),
                    ],
                  )
                : Center(
                    child: Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.22),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.explore_rounded,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

class _MemoryCardArtPainter extends CustomPainter {
  const _MemoryCardArtPainter({required this.spec});

  final _CardSpec spec;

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

    switch (spec.id) {
      case 'tayo':
        _drawBus(
          canvas,
          w,
          h,
          bodyColor: const Color(0xFF2EA3F2),
          stripeColor: const Color(0xFFFFE066),
          number: '120',
        );
      case 'lani':
        _drawBus(
          canvas,
          w,
          h,
          bodyColor: const Color(0xFFFFC226),
          stripeColor: const Color(0xFFFF7EB6),
          number: '02',
          hasEyelashes: true,
          hasRosyCheeks: true,
        );
      case 'rogi':
        _drawBus(
          canvas,
          w,
          h,
          bodyColor: const Color(0xFF24B47E),
          stripeColor: const Color(0xFFFFC226),
          number: '1000',
          hasSportyBrows: true,
        );
      case 'gani':
        _drawBus(
          canvas,
          w,
          h,
          bodyColor: const Color(0xFFFF5A5F),
          stripeColor: const Color(0xFFFFE066),
          number: '1339',
        );
      case 'awan':
        _drawCloud(canvas, w, h);
    }
  }

  void _drawBus(
    Canvas canvas,
    double w,
    double h, {
    required Color bodyColor,
    required Color stripeColor,
    required String number,
    bool hasEyelashes = false,
    bool hasRosyCheeks = false,
    bool hasSportyBrows = false,
  }) {
    final s = _stroke((w * 0.026).clamp(1.8, 3.0));
    final thin = _stroke((w * 0.018).clamp(1.3, 2.2));

    // Roof number sign box
    final roof = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.30, h * 0.08, w * 0.40, h * 0.16),
      Radius.circular(w * 0.05),
    );
    canvas.drawRRect(roof, Paint()..color = Colors.white);
    canvas.drawRRect(roof, s);

    final numPainter = TextPainter(
      text: TextSpan(
        text: number,
        style: TextStyle(
          color: const Color(0xFF2B221A),
          fontSize: (w * 0.11).clamp(9.0, 15.0),
          fontWeight: FontWeight.w900,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    numPainter.paint(
      canvas,
      Offset(
        roof.center.dx - numPainter.width / 2,
        roof.center.dy - numPainter.height / 2,
      ),
    );

    // Main rounded bus body
    final body = RRect.fromRectAndCorners(
      Rect.fromLTWH(w * 0.08, h * 0.21, w * 0.84, h * 0.62),
      topLeft: Radius.circular(w * 0.16),
      topRight: Radius.circular(w * 0.11),
      bottomLeft: Radius.circular(w * 0.08),
      bottomRight: Radius.circular(w * 0.08),
    );
    canvas.drawRRect(body, Paint()..color = bodyColor);

    // Signature side stripe clipped inside body
    canvas.save();
    canvas.clipRRect(body);
    canvas.drawRect(
      Rect.fromLTWH(w * 0.08, h * 0.60, w * 0.84, h * 0.11),
      Paint()..color = stripeColor,
    );
    canvas.restore();
    canvas.drawRRect(body, s);

    // Front windshield (left side) & side passenger window (right side)
    final frontWin = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.13, h * 0.28, w * 0.42, h * 0.30),
      Radius.circular(w * 0.06),
    );
    canvas.drawRRect(frontWin, Paint()..color = const Color(0xFFE0F7FF));
    canvas.drawRRect(frontWin, s);

    final sideWin = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.61, h * 0.29, w * 0.25, h * 0.26),
      Radius.circular(w * 0.05),
    );
    canvas.drawRRect(sideWin, Paint()..color = const Color(0xFFE0F7FF));
    canvas.drawRRect(sideWin, s);

    // Expressive cartoon eyes inside front windshield
    final leftEye = Offset(w * 0.25, h * 0.43);
    final rightEye = Offset(w * 0.43, h * 0.43);
    final eyeR = w * 0.068;

    for (final eye in [leftEye, rightEye]) {
      canvas.drawCircle(eye, eyeR, Paint()..color = Colors.white);
      canvas.drawCircle(eye, eyeR, thin);
      canvas.drawCircle(
        Offset(eye.dx - eyeR * 0.15, eye.dy + eyeR * 0.05),
        eyeR * 0.56,
        Paint()..color = const Color(0xFF2B221A),
      );
      canvas.drawCircle(
        Offset(eye.dx - eyeR * 0.32, eye.dy - eyeR * 0.22),
        eyeR * 0.22,
        Paint()..color = Colors.white,
      );
    }

    // Lani's cute eyelashes & rosy cheeks
    if (hasEyelashes) {
      for (final eye in [leftEye, rightEye]) {
        canvas.drawLine(
          Offset(eye.dx - eyeR * 0.6, eye.dy - eyeR * 0.85),
          Offset(eye.dx - eyeR * 1.1, eye.dy - eyeR * 1.25),
          thin,
        );
        canvas.drawLine(
          Offset(eye.dx + eyeR * 0.6, eye.dy - eyeR * 0.85),
          Offset(eye.dx + eyeR * 1.1, eye.dy - eyeR * 1.25),
          thin,
        );
      }
    }
    if (hasRosyCheeks) {
      final blush = Paint()
        ..color = const Color(0xFFFF7EB6).withValues(alpha: 0.55);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(w * 0.19, h * 0.62),
          width: w * 0.10,
          height: h * 0.06,
        ),
        blush,
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(w * 0.49, h * 0.62),
          width: w * 0.10,
          height: h * 0.06,
        ),
        blush,
      );
    }

    // Rogi's energetic sporty brows
    if (hasSportyBrows) {
      canvas.drawLine(
        Offset(leftEye.dx - eyeR, leftEye.dy - eyeR * 1.25),
        Offset(leftEye.dx + eyeR * 0.65, leftEye.dy - eyeR * 0.95),
        s,
      );
      canvas.drawLine(
        Offset(rightEye.dx - eyeR * 0.65, rightEye.dy - eyeR * 0.95),
        Offset(rightEye.dx + eyeR, rightEye.dy - eyeR * 1.25),
        s,
      );
    }

    // Cheerful smile & round glowing headlights
    final smile = Path()
      ..moveTo(w * 0.23, h * 0.65)
      ..quadraticBezierTo(w * 0.34, h * 0.74, w * 0.45, h * 0.65);
    canvas.drawPath(smile, s);

    for (final hx in [w * 0.15, w * 0.53]) {
      final hl = Offset(hx, h * 0.68);
      canvas.drawCircle(
        hl,
        w * 0.042,
        Paint()..color = const Color(0xFFFFF3B0),
      );
      canvas.drawCircle(hl, w * 0.042, thin);
    }

    // Bumper
    final bumper = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.05, h * 0.75, w * 0.90, h * 0.09),
      Radius.circular(w * 0.04),
    );
    canvas.drawRRect(bumper, Paint()..color = const Color(0xFFCBD5E1));
    canvas.drawRRect(bumper, s);

    // Wheels
    final wheelR = w * 0.105;
    for (final cx in [w * 0.28, w * 0.73]) {
      final c = Offset(cx, h * 0.84);
      canvas.drawCircle(c, wheelR, Paint()..color = const Color(0xFF334155));
      canvas.drawCircle(c, wheelR, s);
      canvas.drawCircle(c, wheelR * 0.45, Paint()..color = Colors.white);
      canvas.drawCircle(c, wheelR * 0.45, thin);
    }
  }

  void _drawCloud(Canvas canvas, double w, double h) {
    final s = _stroke(2.2);
    final p = Paint()..color = const Color(0xFF9BE0FF);
    canvas.drawCircle(Offset(w * 0.34, h * 0.56), w * 0.16, p);
    canvas.drawCircle(Offset(w * 0.52, h * 0.44), w * 0.20, p);
    canvas.drawCircle(Offset(w * 0.68, h * 0.56), w * 0.15, p);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.20, h * 0.52, w * 0.60, h * 0.22),
        Radius.circular(w * 0.10),
      ),
      p,
    );
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(w * 0.52, h * 0.44),
        width: w * 0.40,
        height: w * 0.40,
      ),
      math.pi,
      math.pi,
      false,
      s,
    );
  }

  @override
  bool shouldRepaint(covariant _MemoryCardArtPainter oldDelegate) =>
      oldDelegate.spec.id != spec.id;
}
