import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/alphabet_strokes.dart';
import '../models/number_curriculum.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/story_controls.dart';
import '../widgets/tarsius_mascot.dart';
import '../widgets/worksheet_art.dart';

enum _NumberTab {
  trace,
  count,
  compare,
  mathOps,
}

class NumberGardenScreen extends StatefulWidget {
  const NumberGardenScreen({
    super.key,
    required this.controller,
  });

  final AppController controller;

  @override
  State<NumberGardenScreen> createState() => _NumberGardenScreenState();
}

class _NumberGardenScreenState extends State<NumberGardenScreen>
    with SingleTickerProviderStateMixin {
  _NumberTab _tab = _NumberTab.trace;
  Timer? _autoNextTimer;
  TarsiusMood _mood = TarsiusMood.happy;

  // Tab 1: Guided Node Number Tracing (0..9)
  int _selectedNumIndex = 1; // Start at Angka 1 (super friendly for toddlers)
  int _crayonIndex = 0;
  int _activeStrokeIndex = 0;
  int _reachedNodeIndex = -1;
  bool _isDraggingActiveStroke = false;
  bool _isTouchingCanvas = false;
  bool _numberCompleted = false;
  Offset? _livePointerPos;
  final Set<int> _tracedNumbers = <int>{};
  String? _traceStatus;

  late final AnimationController _demoController;
  bool _showingDemo = false;

  // Tab 2: Interactive Count Objects (1..10)
  int _countRoundIndex = 0;
  final Set<int> _tappedObjects = <int>{};
  int? _countPickedAnswer;
  bool _countAnsweredCorrect = false;
  int _countStars = 0;
  String? _countFeedback;

  // Tab 3: Banyak & Sedikit (More vs Less comparison)
  CompareAskKind? _compareFilter;
  int _compareIndex = 0;
  int? _comparePickedSide;
  bool _compareAnsweredCorrect = false;
  int _compareStars = 0;
  String? _compareFeedback;

  // Tab 4: Visual Addition & Subtraction
  MathOpKind? _mathFilter;
  int _mathIndex = 0;
  int? _mathPickedAnswer;
  bool _mathAnsweredCorrect = false;
  int _mathStars = 0;
  String? _mathFeedback;

  NumberTraceItem get _traceItem =>
      NumberCatalog.traceNumbers[_selectedNumIndex];

  List<QuantityCompareRound> get _filteredCompareRounds {
    if (_compareFilter == null) return NumberCatalog.compareRounds;
    return NumberCatalog.compareRounds
        .where((r) => r.ask == _compareFilter)
        .toList();
  }

  QuantityCompareRound get _currentCompareRound {
    final list = _filteredCompareRounds;
    return list[_compareIndex % list.length];
  }

  List<VisualMathRound> get _filteredMathRounds {
    if (_mathFilter == null) return NumberCatalog.mathRounds;
    return NumberCatalog.mathRounds
        .where((r) => r.op == _mathFilter)
        .toList();
  }

  VisualMathRound get _currentMathRound {
    final list = _filteredMathRounds;
    return list[_mathIndex % list.length];
  }

  int get _currentCountTarget => (_countRoundIndex % 10) + 1;

  WorksheetArtKind get _currentCountArt {
    const kinds = [
      WorksheetArtKind.apple,
      WorksheetArtKind.robot,
      WorksheetArtKind.horse,
      WorksheetArtKind.starShape,
      WorksheetArtKind.butterfly,
      WorksheetArtKind.rocket,
      WorksheetArtKind.car,
      WorksheetArtKind.cat,
      WorksheetArtKind.elephant,
      WorksheetArtKind.apple,
    ];
    return kinds[_countRoundIndex % kinds.length];
  }

  List<int> get _currentCountChoices {
    final target = _currentCountTarget;
    final a = (target - 1).clamp(1, 10);
    final b = target;
    final c = (target + 1).clamp(1, 10);
    final set = <int>{a, b, c};
    var extra = 1;
    while (set.length < 3) {
      set.add(extra);
      extra++;
    }
    final list = set.toList()..sort();
    return list;
  }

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
    widget.controller.speech.playNumber(
      'num_${_traceItem.value}',
      'Angka ${_traceItem.wordId}',
    );
  }

  @override
  void dispose() {
    _autoNextTimer?.cancel();
    _demoController.dispose();
    super.dispose();
  }

  void _speakTraceNumber() {
    setState(() => _mood = TarsiusMood.speaking);
    widget.controller.speech.playNumber(
      'num_${_traceItem.value}',
      'Angka ${_traceItem.wordId}',
    );
  }

  void _selectTraceNumber(int index) {
    _autoNextTimer?.cancel();
    _demoController.stop();
    setState(() {
      _selectedNumIndex = index;
      _activeStrokeIndex = 0;
      _reachedNodeIndex = -1;
      _isDraggingActiveStroke = false;
      _isTouchingCanvas = false;
      _numberCompleted = false;
      _livePointerPos = null;
      _showingDemo = false;
      _traceStatus = null;
      _mood = TarsiusMood.happy;
    });
    _speakTraceNumber();
  }

  void _resetTraceNumber() {
    _autoNextTimer?.cancel();
    _demoController.stop();
    setState(() {
      _activeStrokeIndex = 0;
      _reachedNodeIndex = -1;
      _isDraggingActiveStroke = false;
      _isTouchingCanvas = false;
      _numberCompleted = false;
      _livePointerPos = null;
      _showingDemo = false;
      _traceStatus = null;
      _mood = TarsiusMood.calm;
    });
  }

  void _playDemo() {
    if (_numberCompleted) _resetTraceNumber();
    setState(() => _showingDemo = true);
    _demoController.forward(from: 0);
  }

  List<Offset> _scaledStroke(List<Offset> pts, Size size) {
    return pts.map((p) => Offset(p.dx * size.width, p.dy * size.height)).toList();
  }

  void _handlePointerDown(Offset localPos, Size canvasSize) {
    if (_numberCompleted) return;
    final stroke =
        _scaledStroke(_traceItem.guide.strokes[_activeStrokeIndex], canvasSize);
    final nextIndex = _reachedNodeIndex + 1;

    setState(() {
      _isTouchingCanvas = true;
      _showingDemo = false;
    });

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
          _traceStatus = null;
        });
      }
    } else if (resumeNode != null && (localPos - resumeNode).distance <= 64) {
      setState(() {
        _isDraggingActiveStroke = true;
        _livePointerPos = localPos;
        _traceStatus = null;
      });
    } else {
      setState(() {
        _traceStatus =
            'Sentuh lingkaran angka ${nextIndex + 1} lalu geser mengikuti panah ya!';
        _mood = TarsiusMood.calm;
      });
    }
  }

  void _handlePointerMove(Offset localPos, Size canvasSize) {
    if (!_isDraggingActiveStroke || _numberCompleted) return;
    final stroke =
        _scaledStroke(_traceItem.guide.strokes[_activeStrokeIndex], canvasSize);
    final nextIdx = _reachedNodeIndex + 1;

    setState(() => _livePointerPos = localPos);

    if (nextIdx < stroke.length) {
      if ((localPos - stroke[nextIdx]).distance <= 58) {
        if (nextIdx == stroke.length - 1) {
          _completeCurrentStroke();
        } else {
          setState(() => _reachedNodeIndex = nextIdx);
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
    final total = _traceItem.guide.strokes.length;
    if (_activeStrokeIndex < total - 1) {
      setState(() {
        _activeStrokeIndex += 1;
        _reachedNodeIndex = -1;
        _isDraggingActiveStroke = false;
        _livePointerPos = null;
        _mood = TarsiusMood.happy;
        _traceStatus =
            'Bagus! Lanjut Goresan ${_activeStrokeIndex + 1} dari $total.';
      });
    } else {
      setState(() {
        _activeStrokeIndex = total;
        _reachedNodeIndex = -1;
        _isDraggingActiveStroke = false;
        _isTouchingCanvas = false;
        _livePointerPos = null;
        _numberCompleted = true;
        _tracedNumbers.add(_traceItem.value);
        _mood = TarsiusMood.happy;
        _traceStatus =
            'Hore! Angka ${_traceItem.value} (${_traceItem.wordId}) selesai! Lanjut angka berikutnya...';
      });
      widget.controller.speech.playClip(
        'sfx_correct',
        'Hore, tepat sekali! Hebat!',
      );
      _autoNextTimer?.cancel();
      _autoNextTimer = Timer(const Duration(milliseconds: 1950), () {
        if (mounted && _numberCompleted && _tab == _NumberTab.trace) {
          final next =
              (_selectedNumIndex + 1) % NumberCatalog.traceNumbers.length;
          _selectTraceNumber(next);
        }
      });
    }
  }

  void _handleTapCountObject(int objIndex) {
    if (_countAnsweredCorrect) return;
    setState(() {
      _tappedObjects.add(objIndex);
    });
    final countSoFar = _tappedObjects.length.clamp(1, 10);
    widget.controller.speech.playNumber('count_$countSoFar', '$countSoFar');
  }

  void _handlePickCountAnswer(int answer) {
    if (_countAnsweredCorrect) return;
    if (answer == _currentCountTarget) {
      setState(() {
        _countPickedAnswer = answer;
        _countAnsweredCorrect = true;
        _countStars += 1;
        _mood = TarsiusMood.happy;
        _countFeedback = 'Hore, tepat sekali! Jumlahnya ada $answer!';
      });
      widget.controller.speech.playClip(
        'sfx_correct',
        'Hore, tepat sekali! Hebat!',
      );
      _autoNextTimer?.cancel();
      _autoNextTimer = Timer(const Duration(milliseconds: 1850), () {
        if (mounted && _countAnsweredCorrect && _tab == _NumberTab.count) {
          _nextCountRound();
        }
      });
    } else {
      setState(() {
        _countPickedAnswer = answer;
        _mood = TarsiusMood.calm;
        _countFeedback =
            'Belum tepat, ketuk gambarnya satu per satu untuk menghitung ya!';
      });
      widget.controller.speech.playClip(
        'sfx_try_again',
        'Yuk, coba hitung satu per satu pelan-pelan ya.',
      );
    }
  }

  void _nextCountRound() {
    _autoNextTimer?.cancel();
    setState(() {
      _countRoundIndex += 1;
      _tappedObjects.clear();
      _countPickedAnswer = null;
      _countAnsweredCorrect = false;
      _countFeedback = null;
      _mood = TarsiusMood.happy;
    });
  }

  void _setCompareFilter(CompareAskKind? ask) {
    _autoNextTimer?.cancel();
    setState(() {
      _compareFilter = ask;
      _compareIndex = 0;
      _comparePickedSide = null;
      _compareAnsweredCorrect = false;
      _compareFeedback = null;
      _mood = TarsiusMood.happy;
    });
  }

  void _handlePickCompareSide(int side) {
    if (_compareAnsweredCorrect) return;
    final round = _currentCompareRound;
    if (side == round.correctSide) {
      final isMore = round.ask == CompareAskKind.more;
      final winCount = side == 0 ? round.leftCount : round.rightCount;
      final loseCount = side == 0 ? round.rightCount : round.leftCount;
      setState(() {
        _comparePickedSide = side;
        _compareAnsweredCorrect = true;
        _compareStars += 1;
        _mood = TarsiusMood.happy;
        _compareFeedback = isMore
            ? 'Hore, tepat! $winCount ${round.itemName} lebih BANYAK dari $loseCount ${round.itemName}!'
            : 'Hore, tepat! $winCount ${round.itemName} lebih SEDIKIT dari $loseCount ${round.itemName}!';
      });
      widget.controller.speech.playClip(
        'sfx_correct',
        'Hore, tepat sekali! Hebat!',
      );
      _autoNextTimer?.cancel();
      _autoNextTimer = Timer(const Duration(milliseconds: 1850), () {
        if (mounted &&
            _compareAnsweredCorrect &&
            _tab == _NumberTab.compare) {
          _nextCompareRound();
        }
      });
    } else {
      setState(() {
        _comparePickedSide = side;
        _mood = TarsiusMood.calm;
        _compareFeedback = round.ask == CompareAskKind.more
            ? 'Belum tepat, yuk bandingkan keranjang mana yang isinya LEBIH BANYAK!'
            : 'Belum tepat, yuk bandingkan keranjang mana yang isinya LEBIH SEDIKIT!';
      });
      widget.controller.speech.playClip(
        'sfx_try_again',
        'Yuk, coba perhatikan jumlahnya pelan-pelan ya.',
      );
    }
  }

  void _nextCompareRound() {
    _autoNextTimer?.cancel();
    setState(() {
      _compareIndex = (_compareIndex + 1) % _filteredCompareRounds.length;
      _comparePickedSide = null;
      _compareAnsweredCorrect = false;
      _compareFeedback = null;
      _mood = TarsiusMood.happy;
    });
  }

  void _setMathFilter(MathOpKind? kind) {
    _autoNextTimer?.cancel();
    setState(() {
      _mathFilter = kind;
      _mathIndex = 0;
      _mathPickedAnswer = null;
      _mathAnsweredCorrect = false;
      _mathFeedback = null;
      _mood = TarsiusMood.happy;
    });
  }

  void _handlePickMathAnswer(int picked) {
    if (_mathAnsweredCorrect) return;
    final round = _currentMathRound;
    if (picked == round.answer) {
      final symbol = round.op == MathOpKind.addition ? '+' : '-';
      setState(() {
        _mathPickedAnswer = picked;
        _mathAnsweredCorrect = true;
        _mathStars += 1;
        _mood = TarsiusMood.happy;
        _mathFeedback =
            'Hebat! ${round.leftCount} $symbol ${round.rightCount} = ${round.answer} ${round.itemName}!';
      });
      widget.controller.speech.playClip(
        'sfx_correct',
        'Hore, tepat sekali! Hebat!',
      );
      _autoNextTimer?.cancel();
      _autoNextTimer = Timer(const Duration(milliseconds: 1850), () {
        if (mounted && _mathAnsweredCorrect && _tab == _NumberTab.mathOps) {
          _nextMathRound();
        }
      });
    } else {
      setState(() {
        _mathPickedAnswer = picked;
        _mood = TarsiusMood.calm;
        _mathFeedback = round.op == MathOpKind.addition
            ? 'Yuk hitung semua ${round.itemName} di kiri dan kanan bersama-sama!'
            : 'Yuk hitung sisa ${round.itemName} yang tidak dicoret ya!';
      });
      widget.controller.speech.playClip(
        'sfx_try_again',
        'Yuk, coba hitung pelan-pelan sekali lagi ya.',
      );
    }
  }

  void _nextMathRound() {
    _autoNextTimer?.cancel();
    setState(() {
      _mathIndex = (_mathIndex + 1) % _filteredMathRounds.length;
      _mathPickedAnswer = null;
      _mathAnsweredCorrect = false;
      _mathFeedback = null;
      _mood = TarsiusMood.happy;
    });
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
                _autoNextTimer?.cancel();
                widget.controller.speech.stop();
                Navigator.of(context).pop();
              },
            ),
          ),
          title: const Text('Kebun Angka 0-10'),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: StatusTag(
                label: switch (_tab) {
                  _NumberTab.trace => '${_tracedNumbers.length}/10 Bintang',
                  _NumberTab.count => '$_countStars Bintang',
                  _NumberTab.compare => '$_compareStars Bintang',
                  _NumberTab.mathOps => '$_mathStars Bintang',
                },
                icon: Icons.star_rounded,
                emphasized: true,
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
                        _buildTabSwitcher(),
                        const SizedBox(height: 18),
                        switch (_tab) {
                          _NumberTab.trace =>
                            _buildTraceSection(context, palette),
                          _NumberTab.count =>
                            _buildCountSection(context, palette),
                          _NumberTab.compare =>
                            _buildCompareSection(context, palette),
                          _NumberTab.mathOps =>
                            _buildMathSection(context, palette),
                        },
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

  Widget _buildTabSwitcher() {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      alignment: WrapAlignment.center,
      children: [
        StoryActionButton(
          label: 'Tracing Angka 0-9',
          icon: Icons.brush_rounded,
          variant: _tab == _NumberTab.trace
              ? StoryButtonVariant.jungle
              : StoryButtonVariant.secondary,
          onPressed: () {
            _autoNextTimer?.cancel();
            setState(() => _tab = _NumberTab.trace);
            _speakTraceNumber();
          },
        ),
        StoryActionButton(
          label: 'Hitung Benda 1-10',
          icon: Icons.pin_rounded,
          variant: _tab == _NumberTab.count
              ? StoryButtonVariant.ocean
              : StoryButtonVariant.secondary,
          onPressed: () {
            _autoNextTimer?.cancel();
            setState(() => _tab = _NumberTab.count);
          },
        ),
        StoryActionButton(
          label: 'Banyak & Sedikit',
          icon: Icons.balance_rounded,
          variant: _tab == _NumberTab.compare
              ? StoryButtonVariant.accent
              : StoryButtonVariant.secondary,
          onPressed: () {
            _autoNextTimer?.cancel();
            setState(() => _tab = _NumberTab.compare);
          },
        ),
        StoryActionButton(
          label: 'Tambah & Kurang',
          icon: Icons.calculate_rounded,
          variant: _tab == _NumberTab.mathOps
              ? StoryButtonVariant.coral
              : StoryButtonVariant.secondary,
          onPressed: () {
            _autoNextTimer?.cancel();
            setState(() => _tab = _NumberTab.mathOps);
          },
        ),
      ],
    );
  }

  Widget _buildTraceSection(BuildContext context, AppPalette palette) {
    final item = _traceItem;
    final guide = item.guide;
    final crayons = [
      palette.junglePrimary,
      palette.oceanBlue,
      palette.coralRed,
      palette.berryPurple,
      palette.mangoShadow,
    ];
    final activeCrayon = crayons[_crayonIndex % crayons.length];

    final hintText = _numberCompleted
        ? 'Semua ${guide.strokes.length} goresan angka ${item.value} sudah selesai!'
        : 'Ini angka ${item.value} (${item.wordId}) • Goresan ${_activeStrokeIndex + 1}/${guide.strokes.length}: ${guide.stepHints[_activeStrokeIndex]}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: palette.elevatedSurface,
            borderRadius: BorderRadius.circular(AppTheme.cardRadius),
            border: Border.all(color: palette.junglePrimary, width: 2.6),
            boxShadow: [
              BoxShadow(
                color: palette.jungleShadow,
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
                        onTap: _speakTraceNumber,
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Angka ${item.value} (${item.wordId})',
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                          const SizedBox(height: 4),
                          GestureDetector(
                            onTap: _speakTraceNumber,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: palette.junglePrimary
                                    .withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.volume_up_rounded,
                                    size: 16,
                                    color: palette.junglePrimary,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    item.value == 0
                                        ? 'Suara: "Angka Nol"'
                                        : 'Suara: "${item.wordId} ${item.objectLabel}"',
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w800,
                                      color: palette.junglePrimary,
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
                        onPressed: _speakTraceNumber,
                      ),
                      StoryActionButton(
                        label: 'Contoh Goresan',
                        icon: Icons.play_circle_rounded,
                        onPressed: _playDemo,
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 14),
              // Visual quantity strip matching the number being traced
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: palette.warmSurface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: palette.controlBorder, width: 1.8),
                ),
                child: item.value == 0
                    ? Text(
                        'Angka 0 artinya kosong, tidak ada benda di keranjang.',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyMedium,
                      )
                    : Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        alignment: WrapAlignment.center,
                        children: [
                          for (var i = 0; i < item.value; i++)
                            WorksheetArt(kind: item.artKind, size: 42),
                        ],
                      ),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _numberCompleted
                      ? palette.junglePrimary.withValues(alpha: 0.16)
                      : palette.warmSurface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: _numberCompleted
                        ? palette.junglePrimary
                        : palette.mangoShadow,
                    width: 2,
                  ),
                ),
                child: Text(
                  hintText,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              const SizedBox(height: 18),
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 400),
                  child: AspectRatio(
                    aspectRatio: 1.0,
                    child: LayoutBuilder(
                      builder: (context, box) {
                        final canvasSize = Size(box.maxWidth, box.maxHeight);
                        return ClipRRect(
                          borderRadius: BorderRadius.circular(28),
                          child: Listener(
                            behavior: HitTestBehavior.opaque,
                            onPointerDown: (e) => _handlePointerDown(
                              e.localPosition,
                              canvasSize,
                            ),
                            onPointerMove: (e) => _handlePointerMove(
                              e.localPosition,
                              canvasSize,
                            ),
                            onPointerUp: (_) => _handlePointerUp(),
                            onPointerCancel: (_) => _handlePointerUp(),
                            child: Container(
                              decoration: BoxDecoration(
                                color: palette.paperBackground,
                                borderRadius: BorderRadius.circular(28),
                                border: Border.all(
                                  color: _numberCompleted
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
                                      painter: _NumberStrokePainter(
                                        guide: guide,
                                        activeStrokeIndex: _activeStrokeIndex,
                                        reachedNodeIndex: _reachedNodeIndex,
                                        livePointerPos: _livePointerPos,
                                        strokeColor: activeCrayon,
                                        trackColor: palette.controlBorder
                                            .withValues(alpha: 0.45),
                                        startNodeColor: palette.junglePrimary,
                                        nextNodeColor: palette.mangoAccent,
                                        lineColor: palette.controlBorder
                                            .withValues(alpha: 0.50),
                                        demoProgress: _showingDemo
                                            ? _demoController.value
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
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < crayons.length; i++) ...[
                    if (i > 0) const SizedBox(width: 12),
                    GestureDetector(
                      onTap: () => setState(() => _crayonIndex = i),
                      child: MouseRegion(
                        cursor: SystemMouseCursors.click,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 120),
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
              if (_traceStatus != null) ...[
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: _numberCompleted
                        ? palette.junglePrimary.withValues(alpha: 0.14)
                        : palette.warmSurface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: _numberCompleted
                          ? palette.junglePrimary
                          : palette.controlBorder,
                      width: 2,
                    ),
                  ),
                  child: Text(
                    _traceStatus!,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyLarge,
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
                    label: 'Ulangi Angka',
                    icon: Icons.refresh_rounded,
                    onPressed: _resetTraceNumber,
                  ),
                  StoryActionButton(
                    label: 'Angka Berikutnya',
                    icon: Icons.arrow_forward_rounded,
                    variant: StoryButtonVariant.accent,
                    onPressed: () {
                      final next = (_selectedNumIndex + 1) %
                          NumberCatalog.traceNumbers.length;
                      _selectTraceNumber(next);
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        const LeafTrailDivider(label: 'Pilih Angka 0 sampai 9'),
        const SizedBox(height: 14),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          alignment: WrapAlignment.center,
          children: [
            for (var i = 0; i < NumberCatalog.traceNumbers.length; i++)
              GestureDetector(
                onTap: () => _selectTraceNumber(i),
                child: MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: Container(
                    width: 66,
                    height: 68,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: i == _selectedNumIndex
                          ? palette.mangoAccent
                          : (_tracedNumbers.contains(i)
                              ? palette.junglePrimary
                              : palette.oceanBlue),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: i == _selectedNumIndex
                            ? palette.mangoShadow
                            : (_tracedNumbers.contains(i)
                                ? palette.jungleShadow
                                : palette.oceanShadow),
                        width: 2.2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: i == _selectedNumIndex
                              ? palette.mangoShadow
                              : palette.oceanShadow,
                          offset: const Offset(0, 4),
                          blurRadius: 0,
                        ),
                      ],
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Text(
                          '$i',
                          style: TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.w900,
                            color: i == _selectedNumIndex
                                ? palette.onMangoAccent
                                : Colors.white,
                          ),
                        ),
                        if (_tracedNumbers.contains(i))
                          const Positioned(
                            top: 3,
                            right: 3,
                            child: Icon(
                              Icons.star_rounded,
                              size: 16,
                              color: Color(0xFFFFE066),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildCountSection(BuildContext context, AppPalette palette) {
    final target = _currentCountTarget;
    final art = _currentCountArt;
    final choices = _currentCountChoices;

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: palette.elevatedSurface,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        border: Border.all(color: palette.oceanBlue, width: 2.6),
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
          Row(
            children: [
              TarsiusMascot(size: 68, mood: _mood),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Hitung Benda di Keranjang!',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Ketuk setiap gambar untuk menghitung 1, 2, 3... lalu pilih angkanya!',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: palette.warmSurface,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: palette.controlBorder, width: 2),
            ),
            child: Wrap(
              spacing: 12,
              runSpacing: 12,
              alignment: WrapAlignment.center,
              children: [
                for (var i = 0; i < target; i++)
                  GestureDetector(
                    onTap: () => _handleTapCountObject(i),
                    child: MouseRegion(
                      cursor: SystemMouseCursors.click,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 140),
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: _tappedObjects.contains(i)
                              ? palette.junglePrimary.withValues(alpha: 0.18)
                              : palette.elevatedSurface,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: _tappedObjects.contains(i)
                                ? palette.junglePrimary
                                : palette.controlBorder,
                            width: _tappedObjects.contains(i) ? 3 : 2,
                          ),
                        ),
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            WorksheetArt(kind: art, size: 58),
                            if (_tappedObjects.contains(i))
                              Positioned(
                                top: -6,
                                right: -6,
                                child: Container(
                                  width: 24,
                                  height: 24,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: palette.junglePrimary,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.check_rounded,
                                    size: 16,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          Wrap(
            spacing: 16,
            runSpacing: 14,
            alignment: WrapAlignment.center,
            children: [
              for (final numChoice in choices)
                PhonicsTileButton(
                  text: '$numChoice',
                  minWidth: 106,
                  isCorrect: _countAnsweredCorrect && numChoice == target,
                  isSelected:
                      !_countAnsweredCorrect && _countPickedAnswer == numChoice,
                  onPressed: () => _handlePickCountAnswer(numChoice),
                ),
            ],
          ),
          if (_countFeedback != null) ...[
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: _countAnsweredCorrect
                    ? palette.junglePrimary.withValues(alpha: 0.14)
                    : palette.mangoAccent.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: _countAnsweredCorrect
                      ? palette.junglePrimary
                      : palette.mangoShadow,
                  width: 2,
                ),
              ),
              child: Text(
                _countFeedback!,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ),
          ],
          if (_countAnsweredCorrect) ...[
            const SizedBox(height: 16),
            StoryActionButton(
              label: 'Soal Hitung Berikutnya',
              icon: Icons.arrow_forward_rounded,
              variant: StoryButtonVariant.accent,
              fullWidth: true,
              onPressed: _nextCountRound,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCompareSection(BuildContext context, AppPalette palette) {
    final round = _currentCompareRound;
    final isMore = round.ask == CompareAskKind.more;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: [
            _SimpleChip(
              label: 'Semua (${NumberCatalog.compareRounds.length})',
              selected: _compareFilter == null,
              onTap: () => _setCompareFilter(null),
            ),
            _SimpleChip(
              label: 'Cari Lebih Banyak',
              selected: _compareFilter == CompareAskKind.more,
              onTap: () => _setCompareFilter(CompareAskKind.more),
            ),
            _SimpleChip(
              label: 'Cari Lebih Sedikit',
              selected: _compareFilter == CompareAskKind.less,
              onTap: () => _setCompareFilter(CompareAskKind.less),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: palette.elevatedSurface,
            borderRadius: BorderRadius.circular(AppTheme.cardRadius),
            border: Border.all(color: palette.mangoShadow, width: 2.6),
            boxShadow: [
              BoxShadow(
                color: palette.mangoShadow,
                offset: const Offset(0, 6),
                blurRadius: 0,
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  TarsiusMascot(size: 66, mood: _mood),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        StatusTag(
                          label: isMore
                              ? 'Lebih Banyak • Soal ${_compareIndex + 1}/${_filteredCompareRounds.length}'
                              : 'Lebih Sedikit • Soal ${_compareIndex + 1}/${_filteredCompareRounds.length}',
                          icon: Icons.balance_rounded,
                          emphasized: true,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          isMore
                              ? 'Keranjang mana yang ${round.itemName}-nya LEBIH BANYAK?'
                              : 'Keranjang mana yang ${round.itemName}-nya LEBIH SEDIKIT?',
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              LayoutBuilder(
                builder: (context, box) {
                  final stack = box.maxWidth < 520;
                  final leftCard = _CompareBasketCard(
                    title: 'Keranjang Kiri',
                    count: round.leftCount,
                    artKind: round.artKind,
                    revealNumber: _compareAnsweredCorrect,
                    isCorrect:
                        _compareAnsweredCorrect && round.correctSide == 0,
                    isWrong:
                        !_compareAnsweredCorrect && _comparePickedSide == 0,
                    onTap: () => _handlePickCompareSide(0),
                  );
                  final rightCard = _CompareBasketCard(
                    title: 'Keranjang Kanan',
                    count: round.rightCount,
                    artKind: round.artKind,
                    revealNumber: _compareAnsweredCorrect,
                    isCorrect:
                        _compareAnsweredCorrect && round.correctSide == 1,
                    isWrong:
                        !_compareAnsweredCorrect && _comparePickedSide == 1,
                    onTap: () => _handlePickCompareSide(1),
                  );

                  if (stack) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        leftCard,
                        const SizedBox(height: 16),
                        rightCard,
                      ],
                    );
                  }
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: leftCard),
                      const SizedBox(width: 18),
                      Expanded(child: rightCard),
                    ],
                  );
                },
              ),
              if (_compareFeedback != null) ...[
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: _compareAnsweredCorrect
                        ? palette.junglePrimary.withValues(alpha: 0.14)
                        : palette.mangoAccent.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: _compareAnsweredCorrect
                          ? palette.junglePrimary
                          : palette.mangoShadow,
                      width: 2,
                    ),
                  ),
                  child: Text(
                    _compareFeedback!,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ),
              ],
              if (_compareAnsweredCorrect) ...[
                const SizedBox(height: 16),
                StoryActionButton(
                  label: 'Soal Banyak & Sedikit Berikutnya',
                  icon: Icons.arrow_forward_rounded,
                  variant: StoryButtonVariant.accent,
                  fullWidth: true,
                  onPressed: _nextCompareRound,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMathSection(BuildContext context, AppPalette palette) {
    final round = _currentMathRound;
    final isAdd = round.op == MathOpKind.addition;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: [
            _SimpleChip(
              label: 'Semua (${NumberCatalog.mathRounds.length})',
              selected: _mathFilter == null,
              onTap: () => _setMathFilter(null),
            ),
            _SimpleChip(
              label: 'Penjumlahan (+)',
              selected: _mathFilter == MathOpKind.addition,
              onTap: () => _setMathFilter(MathOpKind.addition),
            ),
            _SimpleChip(
              label: 'Pengurangan (-)',
              selected: _mathFilter == MathOpKind.subtraction,
              onTap: () => _setMathFilter(MathOpKind.subtraction),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: palette.elevatedSurface,
            borderRadius: BorderRadius.circular(AppTheme.cardRadius),
            border: Border.all(color: palette.coralRed, width: 2.6),
            boxShadow: [
              BoxShadow(
                color: palette.coralShadow,
                offset: const Offset(0, 6),
                blurRadius: 0,
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  TarsiusMascot(size: 66, mood: _mood),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        StatusTag(
                          label: isAdd ? 'Penjumlahan (+)' : 'Pengurangan (-)',
                          icon: isAdd
                              ? Icons.add_circle_rounded
                              : Icons.remove_circle_rounded,
                          emphasized: true,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          isAdd
                              ? 'Berapa jumlah ${round.leftCount} + ${round.rightCount} ${round.itemName}?'
                              : 'Ada ${round.leftCount} ${round.itemName}, diambil ${round.rightCount}. Sisa berapa?',
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              // Visual math equation box
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: palette.warmSurface,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: palette.controlBorder, width: 2),
                ),
                child: isAdd
                    ? Wrap(
                        spacing: 14,
                        runSpacing: 12,
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          _MathGroupBox(
                            count: round.leftCount,
                            artKind: round.artKind,
                            label: '${round.leftCount}',
                          ),
                          Icon(
                            Icons.add_circle_rounded,
                            size: 36,
                            color: palette.junglePrimary,
                          ),
                          _MathGroupBox(
                            count: round.rightCount,
                            artKind: round.artKind,
                            label: '${round.rightCount}',
                          ),
                          Text(
                            '=',
                            style: TextStyle(
                              fontSize: 38,
                              fontWeight: FontWeight.w900,
                              color: palette.inkPrimary,
                            ),
                          ),
                          Container(
                            width: 68,
                            height: 68,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: _mathAnsweredCorrect
                                  ? palette.junglePrimary
                                  : palette.elevatedSurface,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: _mathAnsweredCorrect
                                    ? palette.jungleShadow
                                    : palette.mangoShadow,
                                width: 3,
                              ),
                            ),
                            child: Text(
                              _mathAnsweredCorrect ? '${round.answer}' : '?',
                              style: TextStyle(
                                fontSize: 34,
                                fontWeight: FontWeight.w900,
                                color: _mathAnsweredCorrect
                                    ? Colors.white
                                    : palette.mangoShadow,
                              ),
                            ),
                          ),
                        ],
                      )
                    : Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        alignment: WrapAlignment.center,
                        children: [
                          for (var i = 0; i < round.leftCount; i++)
                            Opacity(
                              opacity: i >= (round.leftCount - round.rightCount)
                                  ? 0.30
                                  : 1.0,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  WorksheetArt(kind: round.artKind, size: 58),
                                  if (i >= (round.leftCount - round.rightCount))
                                    Icon(
                                      Icons.close_rounded,
                                      size: 46,
                                      color: palette.coralRed,
                                    ),
                                ],
                              ),
                            ),
                        ],
                      ),
              ),
              const SizedBox(height: 22),
              Wrap(
                spacing: 16,
                runSpacing: 14,
                alignment: WrapAlignment.center,
                children: [
                  for (final choice in round.choices)
                    PhonicsTileButton(
                      text: '$choice',
                      minWidth: 106,
                      isCorrect: _mathAnsweredCorrect && choice == round.answer,
                      isSelected:
                          !_mathAnsweredCorrect && _mathPickedAnswer == choice,
                      onPressed: () => _handlePickMathAnswer(choice),
                    ),
                ],
              ),
              if (_mathFeedback != null) ...[
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: _mathAnsweredCorrect
                        ? palette.junglePrimary.withValues(alpha: 0.14)
                        : palette.mangoAccent.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: _mathAnsweredCorrect
                          ? palette.junglePrimary
                          : palette.mangoShadow,
                      width: 2,
                    ),
                  ),
                  child: Text(
                    _mathFeedback!,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ),
              ],
              if (_mathAnsweredCorrect) ...[
                const SizedBox(height: 16),
                StoryActionButton(
                  label: 'Soal Hitung Berikutnya',
                  icon: Icons.arrow_forward_rounded,
                  variant: StoryButtonVariant.accent,
                  fullWidth: true,
                  onPressed: _nextMathRound,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _CompareBasketCard extends StatelessWidget {
  const _CompareBasketCard({
    required this.title,
    required this.count,
    required this.artKind,
    required this.revealNumber,
    required this.isCorrect,
    required this.isWrong,
    required this.onTap,
  });

  final String title;
  final int count;
  final WorksheetArtKind artKind;
  final bool revealNumber;
  final bool isCorrect;
  final bool isWrong;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return GestureDetector(
      onTap: onTap,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          constraints: const BoxConstraints(minHeight: 170),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isCorrect
                ? palette.junglePrimary.withValues(alpha: 0.18)
                : (isWrong
                    ? palette.coralRed.withValues(alpha: 0.16)
                    : palette.warmSurface),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: isCorrect
                  ? palette.junglePrimary
                  : (isWrong ? palette.coralRed : palette.controlBorder),
              width: isCorrect ? 3.6 : 2.2,
            ),
            boxShadow: [
              BoxShadow(
                color: isCorrect ? palette.jungleShadow : palette.controlBorder,
                offset: const Offset(0, 5),
                blurRadius: 0,
              ),
            ],
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  if (revealNumber)
                    StatusTag(
                      label: '$count',
                      icon: isCorrect ? Icons.star_rounded : null,
                      emphasized: isCorrect,
                    ),
                ],
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                alignment: WrapAlignment.center,
                children: [
                  for (var i = 0; i < count; i++)
                    WorksheetArt(kind: artKind, size: 52),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MathGroupBox extends StatelessWidget {
  const _MathGroupBox({
    required this.count,
    required this.artKind,
    required this.label,
  });

  final int count;
  final WorksheetArtKind artKind;
  final String label;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: palette.elevatedSurface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: palette.controlBorder, width: 1.8),
      ),
      child: Column(
        children: [
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (var i = 0; i < count; i++)
                WorksheetArt(kind: artKind, size: 42),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ],
      ),
    );
  }
}

class _SimpleChip extends StatelessWidget {
  const _SimpleChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return GestureDetector(
      onTap: onTap,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: BoxDecoration(
            color: selected ? palette.mangoAccent : palette.elevatedSurface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? palette.mangoShadow : palette.controlBorder,
              width: 2,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w800,
              color: selected ? palette.onMangoAccent : palette.inkPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

class _NumberStrokePainter extends CustomPainter {
  const _NumberStrokePainter({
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

    final trackPaint = Paint()
      ..color = trackColor
      ..strokeWidth = 34
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    for (final rawStroke in guide.strokes) {
      canvas.drawPath(_buildPath(_scale(rawStroke, size)), trackPaint);
    }

    final filledPaint = Paint()
      ..color = strokeColor
      ..strokeWidth = 28
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    for (var sIdx = 0;
        sIdx < activeStrokeIndex && sIdx < guide.strokes.length;
        sIdx++) {
      canvas.drawPath(_buildPath(_scale(guide.strokes[sIdx], size)), filledPaint);
    }

    if (activeStrokeIndex < guide.strokes.length) {
      final activePts = _scale(guide.strokes[activeStrokeIndex], size);
      for (var i = 0; i < activePts.length - 1; i++) {
        _drawArrow(canvas, activePts[i], activePts[i + 1]);
      }

      if (reachedNodeIndex >= 0) {
        final partial = Path()..moveTo(activePts.first.dx, activePts.first.dy);
        for (var i = 1; i <= reachedNodeIndex; i++) {
          partial.lineTo(activePts[i].dx, activePts[i].dy);
        }
        if (livePointerPos != null && reachedNodeIndex < activePts.length - 1) {
          final proj = _project(
            livePointerPos!,
            activePts[reachedNodeIndex],
            activePts[reachedNodeIndex + 1],
          );
          partial.lineTo(proj.dx, proj.dy);
        }
        canvas.drawPath(partial, filledPaint);
      }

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
              color:
                  isReached || i == 0 ? Colors.white : const Color(0xFF3A2500),
              fontSize: isNext ? 15 : 13,
              fontWeight: FontWeight.w900,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, pt - Offset(tp.width / 2, tp.height / 2));
      }

      if (demoProgress != null && activePts.length >= 2) {
        final pos = _sample(activePts, demoProgress!);
        canvas.drawCircle(
          pos,
          20,
          Paint()..color = const Color(0xFFFF6B6B).withValues(alpha: 0.30),
        );
        canvas.drawCircle(pos, 11, Paint()..color = const Color(0xFFFF6B6B));
      }
    }
  }

  void _drawArrow(Canvas canvas, Offset from, Offset to) {
    final mid = Offset((from.dx + to.dx) / 2, (from.dy + to.dy) / 2);
    final angle = math.atan2(to.dy - from.dy, to.dx - from.dx);
    const sz = 11.0;
    final p1 = Offset(mid.dx - sz * math.cos(angle - 0.6),
        mid.dy - sz * math.sin(angle - 0.6));
    final p2 = Offset(mid.dx - sz * math.cos(angle + 0.6),
        mid.dy - sz * math.sin(angle + 0.6));
    final p = Paint()
      ..color = Colors.white.withValues(alpha: 0.9)
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(p1, mid, p);
    canvas.drawLine(p2, mid, p);
  }

  Offset _project(Offset p, Offset a, Offset b) {
    final ab = b - a;
    final lenSq = ab.dx * ab.dx + ab.dy * ab.dy;
    if (lenSq == 0) return a;
    final t = (((p.dx - a.dx) * ab.dx + (p.dy - a.dy) * ab.dy) / lenSq)
        .clamp(0.0, 1.0);
    return Offset(a.dx + ab.dx * t, a.dy + ab.dy * t);
  }

  Offset _sample(List<Offset> pts, double t) {
    final segs = pts.length - 1;
    final scaled = (t.clamp(0.0, 1.0)) * segs;
    final seg = scaled.floor().clamp(0, segs - 1);
    return Offset.lerp(pts[seg], pts[seg + 1], scaled - seg)!;
  }

  @override
  bool shouldRepaint(covariant _NumberStrokePainter oldDelegate) => true;
}
