import 'package:flutter/material.dart';

import '../models/phonics_curriculum.dart';
import '../services/foreground_timer.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/story_controls.dart';
import '../widgets/tarsius_mascot.dart';
import '../widgets/word_illustration.dart';

enum _LessonStage { explore, practice, completed }

class LessonPlayScreen extends StatefulWidget {
  const LessonPlayScreen({
    super.key,
    required this.controller,
    required this.lessonId,
    required this.title,
    required this.items,
    this.isSmartReview = false,
  });

  final AppController controller;
  final String lessonId;
  final String title;
  final List<PhonicsItem> items;
  final bool isSmartReview;

  @override
  State<LessonPlayScreen> createState() => _LessonPlayScreenState();
}

class _LessonPlayScreenState extends State<LessonPlayScreen> {
  _LessonStage _stage = _LessonStage.explore;
  int _index = 0;
  TarsiusMood _mood = TarsiusMood.calm;

  final Set<String> _neededHelpIds = <String>{};

  List<String> _choices = const [];
  String? _selectedChoice;
  bool _answeredCurrentCorrectly = false;
  String? _gentleFeedback;

  List<String> _availableTiles = const [];
  final List<int> _chosenTileIndices = <int>[];
  ForegroundTimer? _autoAdvanceTimer;
  bool _saving = false;

  bool get _guided =>
      !_answeredCurrentCorrectly && _neededHelpIds.contains(_currentItem.id);

  void _hint() {
    final item = _currentItem;
    final word = _isWordBuilderItem(item);
    final target = word ? item.parts[_chosenTileIndices.length] : item.display;
    setState(() {
      _neededHelpIds.add(item.id);
      _selectedChoice = null;
      _gentleFeedback = 'Ketuk keping "$target" dengan ikon tangan.';
    });
    widget.controller.speech.speakTile(target);
  }

  PhonicsItem get _currentItem => widget.items[_index];

  @override
  void dispose() {
    _autoAdvanceTimer?.cancel();
    super.dispose();
  }

  void _scheduleAutoAdvance() {
    _autoAdvanceTimer?.cancel();
    _autoAdvanceTimer = ForegroundTimer(const Duration(milliseconds: 1850), () {
      if (mounted &&
          _stage == _LessonStage.practice &&
          _answeredCurrentCorrectly) {
        _advancePractice();
      }
    });
  }

  bool _isWordBuilderItem(PhonicsItem item) {
    return item.parts.length >= 2 && item.display.length >= 4;
  }

  @override
  void initState() {
    super.initState();
    if (widget.isSmartReview) {
      _stage = _LessonStage.practice;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _prepareCurrentStep(speakPrompt: true);
    });
  }

  void _prepareCurrentStep({required bool speakPrompt}) {
    final item = _currentItem;
    if (_stage == _LessonStage.practice) {
      if (_isWordBuilderItem(item)) {
        final combined = <String>[...item.parts, ...item.distractors];
        final shift =
            item.id.codeUnits.fold<int>(0, (a, b) => a + b) % combined.length;
        _availableTiles = [
          ...combined.sublist(shift),
          ...combined.sublist(0, shift),
        ];
        _chosenTileIndices.clear();
      } else {
        final raw = <String>[item.display, ...item.distractors.take(2)];
        final shift =
            item.id.codeUnits.fold<int>(0, (a, b) => a + b) % raw.length;
        _choices = [...raw.sublist(shift), ...raw.sublist(0, shift)];
      }
      _selectedChoice = null;
      _answeredCurrentCorrectly = false;
      _gentleFeedback = null;
    }

    setState(() {
      _mood = TarsiusMood.speaking;
    });

    if (speakPrompt) {
      widget.controller.speech.speakItem(item.id, item.spokenPrompt);
    }
  }

  void _speakCurrent({required bool slow}) {
    final item = _currentItem;
    setState(() {
      _mood = TarsiusMood.speaking;
    });
    widget.controller.speech.speakItem(
      item.id,
      slow && item.parts.isNotEmpty
          ? item.parts.join(' ... ')
          : item.spokenPrompt,
      slow: slow,
    );
  }

  void _nextExploreStep() {
    if (_index < widget.items.length - 1) {
      setState(() {
        _index += 1;
      });
      _prepareCurrentStep(speakPrompt: true);
    } else {
      setState(() {
        _stage = _LessonStage.practice;
        _index = 0;
      });
      _prepareCurrentStep(speakPrompt: true);
    }
  }

  void _handleChoiceTap(String picked) {
    if (_answeredCurrentCorrectly) return;
    final item = _currentItem;

    if (picked == item.display) {
      setState(() {
        _selectedChoice = picked;
        _answeredCurrentCorrectly = true;
        _mood = TarsiusMood.happy;
        _gentleFeedback =
            'Hore, tepat! Ini bunyi "${item.display}" seperti pada kata ${item.anchorWord}.';
      });
      widget.controller.speech.playClip(
        'sfx_correct',
        'Hore, tepat sekali! Hebat!',
      );
      _scheduleAutoAdvance();
    } else {
      _neededHelpIds.add(item.id);
      setState(() {
        _selectedChoice = picked;
        _mood = TarsiusMood.calm;
        _gentleFeedback =
            'Keping itu berbunyi "$picked". Coba ketuk "${item.display}".';
      });
      _speakCurrent(slow: true);
    }
  }

  void _handleWordTileTap(int tileIndex) {
    if (_answeredCurrentCorrectly) return;
    if (_chosenTileIndices.contains(tileIndex)) return;

    final item = _currentItem;
    if (_chosenTileIndices.length >= item.parts.length) return;

    final tappedSyllable = _availableTiles[tileIndex];
    if (tappedSyllable != item.parts[_chosenTileIndices.length]) {
      _hint();
      return;
    }
    setState(() {
      _chosenTileIndices.add(tileIndex);
      _gentleFeedback = null;
      if (_chosenTileIndices.length == item.parts.length) {
        _answeredCurrentCorrectly = true;
        _mood = TarsiusMood.happy;
        _gentleFeedback =
            'Berhasil dirangkai! ${item.parts.join(" + ")} dibaca "${item.display}".';
      }
    });
    if (_answeredCurrentCorrectly) {
      widget.controller.speech.playClip(
        'sfx_word_correct',
        'Hebat sekali! Kamu berhasil merangkai katanya!',
      );
      _scheduleAutoAdvance();
    } else {
      widget.controller.speech.speakTile(tappedSyllable);
    }
  }

  void _removeSlotAt(int slotPosition) {
    if (_answeredCurrentCorrectly) return;
    if (slotPosition < 0 || slotPosition >= _chosenTileIndices.length) return;
    setState(() {
      _chosenTileIndices.removeAt(slotPosition);
      _gentleFeedback = null;
    });
  }

  Future<void> _advancePractice() async {
    if (_saving || !_answeredCurrentCorrectly) return;
    _autoAdvanceTimer?.cancel();
    if (_index < widget.items.length - 1) {
      setState(() {
        _index += 1;
      });
      _prepareCurrentStep(speakPrompt: true);
      return;
    }

    _saving = true;
    try {
      await widget.controller.recordLessonOutcome(
        lessonId: widget.lessonId,
        lessonTitle: widget.title,
        allPracticedItemIds: widget.items.map((e) => e.id).toSet(),
        neededHelpItemIds: _neededHelpIds,
        isSmartReview: widget.isSmartReview,
      );
    } finally {
      _saving = false;
    }

    if (mounted) {
      setState(() {
        _stage = _LessonStage.completed;
        _mood = TarsiusMood.happy;
      });
      widget.controller.speech.playClip(
        'sfx_lesson_done',
        'Hore! Pos belajar selesai! Kamu hebat sekali!',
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
              tooltip: 'Keluar ke Peta Pulau',
              icon: const Icon(Icons.close_rounded, size: 28),
              onPressed: () {
                widget.controller.speech.stop();
                Navigator.of(context).pop();
              },
            ),
          ),
          title: Text(
            widget.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 14),
              child: StatusTag(
                label: _stage == _LessonStage.completed
                    ? 'Selesai!'
                    : '${_index + 1}/${widget.items.length}',
                icon: Icons.star_rounded,
                emphasized: _stage == _LessonStage.completed,
              ),
            ),
          ],
        ),
        bottomNavigationBar: _stage != _LessonStage.explore
            ? null
            : SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
                  child: Align(
                    heightFactor: 1,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 760),
                      child: StoryActionButton(
                        label: _index < widget.items.length - 1
                            ? 'Lanjut ke Bunyi Berikutnya'
                            : 'Lanjut ke Tahap Bermain',
                        icon: Icons.arrow_forward_rounded,
                        variant: StoryButtonVariant.accent,
                        fullWidth: true,
                        onPressed: _nextExploreStep,
                      ),
                    ),
                  ),
                ),
              ),
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final horizontalPad = constraints.maxWidth >= 640 ? 32.0 : 16.0;
              return SingleChildScrollView(
                key: ValueKey((_stage, _index)),
                primary: false,
                padding: EdgeInsets.fromLTRB(
                  horizontalPad,
                  8,
                  horizontalPad,
                  32,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 760),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (_stage != _LessonStage.completed) ...[
                          StarProgressBar(
                            currentStep: _index,
                            totalSteps: widget.items.length,
                          ),
                          const SizedBox(height: 16),
                        ],
                        TweenAnimationBuilder<double>(
                          duration: context.reduceMotion
                              ? Duration.zero
                              : const Duration(milliseconds: 220),
                          tween: Tween(
                            begin: context.reduceMotion ? 1.0 : .96,
                            end: 1.0,
                          ),
                          curve: Curves.easeOut,
                          builder: (context, value, child) => Transform.scale(
                            scale: value,
                            alignment: Alignment.topCenter,
                            child: child,
                          ),
                          child: switch (_stage) {
                            _LessonStage.explore => _buildExploreBody(
                              context,
                              palette,
                            ),
                            _LessonStage.practice => _buildPracticeBody(
                              context,
                              palette,
                            ),
                            _LessonStage.completed => _buildCompletedBody(
                              context,
                              palette,
                            ),
                          },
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

  Widget _buildExploreBody(BuildContext context, AppPalette palette) {
    final item = _currentItem;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(24),
          decoration: AppTheme.paper(palette),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  TarsiusMascot(
                    size: 74,
                    mood: _mood,
                    onTap: () => _speakCurrent(slow: false),
                  ),
                  const SizedBox(width: 14),
                  Flexible(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: palette.warmSurface,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: palette.controlBorder,
                          width: 1.8,
                        ),
                      ),
                      child: Text(
                        item.phoneticHint,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  vertical: 24,
                  horizontal: 20,
                ),
                decoration: BoxDecoration(
                  color: palette.warmSurface,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: palette.mangoShadow, width: 2.2),
                ),
                child: Column(
                  children: [
                    Wrap(
                      spacing: 22,
                      runSpacing: 16,
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        WordPictureBadge(word: item.pictureWord, size: 84),
                        Text(
                          item.display,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 78,
                            fontWeight: FontWeight.w900,
                            height: 1.0,
                            color: palette.inkPrimary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      item.anchorWord,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ],
                ),
              ),
              if (item.parts.length >= 2) ...[
                const SizedBox(height: 20),
                Text(
                  'Ketuk huruf untuk mendengar bunyinya.',
                  style: Theme.of(context).textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 14,
                  runSpacing: 14,
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    for (var i = 0; i < item.parts.length; i++) ...[
                      if (i > 0)
                        Icon(
                          Icons.add_circle_rounded,
                          size: 28,
                          color: palette.mangoShadow,
                        ),
                      PhonicsTileButton(
                        text: item.parts[i],
                        sublabel: 'Ketuk',
                        onPressed: () {
                          widget.controller.speech.speakTile(item.parts[i]);
                        },
                        semanticLabel:
                            'Bunyikan keping ${i + 1}: ${item.parts[i]}',
                      ),
                    ],
                  ],
                ),
              ],
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: palette.paperBackground,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: palette.controlBorder, width: 1.6),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.lightbulb_rounded,
                      size: 22,
                      color: palette.mangoShadow,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        item.mouthTip,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: palette.inkPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                alignment: WrapAlignment.center,
                children: [
                  StoryActionButton(
                    label: 'Dengar Bunyi Jelas',
                    icon: Icons.volume_up_rounded,
                    variant: StoryButtonVariant.ocean,
                    onPressed: () => _speakCurrent(slow: false),
                  ),
                  StoryActionButton(
                    label: 'Dengar Pelan',
                    icon: Icons.slow_motion_video_rounded,
                    variant: StoryButtonVariant.secondary,
                    onPressed: () => _speakCurrent(slow: true),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPracticeBody(BuildContext context, AppPalette palette) {
    final item = _currentItem;
    final isWord = _isWordBuilderItem(item);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: AppTheme.paper(palette),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  TarsiusMascot(
                    size: 74,
                    mood: _mood,
                    onTap: () => _speakCurrent(slow: false),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isWord
                              ? 'Susun suku kata.'
                              : 'Dengar, lalu pilih bunyinya.',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            WordPictureBadge(word: item.pictureWord, size: 42),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                item.anchorWord,
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  StoryActionButton(
                    label: 'Dengar lagi',
                    icon: Icons.volume_up_rounded,
                    variant: StoryButtonVariant.ocean,
                    onPressed: () => _speakCurrent(slow: false),
                  ),
                  StoryActionButton(
                    label: 'Pelan',
                    icon: Icons.hearing_rounded,
                    variant: StoryButtonVariant.secondary,
                    onPressed: () => _speakCurrent(slow: true),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              if (!_answeredCurrentCorrectly)
                Center(
                  child: TextButton.icon(
                    onPressed: _hint,
                    icon: const Icon(Icons.touch_app_rounded),
                    label: const Text('Bantu aku'),
                  ),
                ),
              if (isWord)
                _buildWordBuilderControls(context, palette, item)
              else
                _buildSoundMatchingControls(context, item),
              if (_gentleFeedback != null) ...[
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: _answeredCurrentCorrectly
                        ? palette.junglePrimary.withValues(alpha: 0.14)
                        : palette.mangoAccent.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: _answeredCurrentCorrectly
                          ? palette.junglePrimary
                          : palette.mangoShadow,
                      width: 2.2,
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        _answeredCurrentCorrectly
                            ? Icons.star_rounded
                            : Icons.tips_and_updates_rounded,
                        size: 26,
                        color: _answeredCurrentCorrectly
                            ? palette.junglePrimary
                            : palette.mangoShadow,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _gentleFeedback!,
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        if (_answeredCurrentCorrectly) ...[
          const SizedBox(height: 20),
          StoryActionButton(
            label: _index < widget.items.length - 1
                ? 'Lanjut ke Soal Berikutnya'
                : 'Lihat Hasil Pos Belajar',
            icon: Icons.arrow_forward_rounded,
            variant: StoryButtonVariant.accent,
            fullWidth: true,
            onPressed: _advancePractice,
          ),
        ],
      ],
    );
  }

  Widget _buildSoundMatchingControls(BuildContext context, PhonicsItem item) {
    return Wrap(
      spacing: 16,
      runSpacing: 16,
      alignment: WrapAlignment.center,
      children: [
        for (final choice in _choices)
          PhonicsTileButton(
            text: choice,
            minWidth: 78,
            isHint: _guided && choice == item.display,
            isSelected: _selectedChoice == choice && !_answeredCurrentCorrectly,
            isCorrect: _answeredCurrentCorrectly && choice == item.display,
            onPressed: _answeredCurrentCorrectly
                ? null
                : () => _handleChoiceTap(choice),
            semanticLabel: 'Pilih bunyi $choice',
          ),
      ],
    );
  }

  Widget _buildWordBuilderControls(
    BuildContext context,
    AppPalette palette,
    PhonicsItem item,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: palette.warmSurface,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: palette.controlBorder, width: 2),
          ),
          child: Column(
            children: [
              Wrap(
                spacing: 12,
                runSpacing: 12,
                alignment: WrapAlignment.center,
                children: [
                  for (var slot = 0; slot < item.parts.length; slot++)
                    if (slot < _chosenTileIndices.length)
                      PhonicsTileButton(
                        text: _availableTiles[_chosenTileIndices[slot]],
                        sublabel: _answeredCurrentCorrectly ? null : 'Lepas',
                        isCorrect: _answeredCurrentCorrectly,
                        isSelected: !_answeredCurrentCorrectly,
                        onPressed: _answeredCurrentCorrectly
                            ? null
                            : () => _removeSlotAt(slot),
                        semanticLabel:
                            'Kotak ${slot + 1} berisi ${_availableTiles[_chosenTileIndices[slot]]}, ketuk untuk melepas',
                      )
                    else
                      Container(
                        width: 102,
                        height: 78,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: palette.elevatedSurface,
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(
                            color: palette.controlBorder,
                            width: 2.2,
                          ),
                        ),
                        child: Text(
                          'Suku ${slot + 1}',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Text(
          _answeredCurrentCorrectly
              ? item.display
              : 'Pilih suku kata ${_chosenTileIndices.length + 1}.',
          style: Theme.of(context).textTheme.labelLarge,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 14,
          runSpacing: 14,
          alignment: WrapAlignment.center,
          children: [
            for (var idx = 0; idx < _availableTiles.length; idx++)
              PhonicsTileButton(
                minWidth: 78,
                text: _availableTiles[idx],
                isHint:
                    _guided &&
                    !_chosenTileIndices.contains(idx) &&
                    _availableTiles[idx] ==
                        item.parts[_chosenTileIndices.length],
                isSelected: _chosenTileIndices.contains(idx),
                onPressed:
                    _chosenTileIndices.contains(idx) ||
                        _answeredCurrentCorrectly
                    ? null
                    : () => _handleWordTileTap(idx),
                semanticLabel: _chosenTileIndices.contains(idx)
                    ? 'Keping ${_availableTiles[idx]} sudah dipakai'
                    : 'Gunakan keping suku kata ${_availableTiles[idx]}',
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildCompletedBody(BuildContext context, AppPalette palette) {
    final total = widget.items.length;

    return Container(
      padding: const EdgeInsets.all(28),
      decoration: AppTheme.paper(palette),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.star_rounded, size: 36, color: palette.mangoAccent),
              const SizedBox(width: 8),
              Icon(Icons.star_rounded, size: 48, color: palette.mangoAccent),
              const SizedBox(width: 8),
              Icon(Icons.star_rounded, size: 36, color: palette.mangoAccent),
            ],
          ),
          const SizedBox(height: 12),
          const Center(
            child: TarsiusMascot(
              size: 112,
              mood: TarsiusMood.happy,
              semanticLabel: 'Tarsius Kecil merayakan selesainya pos belajar',
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Hore! Pos "${widget.title}" Selesai Dipelajari!',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 10),
          Text(
            'Hebat! Kamu menuntaskan $total tantangan.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          if (_neededHelpIds.isNotEmpty) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: palette.warmSurface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: palette.controlBorder, width: 1.8),
              ),
              child: Text(
                'Yuk, main lagi nanti! Ada ${_neededHelpIds.length} latihan di Dermaga Ulang Pintar.',
                textAlign: TextAlign.center,
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: palette.inkPrimary),
              ),
            ),
          ],
          const SizedBox(height: 24),
          StoryActionButton(
            label: 'Kembali ke Peta Pulau Nusantara',
            icon: Icons.explore_rounded,
            variant: StoryButtonVariant.accent,
            fullWidth: true,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}
