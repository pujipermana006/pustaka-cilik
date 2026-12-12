import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/alphabet_data.dart';
import '../models/alphabet_strokes.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/story_controls.dart';
import '../widgets/tarsius_mascot.dart';

class AlphabetTracingScreen extends StatefulWidget {
  const AlphabetTracingScreen({
    super.key,
    required this.controller,
  });

  final AppController controller;

  @override
  State<AlphabetTracingScreen> createState() => _AlphabetTracingScreenState();
}

class _AlphabetTracingScreenState extends State<AlphabetTracingScreen>
    with SingleTickerProviderStateMixin {
  int _selectedIndex = 0;
  int _crayonIndex = 0;

  // Guided stroke-order state
  int _activeStrokeIndex = 0;
  int _reachedNodeIndex = -1;
  bool _isDraggingActiveStroke = false;
  bool _isTouchingCanvas = false;
  bool _letterCompleted = false;
  Offset? _livePointerPos;
  Timer? _autoNextTimer;

  final Set<String> _tracedLetterKeys = <String>{};
  TarsiusMood _mood = TarsiusMood.happy;
  String? _statusMessage;

  late final AnimationController _demoController;
  bool _showingDemo = false;

  AlphabetLetter get _letter => AlphabetCatalog.letters[_selectedIndex];
  LetterStrokeGuide get _guide => AlphabetStrokeGuides.forLetter(_letter.key);

  @override
  void initState() {
    super.initState();
    _demoController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed && mounted) {
          setState(() => _showingDemo = false);
        }
      });
    // Speak immediately inside the navigation tap gesture so mobile Web audio plays reliably.
    widget.controller.speech.playAlphabet(
      _letter.key,
      '${_letter.upper} untuk ${_letter.word}',
    );
  }

  @override
  void dispose() {
    _autoNextTimer?.cancel();
    _demoController.dispose();
    super.dispose();
  }

  void _speakCurrent() {
    setState(() => _mood = TarsiusMood.speaking);
    widget.controller.speech.playAlphabet(
      _letter.key,
      '${_letter.upper} untuk ${_letter.word}',
    );
  }

  void _selectLetter(int index) {
    _autoNextTimer?.cancel();
    _demoController.stop();
    setState(() {
      _selectedIndex = index;
      _activeStrokeIndex = 0;
      _reachedNodeIndex = -1;
      _isDraggingActiveStroke = false;
      _isTouchingCanvas = false;
      _letterCompleted = false;
      _livePointerPos = null;
      _showingDemo = false;
      _statusMessage = null;
      _mood = TarsiusMood.happy;
    });
    _speakCurrent();
  }

  void _resetCurrentLetter() {
    _autoNextTimer?.cancel();
    _demoController.stop();
    setState(() {
      _activeStrokeIndex = 0;
      _reachedNodeIndex = -1;
      _isDraggingActiveStroke = false;
      _isTouchingCanvas = false;
      _letterCompleted = false;
      _livePointerPos = null;
      _showingDemo = false;
      _statusMessage = null;
      _mood = TarsiusMood.calm;
    });
  }

  void _playStrokeDemo() {
    if (_letterCompleted) {
      _resetCurrentLetter();
    }
    setState(() => _showingDemo = true);
    _demoController.forward(from: 0);
  }

  List<Offset> _scaledStroke(List<Offset> normPoints, Size size) {
    return normPoints
        .map((p) => Offset(p.dx * size.width, p.dy * size.height))
        .toList();
  }

  void _handlePointerDown(Offset localPos, Size canvasSize) {
    if (_letterCompleted) return;
    final stroke = _scaledStroke(_guide.strokes[_activeStrokeIndex], canvasSize);
    final nextIndex = _reachedNodeIndex + 1;

    setState(() {
      _isTouchingCanvas = true;
      _showingDemo = false;
    });

    // Accept touching either the next unreached node (or current reached node to resume smoothly).
    final targetNode = stroke[nextIndex.clamp(0, stroke.length - 1)];
    final resumeNode = _reachedNodeIndex >= 0 ? stroke[_reachedNodeIndex] : null;

    if ((localPos - targetNode).distance <= 64) {
      if (nextIndex == stroke.length - 1) {
        _completeCurrentStroke();
      } else {
        setState(() {
          _isDraggingActiveStroke = true;
          _reachedNodeIndex = nextIndex;
          _livePointerPos = localPos;
          _statusMessage = null;
        });
      }
    } else if (resumeNode != null && (localPos - resumeNode).distance <= 64) {
      setState(() {
        _isDraggingActiveStroke = true;
        _livePointerPos = localPos;
        _statusMessage = null;
      });
    } else {
      setState(() {
        _statusMessage =
            'Sentuh lingkaran bernomor ${nextIndex + 1} lalu geser mengikuti panah ya!';
        _mood = TarsiusMood.calm;
      });
    }
  }

  void _handlePointerMove(Offset localPos, Size canvasSize) {
    if (!_isDraggingActiveStroke || _letterCompleted) return;
    final stroke = _scaledStroke(_guide.strokes[_activeStrokeIndex], canvasSize);
    final nextNodeIdx = _reachedNodeIndex + 1;

    setState(() {
      _livePointerPos = localPos;
    });

    if (nextNodeIdx < stroke.length) {
      final targetNode = stroke[nextNodeIdx];
      if ((localPos - targetNode).distance <= 58) {
        if (nextNodeIdx == stroke.length - 1) {
          _completeCurrentStroke();
        } else {
          setState(() {
            _reachedNodeIndex = nextNodeIdx;
          });
        }
      }
    }
  }

  void _handlePointerUp() {
    if (!_isTouchingCanvas) return;
    setState(() {
      _isTouchingCanvas = false;
      _isDraggingActiveStroke = false;
      _livePointerPos = null;
    });
  }

  void _completeCurrentStroke() {
    final totalStrokes = _guide.strokes.length;
    if (_activeStrokeIndex < totalStrokes - 1) {
      setState(() {
        _activeStrokeIndex += 1;
        _reachedNodeIndex = -1;
        _isDraggingActiveStroke = false;
        _livePointerPos = null;
        _mood = TarsiusMood.happy;
        _statusMessage =
            'Bagus! Sekarang lanjut Goresan ${_activeStrokeIndex + 1} dari $totalStrokes.';
      });
    } else {
      setState(() {
        _activeStrokeIndex = totalStrokes;
        _reachedNodeIndex = -1;
        _isDraggingActiveStroke = false;
        _isTouchingCanvas = false;
        _livePointerPos = null;
        _letterCompleted = true;
        _tracedLetterKeys.add(_letter.key);
        _mood = TarsiusMood.happy;
        _statusMessage =
            'Hore! Huruf ${_letter.upper} (${_letter.word}) selesai! Melanjutkan ke huruf berikutnya...';
      });
      widget.controller.speech.playClip(
        'sfx_correct',
        'Hore, tepat sekali! Hebat!',
      );
      _autoNextTimer?.cancel();
      _autoNextTimer = Timer(const Duration(milliseconds: 1950), () {
        if (mounted && _letterCompleted) {
          final next = (_selectedIndex + 1) % AlphabetCatalog.letters.length;
          _selectLetter(next);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final letter = _letter;
    final guide = _guide;
    final crayons = [
      palette.junglePrimary,
      palette.oceanBlue,
      palette.coralRed,
      palette.berryPurple,
      palette.mangoShadow,
    ];
    final activeCrayon = crayons[_crayonIndex % crayons.length];

    final currentHint = _letterCompleted
        ? 'Semua ${guide.strokes.length} goresan huruf ${letter.upper} sudah selesai!'
        : 'Ini huruf ${letter.upper} (${letter.word}) • Goresan ${_activeStrokeIndex + 1}/${guide.strokes.length}: ${guide.stepHints[_activeStrokeIndex]}';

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
          title: const Text('Taman Alfabet & Tracing'),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: StatusTag(
                label: '${_tracedLetterKeys.length}/26 Bintang',
                icon: Icons.star_rounded,
                emphasized: _tracedLetterKeys.isNotEmpty,
              ),
            ),
          ],
        ),
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final pad = constraints.maxWidth >= 640 ? 28.0 : 16.0;
              return SingleChildScrollView(
                physics: _isTouchingCanvas
                    ? const NeverScrollableScrollPhysics()
                    : null,
                padding: EdgeInsets.fromLTRB(pad, 8, pad, 36),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 960),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Guided tracing studio card
                        Container(
                          padding: const EdgeInsets.all(22),
                          decoration: BoxDecoration(
                            color: palette.elevatedSurface,
                            borderRadius:
                                BorderRadius.circular(AppTheme.cardRadius),
                            border: Border.all(
                              color: palette.oceanBlue,
                              width: 2.6,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: palette.oceanShadow,
                                offset: const Offset(0, 6),
                                blurRadius: 0,
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Wrap(
                                spacing: 14,
                                runSpacing: 12,
                                alignment: WrapAlignment.spaceBetween,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      TarsiusMascot(
                                        size: 64,
                                        mood: _mood,
                                        onTap: _speakCurrent,
                                      ),
                                      const SizedBox(width: 12),
                                      Container(
                                        width: 56,
                                        height: 56,
                                        decoration: BoxDecoration(
                                          color: letter.bgColor,
                                          borderRadius:
                                              BorderRadius.circular(18),
                                          border: Border.all(
                                            color: letter.accentColor
                                                .withValues(alpha: 0.45),
                                            width: 2.2,
                                          ),
                                        ),
                                        child: Icon(
                                          letter.icon,
                                          size: 32,
                                          color: letter.accentColor,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Huruf ${letter.upper} untuk ${letter.word}',
                                            style: Theme.of(context)
                                                .textTheme
                                                .headlineMedium,
                                          ),
                                          const SizedBox(height: 4),
                                          GestureDetector(
                                            onTap: _speakCurrent,
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 10,
                                                vertical: 4,
                                              ),
                                              decoration: BoxDecoration(
                                                color: palette.oceanBlue
                                                    .withValues(alpha: 0.14),
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Icon(
                                                    Icons.volume_up_rounded,
                                                    size: 16,
                                                    color: palette.oceanBlue,
                                                  ),
                                                  const SizedBox(width: 6),
                                                  Text(
                                                    'Suara: "${letter.upper} untuk ${letter.word}"',
                                                    style: TextStyle(
                                                      fontSize: 13.5,
                                                      fontWeight:
                                                          FontWeight.w800,
                                                      color: palette.oceanBlue,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: [
                                      StoryActionButton(
                                        label: 'Dengar',
                                        icon: Icons.volume_up_rounded,
                                        variant: StoryButtonVariant.ocean,
                                        onPressed: _speakCurrent,
                                      ),
                                      StoryActionButton(
                                        label: 'Contoh Goresan',
                                        icon: Icons.play_circle_rounded,
                                        variant: StoryButtonVariant.secondary,
                                        onPressed: _playStrokeDemo,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              // Step-by-step active stroke guidance bar
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: _letterCompleted
                                      ? palette.junglePrimary
                                          .withValues(alpha: 0.16)
                                      : palette.warmSurface,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: _letterCompleted
                                        ? palette.junglePrimary
                                        : palette.mangoShadow,
                                    width: 2,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      _letterCompleted
                                          ? Icons.star_rounded
                                          : Icons.route_rounded,
                                      color: _letterCompleted
                                          ? palette.junglePrimary
                                          : palette.mangoShadow,
                                      size: 24,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        currentHint,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 18),
                              // Guided Node-by-Node Tracing Board
                              Center(
                                child: ConstrainedBox(
                                  constraints:
                                      const BoxConstraints(maxWidth: 420),
                                  child: AspectRatio(
                                    aspectRatio: 1.0,
                                    child: LayoutBuilder(
                                      builder: (context, box) {
                                        final canvasSize = Size(
                                          box.maxWidth,
                                          box.maxHeight,
                                        );
                                        return ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(28),
                                          child: Listener(
                                            behavior: HitTestBehavior.opaque,
                                            onPointerDown: (e) =>
                                                _handlePointerDown(
                                              e.localPosition,
                                              canvasSize,
                                            ),
                                            onPointerMove: (e) =>
                                                _handlePointerMove(
                                              e.localPosition,
                                              canvasSize,
                                            ),
                                            onPointerUp: (_) =>
                                                _handlePointerUp(),
                                            onPointerCancel: (_) =>
                                                _handlePointerUp(),
                                            child: Container(
                                              decoration: BoxDecoration(
                                                color: palette.paperBackground,
                                                borderRadius:
                                                    BorderRadius.circular(28),
                                                border: Border.all(
                                                  color: _letterCompleted
                                                      ? palette.junglePrimary
                                                      : palette.controlBorder,
                                                  width: 3,
                                                ),
                                              ),
                                              child: RepaintBoundary(
                                                child: AnimatedBuilder(
                                                  animation: _demoController,
                                                  builder: (context, _) {
                                                    return CustomPaint(
                                                      size: canvasSize,
                                                      painter:
                                                          _GuidedStrokePainter(
                                                        guide: guide,
                                                        activeStrokeIndex:
                                                            _activeStrokeIndex,
                                                        reachedNodeIndex:
                                                            _reachedNodeIndex,
                                                        livePointerPos:
                                                            _livePointerPos,
                                                        strokeColor: activeCrayon,
                                                        trackColor: palette
                                                            .controlBorder
                                                            .withValues(
                                                          alpha: 0.45,
                                                        ),
                                                        startNodeColor:
                                                            palette.junglePrimary,
                                                        nextNodeColor:
                                                            palette.mangoAccent,
                                                        lineColor: palette
                                                            .controlBorder
                                                            .withValues(
                                                          alpha: 0.50,
                                                        ),
                                                        demoProgress: _showingDemo
                                                            ? _demoController
                                                                .value
                                                            : null,
                                                      ),
                                                    );
                                                  },
                                                ),
                                              ),
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              // Stroke color picker
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  for (var i = 0; i < crayons.length; i++) ...[
                                    if (i > 0) const SizedBox(width: 12),
                                    GestureDetector(
                                      onTap: () =>
                                          setState(() => _crayonIndex = i),
                                      child: MouseRegion(
                                        cursor: SystemMouseCursors.click,
                                        child: AnimatedContainer(
                                          duration:
                                              const Duration(milliseconds: 120),
                                          width: _crayonIndex == i ? 44 : 36,
                                          height: _crayonIndex == i ? 44 : 36,
                                          decoration: BoxDecoration(
                                            color: crayons[i],
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                              color: _crayonIndex == i
                                                  ? palette.inkPrimary
                                                  : Colors.white,
                                              width: 3,
                                            ),
                                          ),
                                          child: _crayonIndex == i
                                              ? const Icon(
                                                  Icons.check_rounded,
                                                  color: Colors.white,
                                                  size: 20,
                                                )
                                              : null,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              if (_statusMessage != null) ...[
                                const SizedBox(height: 14),
                                Container(
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    color: _letterCompleted
                                        ? palette.junglePrimary
                                            .withValues(alpha: 0.14)
                                        : palette.warmSurface,
                                    borderRadius: BorderRadius.circular(18),
                                    border: Border.all(
                                      color: _letterCompleted
                                          ? palette.junglePrimary
                                          : palette.controlBorder,
                                      width: 2,
                                    ),
                                  ),
                                  child: Text(
                                    _statusMessage!,
                                    textAlign: TextAlign.center,
                                    style:
                                        Theme.of(context).textTheme.bodyLarge,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 18),
                              Wrap(
                                spacing: 10,
                                runSpacing: 10,
                                alignment: WrapAlignment.center,
                                children: [
                                  StoryActionButton(
                                    label: 'Ulangi Huruf',
                                    icon: Icons.refresh_rounded,
                                    onPressed: _resetCurrentLetter,
                                  ),
                                  StoryActionButton(
                                    label: 'Huruf Sebelumnya',
                                    icon: Icons.chevron_left_rounded,
                                    onPressed: () {
                                      final prev = (_selectedIndex -
                                              1 +
                                              AlphabetCatalog.letters.length) %
                                          AlphabetCatalog.letters.length;
                                      _selectLetter(prev);
                                    },
                                  ),
                                  StoryActionButton(
                                    label: 'Huruf Berikutnya',
                                    icon: Icons.arrow_forward_rounded,
                                    variant: StoryButtonVariant.accent,
                                    onPressed: () {
                                      final next = (_selectedIndex + 1) %
                                          AlphabetCatalog.letters.length;
                                      _selectLetter(next);
                                    },
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 22),
                        const LeafTrailDivider(
                          label: 'Pilih Huruf A sampai Z',
                        ),
                        const SizedBox(height: 14),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          alignment: WrapAlignment.center,
                          children: [
                            for (var i = 0;
                                i < AlphabetCatalog.letters.length;
                                i++)
                              _AlphabetSelectorTile(
                                letter: AlphabetCatalog.letters[i],
                                isSelected: i == _selectedIndex,
                                isTraced: _tracedLetterKeys
                                    .contains(AlphabetCatalog.letters[i].key),
                                onTap: () => _selectLetter(i),
                              ),
                          ],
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

class _AlphabetSelectorTile extends StatelessWidget {
  const _AlphabetSelectorTile({
    required this.letter,
    required this.isSelected,
    required this.isTraced,
    required this.onTap,
  });

  final AlphabetLetter letter;
  final bool isSelected;
  final bool isTraced;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final bg = isSelected
        ? palette.mangoAccent
        : (isTraced
            ? palette.junglePrimary
            : (letter.isVowel ? palette.coralRed : palette.oceanBlue));
    final lip = isSelected
        ? palette.mangoShadow
        : (isTraced
            ? palette.jungleShadow
            : (letter.isVowel ? palette.coralShadow : palette.oceanShadow));
    final fg = isSelected
        ? palette.onMangoAccent
        : (isTraced ? palette.onJunglePrimary : Colors.white);

    return GestureDetector(
      onTap: onTap,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: Container(
          width: 64,
          height: 66,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: lip, width: 2.2),
            boxShadow: [
              BoxShadow(
                color: lip,
                offset: const Offset(0, 4),
                blurRadius: 0,
              ),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Text(
                letter.upper,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  color: fg,
                ),
              ),
              if (isTraced)
                Positioned(
                  top: 3,
                  right: 3,
                  child: Icon(
                    Icons.star_rounded,
                    size: 16,
                    color: isSelected
                        ? palette.onMangoAccent
                        : const Color(0xFFFFE066),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GuidedStrokePainter extends CustomPainter {
  const _GuidedStrokePainter({
    required this.guide,
    required this.activeStrokeIndex,
    required this.reachedNodeIndex,
    required this.livePointerPos,
    required this.strokeColor,
    required this.trackColor,
    required this.startNodeColor,
    required this.nextNodeColor,
    required this.lineColor,
    required this.demoProgress,
  });

  final LetterStrokeGuide guide;
  final int activeStrokeIndex;
  final int reachedNodeIndex;
  final Offset? livePointerPos;
  final Color strokeColor;
  final Color trackColor;
  final Color startNodeColor;
  final Color nextNodeColor;
  final Color lineColor;
  final double? demoProgress;

  List<Offset> _scale(List<Offset> pts, Size size) {
    return pts.map((p) => Offset(p.dx * size.width, p.dy * size.height)).toList();
  }

  Path _buildPath(List<Offset> pts) {
    final path = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (var i = 1; i < pts.length; i++) {
      path.lineTo(pts[i].dx, pts[i].dy);
    }
    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    // Primary notebook horizontal guide lines
    final rulePaint = Paint()
      ..color = lineColor
      ..strokeWidth = 1.6;
    canvas.drawLine(
      Offset(20, size.height * 0.16),
      Offset(size.width - 20, size.height * 0.16),
      rulePaint,
    );
    canvas.drawLine(
      Offset(20, size.height * 0.84),
      Offset(size.width - 20, size.height * 0.84),
      rulePaint,
    );
    for (double x = 20; x < size.width - 24; x += 18) {
      canvas.drawLine(
        Offset(x, size.height * 0.50),
        Offset(x + 10, size.height * 0.50),
        rulePaint,
      );
    }

    // 1. Draw faded base track for all strokes of the letter
    final trackPaint = Paint()
      ..color = trackColor
      ..strokeWidth = 34
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    for (final rawStroke in guide.strokes) {
      final pts = _scale(rawStroke, size);
      canvas.drawPath(_buildPath(pts), trackPaint);
    }

    // 2. Draw completed strokes in solid vibrant crayon ink
    final filledPaint = Paint()
      ..color = strokeColor
      ..strokeWidth = 28
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    for (var sIdx = 0; sIdx < activeStrokeIndex && sIdx < guide.strokes.length; sIdx++) {
      final pts = _scale(guide.strokes[sIdx], size);
      canvas.drawPath(_buildPath(pts), filledPaint);
    }

    // 3. Draw active stroke guide arrows, partial snapped progress, and numbered nodes
    if (activeStrokeIndex < guide.strokes.length) {
      final activePts = _scale(guide.strokes[activeStrokeIndex], size);

      // Dashed inner centerline with directional arrowheads
      for (var i = 0; i < activePts.length - 1; i++) {
        _drawDirectionArrow(canvas, activePts[i], activePts[i + 1]);
      }

      // Snapped progress along reached checkpoint nodes
      if (reachedNodeIndex >= 0) {
        final partial = Path()..moveTo(activePts.first.dx, activePts.first.dy);
        for (var i = 1; i <= reachedNodeIndex; i++) {
          partial.lineTo(activePts[i].dx, activePts[i].dy);
        }
        if (livePointerPos != null && reachedNodeIndex < activePts.length - 1) {
          // Project pointer smoothly onto the active segment so stroke stays clean inside the letter!
          final proj = _projectPointOnSegment(
            livePointerPos!,
            activePts[reachedNodeIndex],
            activePts[reachedNodeIndex + 1],
          );
          partial.lineTo(proj.dx, proj.dy);
        }
        canvas.drawPath(partial, filledPaint);
      }

      // Numbered checkpoint nodes along active stroke
      for (var i = 0; i < activePts.length; i++) {
        final pt = activePts[i];
        final isReached = i <= reachedNodeIndex;
        final isNext = i == reachedNodeIndex + 1;
        final radius = isNext ? 20.0 : 15.0;
        final fill = isReached
            ? strokeColor
            : (i == 0 ? startNodeColor : nextNodeColor);

        canvas.drawCircle(pt, radius, Paint()..color = fill);
        canvas.drawCircle(
          pt,
          radius,
          Paint()
            ..color = Colors.white
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3,
        );

        final tp = TextPainter(
          text: TextSpan(
            text: '${i + 1}',
            style: TextStyle(
              color: isReached || i == 0 ? Colors.white : const Color(0xFF3A2500),
              fontSize: isNext ? 15 : 13,
              fontWeight: FontWeight.w900,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, pt - Offset(tp.width / 2, tp.height / 2));
      }

      // Animated demo pointer gliding along active stroke
      if (demoProgress != null && activePts.length >= 2) {
        final demoPos = _samplePolyline(activePts, demoProgress!);
        canvas.drawCircle(
          demoPos,
          22,
          Paint()..color = const Color(0xFFFF6B6B).withValues(alpha: 0.32),
        );
        canvas.drawCircle(
          demoPos,
          12,
          Paint()..color = const Color(0xFFFF6B6B),
        );
        canvas.drawCircle(
          demoPos,
          12,
          Paint()
            ..color = Colors.white
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3,
        );
      }
    }
  }

  void _drawDirectionArrow(Canvas canvas, Offset from, Offset to) {
    final mid = Offset((from.dx + to.dx) / 2, (from.dy + to.dy) / 2);
    final angle = math.atan2(to.dy - from.dy, to.dx - from.dx);
    const arrowSize = 11.0;

    final p1 = Offset(
      mid.dx - arrowSize * math.cos(angle - 0.6),
      mid.dy - arrowSize * math.sin(angle - 0.6),
    );
    final p2 = Offset(
      mid.dx - arrowSize * math.cos(angle + 0.6),
      mid.dy - arrowSize * math.sin(angle + 0.6),
    );

    final arrowPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.9)
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(p1, mid, arrowPaint);
    canvas.drawLine(p2, mid, arrowPaint);
  }

  Offset _projectPointOnSegment(Offset p, Offset a, Offset b) {
    final ab = b - a;
    final lenSq = ab.dx * ab.dx + ab.dy * ab.dy;
    if (lenSq == 0) return a;
    final t = (((p.dx - a.dx) * ab.dx + (p.dy - a.dy) * ab.dy) / lenSq)
        .clamp(0.0, 1.0);
    return Offset(a.dx + ab.dx * t, a.dy + ab.dy * t);
  }

  Offset _samplePolyline(List<Offset> pts, double t) {
    final totalSegments = pts.length - 1;
    final scaled = (t.clamp(0.0, 1.0)) * totalSegments;
    final seg = scaled.floor().clamp(0, totalSegments - 1);
    final localT = scaled - seg;
    return Offset.lerp(pts[seg], pts[seg + 1], localT)!;
  }

  @override
  bool shouldRepaint(covariant _GuidedStrokePainter oldDelegate) => true;
}
