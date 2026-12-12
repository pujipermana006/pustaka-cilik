import 'dart:async';

import 'package:flutter/material.dart';

import '../models/hijaiyah_data.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/story_controls.dart';
import '../widgets/tarsius_mascot.dart';

enum _PlaygroundTab {
  explore,
  quiz,
  trace,
}

class _TraceStroke {
  _TraceStroke({
    required this.color,
    required this.points,
  });

  final Color color;
  final List<Offset> points;
}

class HijaiyahPlaygroundScreen extends StatefulWidget {
  const HijaiyahPlaygroundScreen({
    super.key,
    required this.controller,
  });

  final AppController controller;

  @override
  State<HijaiyahPlaygroundScreen> createState() =>
      _HijaiyahPlaygroundScreenState();
}

class _HijaiyahPlaygroundScreenState extends State<HijaiyahPlaygroundScreen> {
  _PlaygroundTab _tab = _PlaygroundTab.explore;
  int _selectedIndex = 0;
  HarakatMode _harakat = HarakatMode.base;
  TarsiusMood _mood = TarsiusMood.happy;

  // Quiz state
  int _quizRound = 0;
  int _quizStars = 0;
  late HijaiyahLetter _quizTarget;
  late List<HijaiyahLetter> _quizOptions;
  String? _quizPickedId;
  bool _quizCorrect = false;
  String? _quizFeedback;

  // Tracing board state
  final List<_TraceStroke> _strokes = <_TraceStroke>[];
  int _crayonIndex = 0;
  bool _isTouchingTraceCanvas = false;
  Timer? _autoNextQuizTimer;

  HijaiyahLetter get _selectedLetter =>
      HijaiyahCatalog.letters[_selectedIndex];

  @override
  void initState() {
    super.initState();
    _setupQuizRound(0, speak: false);
    // Speak immediately inside the navigation tap gesture so mobile Web audio plays reliably.
    widget.controller.speech.playHijaiyah(
      _selectedLetter.audioKeyFor(HarakatMode.base),
      _selectedLetter.readingFor(HarakatMode.base),
    );
  }

  @override
  void dispose() {
    _autoNextQuizTimer?.cancel();
    super.dispose();
  }

  void _playLetter(HijaiyahLetter letter, {HarakatMode? mode}) {
    final activeMode = mode ?? _harakat;
    setState(() {
      _mood = TarsiusMood.speaking;
    });
    widget.controller.speech.playHijaiyah(
      letter.audioKeyFor(activeMode),
      letter.readingFor(activeMode),
    );
  }

  void _selectLetter(int index) {
    setState(() {
      _selectedIndex = index;
      _strokes.clear();
    });
    final mode = _tab == _PlaygroundTab.trace ? HarakatMode.base : _harakat;
    _playLetter(HijaiyahCatalog.letters[index], mode: mode);
  }

  void _setHarakat(HarakatMode mode) {
    setState(() {
      _harakat = mode;
    });
    _playLetter(_selectedLetter, mode: mode);
  }

  void _setupQuizRound(int round, {required bool speak}) {
    _autoNextQuizTimer?.cancel();
    final all = HijaiyahCatalog.letters;
    final targetIndex = (round * 5 + 1) % all.length;
    final d1 = (targetIndex + 3) % all.length;
    final d2 = (targetIndex + 9) % all.length;
    final raw = [all[targetIndex], all[d1], all[d2]];
    final shift = round % 3;
    final ordered = [...raw.sublist(shift), ...raw.sublist(0, shift)];

    setState(() {
      _quizRound = round;
      _quizTarget = all[targetIndex];
      _quizOptions = ordered;
      _quizPickedId = null;
      _quizCorrect = false;
      _quizFeedback = null;
      _mood = TarsiusMood.calm;
    });

    if (speak) {
      _playLetter(_quizTarget, mode: _harakat);
    }
  }

  void _handleQuizPick(HijaiyahLetter picked) {
    if (_quizCorrect) return;
    if (picked.id == _quizTarget.id) {
      setState(() {
        _quizPickedId = picked.id;
        _quizCorrect = true;
        _quizStars += 1;
        _mood = TarsiusMood.happy;
        _quizFeedback =
            'Hore, tepat! Itu huruf ${_quizTarget.nameId} (${_quizTarget.glyphFor(_harakat)}).';
      });
      widget.controller.speech.playClip(
        'sfx_correct',
        'Hore, tepat sekali! Hebat!',
      );
      _autoNextQuizTimer?.cancel();
      _autoNextQuizTimer = Timer(const Duration(milliseconds: 1950), () {
        if (mounted && _quizCorrect && _tab == _PlaygroundTab.quiz) {
          _setupQuizRound(_quizRound + 1, speak: true);
        }
      });
    } else {
      setState(() {
        _quizPickedId = picked.id;
        _mood = TarsiusMood.calm;
        _quizFeedback =
            'Itu huruf ${picked.nameId}. Yuk dengar lagi dan cari ${_quizTarget.nameId}! ${_quizTarget.shapeHint}';
      });
      widget.controller.speech.playClip(
        'sfx_try_again',
        'Yuk, coba dengar sekali lagi ya, pelan-pelan saja.',
      );
    }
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
          title: const Text('Taman Hijaiyah'),
          actions: [
            if (_tab == _PlaygroundTab.quiz)
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: StatusTag(
                  label: '$_quizStars Bintang',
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
                physics: _isTouchingTraceCanvas
                    ? const NeverScrollableScrollPhysics()
                    : null,
                padding: EdgeInsets.fromLTRB(pad, 8, pad, 36),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 960),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildModeSwitcher(context),
                        const SizedBox(height: 18),
                        switch (_tab) {
                          _PlaygroundTab.explore =>
                            _buildExplorePlayground(context, palette),
                          _PlaygroundTab.quiz =>
                            _buildQuizPlayground(context, palette),
                          _PlaygroundTab.trace =>
                            _buildTracePlayground(context, palette),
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

  Widget _buildModeSwitcher(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      alignment: WrapAlignment.center,
      children: [
        StoryActionButton(
          label: 'Sentuh & Dengar',
          icon: Icons.touch_app_rounded,
          variant: _tab == _PlaygroundTab.explore
              ? StoryButtonVariant.jungle
              : StoryButtonVariant.secondary,
          onPressed: () => setState(() => _tab = _PlaygroundTab.explore),
        ),
        StoryActionButton(
          label: 'Tebak Huruf',
          icon: Icons.quiz_rounded,
          variant: _tab == _PlaygroundTab.quiz
              ? StoryButtonVariant.ocean
              : StoryButtonVariant.secondary,
          onPressed: () {
            setState(() => _tab = _PlaygroundTab.quiz);
            _playLetter(_quizTarget, mode: _harakat);
          },
        ),
        StoryActionButton(
          label: 'Tulis Huruf',
          icon: Icons.brush_rounded,
          variant: _tab == _PlaygroundTab.trace
              ? StoryButtonVariant.coral
              : StoryButtonVariant.secondary,
          onPressed: () {
            setState(() => _tab = _PlaygroundTab.trace);
            _playLetter(_selectedLetter, mode: HarakatMode.base);
          },
        ),
      ],
    );
  }

  Widget _buildExplorePlayground(BuildContext context, AppPalette palette) {
    final letter = _selectedLetter;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Giant interactive showcase card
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
            children: [
              Wrap(
                spacing: 22,
                runSpacing: 16,
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  TarsiusMascot(
                    size: 80,
                    mood: _mood,
                    onTap: () => _playLetter(letter),
                  ),
                  GestureDetector(
                    onTap: () => _playLetter(letter),
                    child: MouseRegion(
                      cursor: SystemMouseCursors.click,
                      child: Container(
                        width: 148,
                        height: 148,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: palette.warmSurface,
                          borderRadius: BorderRadius.circular(32),
                          border: Border.all(
                            color: palette.mangoShadow,
                            width: 3,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: palette.mangoShadow.withValues(alpha: 0.4),
                              offset: const Offset(0, 6),
                              blurRadius: 0,
                            ),
                          ],
                        ),
                        child: Text(
                          letter.glyphFor(_harakat),
                          textDirection: TextDirection.rtl,
                          style: TextStyle(
                            fontSize: 82,
                            fontWeight: FontWeight.w800,
                            height: 1.25,
                            color: palette.inkPrimary,
                          ),
                        ),
                      ),
                    ),
                  ),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 320),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        StatusTag(
                          label: 'Huruf ${_selectedIndex + 1} dari 28',
                          icon: Icons.auto_stories_rounded,
                          emphasized: true,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${letter.nameId}  •  Dibaca "${letter.readingFor(_harakat)}"',
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          letter.shapeHint,
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                        const SizedBox(height: 12),
                        StoryActionButton(
                          label: 'Dengar Suara',
                          icon: Icons.volume_up_rounded,
                          variant: StoryButtonVariant.accent,
                          onPressed: () => _playLetter(letter),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              // Interactive Harakat toggles
              Wrap(
                spacing: 10,
                runSpacing: 10,
                alignment: WrapAlignment.center,
                children: [
                  _HarakatChip(
                    label: 'Asli (${letter.arabic})',
                    isSelected: _harakat == HarakatMode.base,
                    onTap: () => _setHarakat(HarakatMode.base),
                  ),
                  _HarakatChip(
                    label: 'Fathah (${letter.fathahArabic} = ${letter.readA})',
                    isSelected: _harakat == HarakatMode.fathah,
                    onTap: () => _setHarakat(HarakatMode.fathah),
                  ),
                  _HarakatChip(
                    label: 'Kasrah (${letter.kasrahArabic} = ${letter.readI})',
                    isSelected: _harakat == HarakatMode.kasrah,
                    onTap: () => _setHarakat(HarakatMode.kasrah),
                  ),
                  _HarakatChip(
                    label:
                        'Dhammah (${letter.dhammahArabic} = ${letter.readU})',
                    isSelected: _harakat == HarakatMode.dhammah,
                    onTap: () => _setHarakat(HarakatMode.dhammah),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        const LeafTrailDivider(
          label: 'Papan 28 Huruf Hijaiyah (Baca dari Kanan ke Kiri)',
        ),
        const SizedBox(height: 14),
        // Authentic Right-to-Left Hijaiyah Grid
        Directionality(
          textDirection: TextDirection.rtl,
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            alignment: WrapAlignment.center,
            children: [
              for (var i = 0; i < HijaiyahCatalog.letters.length; i++)
                _HijaiyahBoardTile(
                  letter: HijaiyahCatalog.letters[i],
                  mode: _harakat,
                  colorIndex: i,
                  isSelected: i == _selectedIndex,
                  onTap: () => _selectLetter(i),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildQuizPlayground(BuildContext context, AppPalette palette) {
    return Container(
      padding: const EdgeInsets.all(24),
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
              TarsiusMascot(
                size: 74,
                mood: _mood,
                onTap: () => _playLetter(_quizTarget, mode: _harakat),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tebak Huruf Hijaiyah!',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Dengarkan bunyinya, lalu ketuk huruf yang benar.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            alignment: WrapAlignment.center,
            children: [
              StoryActionButton(
                label: 'Putar Suara Huruf',
                icon: Icons.volume_up_rounded,
                variant: StoryButtonVariant.ocean,
                onPressed: () => _playLetter(_quizTarget, mode: _harakat),
              ),
              StoryActionButton(
                label: _harakat == HarakatMode.base
                    ? 'Mode: Huruf Asli'
                    : 'Mode: Harakat Fathah',
                icon: Icons.swap_horiz_rounded,
                onPressed: () {
                  final next = _harakat == HarakatMode.base
                      ? HarakatMode.fathah
                      : HarakatMode.base;
                  setState(() => _harakat = next);
                  _playLetter(_quizTarget, mode: next);
                },
              ),
            ],
          ),
          const SizedBox(height: 24),
          Directionality(
            textDirection: TextDirection.rtl,
            child: Wrap(
              spacing: 16,
              runSpacing: 16,
              alignment: WrapAlignment.center,
              children: [
                for (final option in _quizOptions)
                  _HijaiyahQuizTile(
                    letter: option,
                    mode: _harakat,
                    isPicked: _quizPickedId == option.id && !_quizCorrect,
                    isCorrect: _quizCorrect && option.id == _quizTarget.id,
                    onTap: () => _handleQuizPick(option),
                  ),
              ],
            ),
          ),
          if (_quizFeedback != null) ...[
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _quizCorrect
                    ? palette.junglePrimary.withValues(alpha: 0.14)
                    : palette.mangoAccent.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: _quizCorrect
                      ? palette.junglePrimary
                      : palette.mangoShadow,
                  width: 2,
                ),
              ),
              child: Text(
                _quizFeedback!,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ),
          ],
          if (_quizCorrect) ...[
            const SizedBox(height: 18),
            StoryActionButton(
              label: 'Soal Hijaiyah Berikutnya',
              icon: Icons.arrow_forward_rounded,
              variant: StoryButtonVariant.accent,
              fullWidth: true,
              onPressed: () => _setupQuizRound(_quizRound + 1, speak: true),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTracePlayground(BuildContext context, AppPalette palette) {
    final letter = _selectedLetter;
    final crayons = [
      palette.junglePrimary,
      palette.oceanBlue,
      palette.coralRed,
      palette.berryPurple,
    ];
    final activeCrayon = crayons[_crayonIndex % crayons.length];

    return Container(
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
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Latihan Tulis: ${letter.nameId} (${letter.arabic})',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 6),
                    GestureDetector(
                      onTap: () => _playLetter(letter, mode: HarakatMode.base),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: palette.oceanBlue.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(12),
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
                              'Suara: "Ini huruf ${letter.nameId}"',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w800,
                                color: palette.oceanBlue,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Ikuti bayangan huruf di papan dengan jari atau mouse.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              StoryActionButton(
                label: 'Dengar',
                icon: Icons.volume_up_rounded,
                variant: StoryButtonVariant.ocean,
                onPressed: () => _playLetter(letter, mode: HarakatMode.base),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Interactive tracing canvas
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: AspectRatio(
                aspectRatio: 1.15,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(26),
                  child: Listener(
                    behavior: HitTestBehavior.opaque,
                    onPointerDown: (details) {
                      setState(() {
                        _isTouchingTraceCanvas = true;
                        _strokes.add(
                          _TraceStroke(
                            color: activeCrayon,
                            points: [details.localPosition],
                          ),
                        );
                      });
                    },
                    onPointerMove: (details) {
                      if (_strokes.isEmpty) return;
                      setState(() {
                        _strokes.last.points.add(details.localPosition);
                      });
                    },
                    onPointerUp: (_) {
                      setState(() => _isTouchingTraceCanvas = false);
                    },
                    onPointerCancel: (_) {
                      setState(() => _isTouchingTraceCanvas = false);
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: palette.warmSurface,
                        borderRadius: BorderRadius.circular(26),
                        border: Border.all(
                          color: palette.controlBorder,
                          width: 3,
                        ),
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          // Faded Hijaiyah guide glyph
                          IgnorePointer(
                            child: Text(
                              letter.arabic,
                              textDirection: TextDirection.rtl,
                              style: TextStyle(
                                fontSize: 195,
                                fontWeight: FontWeight.w800,
                                height: 1.1,
                                color: palette.inkPrimary.withValues(alpha: 0.14),
                              ),
                            ),
                          ),
                          Positioned.fill(
                            child: RepaintBoundary(
                              child: CustomPaint(
                                painter: _TraceCanvasPainter(strokes: _strokes),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Crayon color picker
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
                      width: _crayonIndex == i ? 46 : 38,
                      height: _crayonIndex == i ? 46 : 38,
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
                              size: 22,
                            )
                          : null,
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            alignment: WrapAlignment.center,
            children: [
              StoryActionButton(
                label: 'Hapus Papan',
                icon: Icons.cleaning_services_rounded,
                onPressed: () => setState(() => _strokes.clear()),
              ),
              StoryActionButton(
                label: 'Huruf Sebelumnya',
                icon: Icons.chevron_left_rounded,
                onPressed: () {
                  final prev = (_selectedIndex - 1 + HijaiyahCatalog.letters.length) %
                      HijaiyahCatalog.letters.length;
                  _selectLetter(prev);
                },
              ),
              StoryActionButton(
                label: 'Huruf Berikutnya',
                icon: Icons.chevron_right_rounded,
                variant: StoryButtonVariant.accent,
                onPressed: () {
                  final next =
                      (_selectedIndex + 1) % HijaiyahCatalog.letters.length;
                  _selectLetter(next);
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HarakatChip extends StatelessWidget {
  const _HarakatChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return GestureDetector(
      onTap: onTap,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? palette.mangoAccent : palette.warmSurface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected ? palette.mangoShadow : palette.controlBorder,
              width: 2,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w800,
              color: isSelected ? palette.onMangoAccent : palette.inkPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

class _HijaiyahBoardTile extends StatelessWidget {
  const _HijaiyahBoardTile({
    required this.letter,
    required this.mode,
    required this.colorIndex,
    required this.isSelected,
    required this.onTap,
  });

  final HijaiyahLetter letter;
  final HarakatMode mode;
  final int colorIndex;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final tileColors = [
      (palette.junglePrimary, palette.jungleShadow),
      (palette.oceanBlue, palette.oceanShadow),
      (palette.coralRed, palette.coralShadow),
      (palette.berryPurple, palette.berryShadow),
    ];
    final (accent, shadow) = tileColors[colorIndex % tileColors.length];

    final bg = isSelected ? palette.mangoAccent : palette.elevatedSurface;
    final lip = isSelected ? palette.mangoShadow : shadow;
    final glyphColor = isSelected ? palette.onMangoAccent : accent;
    final nameColor = isSelected ? palette.onMangoAccent : palette.inkPrimary;

    return Semantics(
      button: true,
      selected: isSelected,
      label: 'Huruf Hijaiyah ${letter.nameId}',
      child: GestureDetector(
        onTap: onTap,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: Container(
            width: 82,
            height: 92,
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: lip, width: 2.2),
              boxShadow: [
                BoxShadow(
                  color: lip,
                  offset: const Offset(0, 4.5),
                  blurRadius: 0,
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  letter.glyphFor(mode),
                  textDirection: TextDirection.rtl,
                  style: TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.w800,
                    height: 1.2,
                    color: glyphColor,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  letter.readingFor(mode),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: nameColor,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HijaiyahQuizTile extends StatelessWidget {
  const _HijaiyahQuizTile({
    required this.letter,
    required this.mode,
    required this.isPicked,
    required this.isCorrect,
    required this.onTap,
  });

  final HijaiyahLetter letter;
  final HarakatMode mode;
  final bool isPicked;
  final bool isCorrect;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final bg = isCorrect
        ? palette.junglePrimary
        : (isPicked ? palette.mangoAccent : palette.warmSurface);
    final lip = isCorrect
        ? palette.jungleShadow
        : (isPicked ? palette.mangoShadow : palette.controlBorder);
    final fg = isCorrect
        ? palette.onJunglePrimary
        : (isPicked ? palette.onMangoAccent : palette.inkPrimary);

    return GestureDetector(
      onTap: onTap,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: Container(
          width: 118,
          height: 118,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: lip, width: 2.6),
            boxShadow: [
              BoxShadow(
                color: lip,
                offset: const Offset(0, 6),
                blurRadius: 0,
              ),
            ],
          ),
          child: Text(
            letter.glyphFor(mode),
            textDirection: TextDirection.rtl,
            style: TextStyle(
              fontSize: 58,
              fontWeight: FontWeight.w800,
              height: 1.2,
              color: fg,
            ),
          ),
        ),
      ),
    );
  }
}

class _TraceCanvasPainter extends CustomPainter {
  const _TraceCanvasPainter({required this.strokes});

  final List<_TraceStroke> strokes;

  @override
  void paint(Canvas canvas, Size size) {
    for (final stroke in strokes) {
      if (stroke.points.isEmpty) continue;
      final paint = Paint()
        ..color = stroke.color
        ..strokeWidth = 14
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke;

      if (stroke.points.length == 1) {
        canvas.drawCircle(stroke.points.first, 7, Paint()..color = stroke.color);
        continue;
      }

      final path = Path()
        ..moveTo(stroke.points.first.dx, stroke.points.first.dy);
      for (var i = 1; i < stroke.points.length; i++) {
        path.lineTo(stroke.points[i].dx, stroke.points[i].dy);
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _TraceCanvasPainter oldDelegate) => true;
}
