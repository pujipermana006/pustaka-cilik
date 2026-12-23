import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../models/matching_worksheets.dart';
import '../services/foreground_timer.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/story_controls.dart';
import '../widgets/tarsius_mascot.dart';
import '../widgets/worksheet_art.dart';

enum _WorksheetMode { connectLines, oddOneOut, stemLab, circleSame }

class MatchingPlaygroundScreen extends StatefulWidget {
  const MatchingPlaygroundScreen({super.key, required this.controller});

  final AppController controller;

  @override
  State<MatchingPlaygroundScreen> createState() =>
      _MatchingPlaygroundScreenState();
}

class _MatchingPlaygroundScreenState extends State<MatchingPlaygroundScreen> {
  _WorksheetMode _mode = _WorksheetMode.connectLines;
  ForegroundTimer? _autoNextTimer;

  // Connect-lines worksheet state
  int _worksheetIndex = 0;
  int? _selectedLeftIndex;
  final Map<int, int> _matchedConnections = <int, int>{};
  String? _lineFeedback;
  TarsiusMood _mood = TarsiusMood.happy;

  // Odd-one-out state (Beda Warna, Jenis, Bentuk)
  OddCategory? _oddFilter;
  int _oddIndexInFiltered = 0;
  int? _oddPickedIndex;
  bool _oddAnsweredCorrect = false;
  int _oddStars = 0;
  String? _oddFeedback;

  // STEM Lab state (Pola, Berhitung, Ukuran)
  StemKind? _stemFilter;
  int _stemIndexInFiltered = 0;
  int? _stemPickedIndex;
  bool _stemAnsweredCorrect = false;
  int _stemStars = 0;
  String? _stemFeedback;

  // Circle-same worksheet state
  int _findRoundIndex = 0;
  final Set<int> _foundIndices = <int>{};
  int? _wrongTapIndex;
  String? _findFeedback;

  @override
  void dispose() {
    _autoNextTimer?.cancel();
    super.dispose();
  }

  void _scheduleAutoNext(VoidCallback action, {int ms = 1250}) {
    widget.controller.reward('match');
    _autoNextTimer?.cancel();
    _autoNextTimer = ForegroundTimer(Duration(milliseconds: ms), () {
      if (mounted) {
        action();
      }
    });
  }

  MatchingWorksheet get _worksheet =>
      MatchingCatalog.worksheets[_worksheetIndex];

  FindSameRound get _findRound =>
      MatchingCatalog.findSameRounds[_findRoundIndex];

  List<OddOneOutRound> get _filteredOddRounds {
    if (_oddFilter == null) return MatchingCatalog.oddOneOutRounds;
    return MatchingCatalog.oddOneOutRounds
        .where((r) => r.category == _oddFilter)
        .toList();
  }

  OddOneOutRound get _currentOddRound {
    final list = _filteredOddRounds;
    return list[_oddIndexInFiltered % list.length];
  }

  List<StemRound> get _filteredStemRounds {
    if (_stemFilter == null) return MatchingCatalog.stemRounds;
    return MatchingCatalog.stemRounds
        .where((r) => r.kind == _stemFilter)
        .toList();
  }

  StemRound get _currentStemRound {
    final list = _filteredStemRounds;
    return list[_stemIndexInFiltered % list.length];
  }

  static const _lineColors = [
    Color(0xFF24B47E),
    Color(0xFF2EA3F2),
    Color(0xFFFF6B6B),
    Color(0xFF8B6CF6),
  ];

  void _selectWorksheet(int index) {
    _autoNextTimer?.cancel();
    setState(() {
      _worksheetIndex = index;
      _selectedLeftIndex = null;
      _matchedConnections.clear();
      _lineFeedback = null;
      _mood = TarsiusMood.happy;
    });
  }

  void _handleLeftTap(int leftIndex) {
    if (_matchedConnections.containsKey(leftIndex)) return;
    setState(() {
      _selectedLeftIndex = leftIndex;
      _lineFeedback =
          'Bagus! Sekarang ketuk pasangan untuk ${_worksheet.pairs[leftIndex].left.label} di sebelah kanan.';
      _mood = TarsiusMood.calm;
    });
  }

  void _handleRightTap(int rightVisualRow) {
    if (_matchedConnections.containsValue(rightVisualRow)) return;
    final leftIndex = _selectedLeftIndex;
    if (leftIndex == null) {
      setState(() {
        _lineFeedback = 'Ketuk dulu satu gambar di sebelah kiri ya!';
      });
      return;
    }

    final expectedPairIndex = _worksheet.rightOrder[rightVisualRow];
    if (expectedPairIndex == leftIndex) {
      final pair = _worksheet.pairs[leftIndex];
      setState(() {
        _matchedConnections[leftIndex] = rightVisualRow;
        _selectedLeftIndex = null;
        _mood = TarsiusMood.happy;
        final done = _matchedConnections.length == _worksheet.pairs.length;
        _lineFeedback = done
            ? 'Hore! Semua pasangan di ${_worksheet.title} selesai! Lanjut lembar berikutnya...'
            : 'Tepat sekali! ${pair.left.label} cocok dengan ${pair.right.label}.';
      });
      if (_matchedConnections.length == _worksheet.pairs.length) {
        widget.controller.speech.playClip(
          'sfx_lesson_done',
          'Hore! Lembar kerja selesai! Kamu hebat sekali!',
        );
        _scheduleAutoNext(() {
          if (_mode == _WorksheetMode.connectLines) {
            _selectWorksheet(
              (_worksheetIndex + 1) % MatchingCatalog.worksheets.length,
            );
          }
        }, ms: 1450);
      } else {
        widget.controller.speech.playClip(
          'sfx_correct',
          'Hore, tepat sekali! Hebat!',
        );
      }
    } else {
      setState(() {
        _mood = TarsiusMood.calm;
        _lineFeedback =
            'Belum cocok, coba perhatikan bentuknya pelan-pelan dan pilih pasangan yang tepat ya!';
      });
      widget.controller.speech.playClip(
        'sfx_try_again',
        'Yuk, coba lagi pelan-pelan ya.',
      );
    }
  }

  void _setOddFilter(OddCategory? category) {
    _autoNextTimer?.cancel();
    setState(() {
      _oddFilter = category;
      _oddIndexInFiltered = 0;
      _oddPickedIndex = null;
      _oddAnsweredCorrect = false;
      _oddFeedback = null;
      _mood = TarsiusMood.happy;
    });
  }

  void _handleOddPick(int index) {
    if (_oddAnsweredCorrect) return;
    final round = _currentOddRound;
    if (index == round.oddIndex) {
      setState(() {
        _oddPickedIndex = index;
        _oddAnsweredCorrect = true;
        _oddStars += 1;
        _mood = TarsiusMood.happy;
        _oddFeedback = 'Hore, tepat! ${round.explanation}';
      });
      widget.controller.speech.playClip(
        'sfx_correct',
        'Hore, tepat sekali! Hebat!',
      );
      _scheduleAutoNext(() {
        if (_mode == _WorksheetMode.oddOneOut && _oddAnsweredCorrect) {
          _nextOddRound();
        }
      });
    } else {
      setState(() {
        _oddPickedIndex = index;
        _mood = TarsiusMood.calm;
        _oddFeedback =
            'Belum yang itu, coba bandingkan ${round.categoryLabel.toLowerCase()} keempat gambar di atas ya!';
      });
      widget.controller.speech.playClip(
        'sfx_try_again',
        'Yuk, coba lihat sekali lagi pelan-pelan ya.',
      );
    }
  }

  void _nextOddRound() {
    _autoNextTimer?.cancel();
    setState(() {
      _oddIndexInFiltered =
          (_oddIndexInFiltered + 1) % _filteredOddRounds.length;
      _oddPickedIndex = null;
      _oddAnsweredCorrect = false;
      _oddFeedback = null;
      _mood = TarsiusMood.happy;
    });
  }

  void _setStemFilter(StemKind? kind) {
    _autoNextTimer?.cancel();
    setState(() {
      _stemFilter = kind;
      _stemIndexInFiltered = 0;
      _stemPickedIndex = null;
      _stemAnsweredCorrect = false;
      _stemFeedback = null;
      _mood = TarsiusMood.happy;
    });
  }

  void _handleStemPick(int index) {
    if (_stemAnsweredCorrect) return;
    final round = _currentStemRound;
    if (index == round.correctIndex) {
      setState(() {
        _stemPickedIndex = index;
        _stemAnsweredCorrect = true;
        _stemStars += 1;
        _mood = TarsiusMood.happy;
        _stemFeedback = 'Hore, cerdas sekali! ${round.explanation}';
      });
      widget.controller.speech.playClip(
        'sfx_correct',
        'Hore, tepat sekali! Hebat!',
      );
      _scheduleAutoNext(() {
        if (_mode == _WorksheetMode.stemLab && _stemAnsweredCorrect) {
          _nextStemRound();
        }
      });
    } else {
      setState(() {
        _stemPickedIndex = index;
        _mood = TarsiusMood.calm;
        _stemFeedback =
            'Belum tepat, ayo perhatikan polanya atau hitung pelan-pelan satu per satu ya!';
      });
      widget.controller.speech.playClip(
        'sfx_try_again',
        'Yuk, coba sekali lagi pelan-pelan ya.',
      );
    }
  }

  void _nextStemRound() {
    _autoNextTimer?.cancel();
    setState(() {
      _stemIndexInFiltered =
          (_stemIndexInFiltered + 1) % _filteredStemRounds.length;
      _stemPickedIndex = null;
      _stemAnsweredCorrect = false;
      _stemFeedback = null;
      _mood = TarsiusMood.happy;
    });
  }

  void _selectFindRound(int index) {
    _autoNextTimer?.cancel();
    setState(() {
      _findRoundIndex = index;
      _foundIndices.clear();
      _wrongTapIndex = null;
      _findFeedback = null;
      _mood = TarsiusMood.happy;
    });
  }

  int get _totalTargetsInRound {
    return _findRound.grid
        .where((item) => item.id == _findRound.target.id)
        .length;
  }

  void _handleGridTap(int gridIndex) {
    if (_foundIndices.contains(gridIndex)) return;
    final tapped = _findRound.grid[gridIndex];
    if (tapped.id == _findRound.target.id) {
      setState(() {
        _foundIndices.add(gridIndex);
        _wrongTapIndex = null;
        _mood = TarsiusMood.happy;
        final done = _foundIndices.length == _totalTargetsInRound;
        _findFeedback = done
            ? 'Hebat! Semua $_totalTargetsInRound gambar ${_findRound.target.label} ketemu! Lanjut lembar berikutnya...'
            : 'Ketemu ${_foundIndices.length} dari $_totalTargetsInRound gambar ${_findRound.target.label}!';
      });
      if (_foundIndices.length == _totalTargetsInRound) {
        widget.controller.speech.playClip(
          'sfx_lesson_done',
          'Hore! Semua gambar yang sama berhasil ditemukan!',
        );
        _scheduleAutoNext(() {
          if (_mode == _WorksheetMode.circleSame) {
            _selectFindRound(
              (_findRoundIndex + 1) % MatchingCatalog.findSameRounds.length,
            );
          }
        }, ms: 1450);
      } else {
        widget.controller.speech.playClip('sfx_correct', 'Hore, tepat sekali!');
      }
    } else {
      setState(() {
        _wrongTapIndex = gridIndex;
        _mood = TarsiusMood.calm;
        _findFeedback =
            'Itu gambar ${tapped.label}. Yuk cari gambar ${_findRound.target.label} yang sama dengan contoh di atas!';
      });
      widget.controller.speech.playClip(
        'sfx_try_again',
        'Yuk, coba cari gambar yang sama ya.',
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
                _autoNextTimer?.cancel();
                widget.controller.speech.stop();
                Navigator.of(context).pop();
              },
            ),
          ),
          title: const Text('Lembar Cocokkan & STEM', maxLines: 2),
          actions: [
            if (_mode == _WorksheetMode.oddOneOut)
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: StatusTag(
                  label: '$_oddStars Bintang',
                  icon: Icons.star_rounded,
                  emphasized: true,
                ),
              )
            else if (_mode == _WorksheetMode.stemLab)
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: StatusTag(
                  label: '$_stemStars Bintang',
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
                padding: EdgeInsets.fromLTRB(pad, 8, pad, 36),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 960),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildModeSwitcher(),
                        const SizedBox(height: 18),
                        switch (_mode) {
                          _WorksheetMode.connectLines =>
                            _buildConnectLinesSection(context, palette),
                          _WorksheetMode.oddOneOut => _buildOddOneOutSection(
                            context,
                            palette,
                          ),
                          _WorksheetMode.stemLab => _buildStemLabSection(
                            context,
                            palette,
                          ),
                          _WorksheetMode.circleSame => _buildCircleSameSection(
                            context,
                            palette,
                          ),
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

  Widget _buildModeSwitcher() {
    return StoryModes(
      children: [
        StoryActionButton(
          label: 'Tarik Garis',
          icon: Icons.timeline_rounded,
          variant: _mode == _WorksheetMode.connectLines
              ? StoryButtonVariant.jungle
              : StoryButtonVariant.secondary,
          onPressed: () {
            _autoNextTimer?.cancel();
            setState(() => _mode = _WorksheetMode.connectLines);
          },
        ),
        StoryActionButton(
          label: 'Pilih yang Berbeda',
          icon: Icons.filter_center_focus_rounded,
          variant: _mode == _WorksheetMode.oddOneOut
              ? StoryButtonVariant.coral
              : StoryButtonVariant.secondary,
          onPressed: () {
            _autoNextTimer?.cancel();
            setState(() => _mode = _WorksheetMode.oddOneOut);
          },
        ),
        StoryActionButton(
          label: 'Tantangan STEM',
          icon: Icons.science_rounded,
          variant: _mode == _WorksheetMode.stemLab
              ? StoryButtonVariant.accent
              : StoryButtonVariant.secondary,
          onPressed: () {
            _autoNextTimer?.cancel();
            setState(() => _mode = _WorksheetMode.stemLab);
          },
        ),
        StoryActionButton(
          label: 'Lingkari yang Sama',
          icon: Icons.grid_view_rounded,
          variant: _mode == _WorksheetMode.circleSame
              ? StoryButtonVariant.ocean
              : StoryButtonVariant.secondary,
          onPressed: () {
            _autoNextTimer?.cancel();
            setState(() => _mode = _WorksheetMode.circleSame);
          },
        ),
      ],
    );
  }

  Widget _buildConnectLinesSection(BuildContext context, AppPalette palette) {
    final ws = _worksheet;
    final allMatched = _matchedConnections.length == ws.pairs.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DropdownButtonFormField<int>(
          initialValue: _worksheetIndex,
          key: ValueKey(_worksheetIndex),
          isExpanded: true,
          selectedItemBuilder: (context) => [
            for (final sheet in MatchingCatalog.worksheets)
              Center(
                child: Text(
                  sheet.numberLabel,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
          ],
          itemHeight: null,
          items: [
            for (final (index, sheet) in MatchingCatalog.worksheets.indexed)
              DropdownMenuItem(
                value: index,
                child: Text(
                  '${sheet.numberLabel} · ${sheet.title}',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ),
          ],
          onChanged: (value) {
            if (value != null) _selectWorksheet(value);
          },
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: AppTheme.paper(palette),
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
                        Text(
                          ws.title,
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          ws.instruction,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              _WorksheetConnectionBoard(
                worksheet: ws,
                selectedLeftIndex: _selectedLeftIndex,
                matchedConnections: _matchedConnections,
                lineColors: _lineColors,
                onTapLeft: _handleLeftTap,
                onTapRight: _handleRightTap,
              ),
              if (_lineFeedback != null) ...[
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: allMatched
                        ? palette.junglePrimary.withValues(alpha: 0.14)
                        : palette.warmSurface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: allMatched
                          ? palette.junglePrimary
                          : palette.controlBorder,
                      width: 2,
                    ),
                  ),
                  child: Text(
                    _lineFeedback!,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ),
              ],
              const SizedBox(height: 18),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                alignment: WrapAlignment.center,
                children: [
                  StoryActionButton(
                    label: 'Ulangi Lembar Ini',
                    icon: Icons.refresh_rounded,
                    onPressed: () => _selectWorksheet(_worksheetIndex),
                  ),
                  StoryActionButton(
                    label: 'Lembar Berikutnya',
                    icon: Icons.arrow_forward_rounded,
                    variant: StoryButtonVariant.accent,
                    onPressed: () {
                      final next =
                          (_worksheetIndex + 1) %
                          MatchingCatalog.worksheets.length;
                      _selectWorksheet(next);
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildOddOneOutSection(BuildContext context, AppPalette palette) {
    final round = _currentOddRound;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: [
            _FilterChip(
              label: 'Semua (${MatchingCatalog.oddOneOutRounds.length} Soal)',
              selected: _oddFilter == null,
              onTap: () => _setOddFilter(null),
            ),
            _FilterChip(
              label: 'Beda Warna (5)',
              selected: _oddFilter == OddCategory.color,
              onTap: () => _setOddFilter(OddCategory.color),
            ),
            _FilterChip(
              label: 'Beda Jenis (5)',
              selected: _oddFilter == OddCategory.type,
              onTap: () => _setOddFilter(OddCategory.type),
            ),
            _FilterChip(
              label: 'Beda Bentuk (5)',
              selected: _oddFilter == OddCategory.shape,
              onTap: () => _setOddFilter(OddCategory.shape),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(22),
          decoration: AppTheme.paper(palette),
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
                        StatusTag(
                          label:
                              '${round.categoryLabel} • Soal ${_oddIndexInFiltered + 1}/${_filteredOddRounds.length}',
                          icon: Icons.auto_awesome_rounded,
                          emphasized: true,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          round.question,
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: round.items.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                          childAspectRatio: 1.05,
                        ),
                    itemBuilder: (context, idx) {
                      final item = round.items[idx];
                      final isCorrectPicked =
                          _oddAnsweredCorrect && idx == round.oddIndex;
                      final isWrongPicked =
                          !_oddAnsweredCorrect && _oddPickedIndex == idx;

                      return GestureDetector(
                        onTap: () => _handleOddPick(idx),
                        child: MouseRegion(
                          cursor: SystemMouseCursors.click,
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 140),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: isCorrectPicked
                                  ? palette.junglePrimary.withValues(
                                      alpha: 0.18,
                                    )
                                  : (isWrongPicked
                                        ? palette.coralRed.withValues(
                                            alpha: 0.16,
                                          )
                                        : palette.warmSurface),
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(
                                color: isCorrectPicked
                                    ? palette.junglePrimary
                                    : (isWrongPicked
                                          ? palette.coralRed
                                          : palette.controlBorder),
                                width: isCorrectPicked ? 3.6 : 2.2,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: isCorrectPicked
                                      ? palette.jungleShadow
                                      : palette.controlBorder,
                                  offset: const Offset(0, 5),
                                  blurRadius: 0,
                                ),
                              ],
                            ),
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    _TokenArtBox(token: item, size: 86),
                                    const SizedBox(height: 8),
                                    Text(
                                      item.label,
                                      textAlign: TextAlign.center,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(
                                        context,
                                      ).textTheme.titleMedium,
                                    ),
                                  ],
                                ),
                                if (isCorrectPicked)
                                  Positioned(
                                    top: 0,
                                    right: 0,
                                    child: Icon(
                                      Icons.star_rounded,
                                      size: 30,
                                      color: palette.junglePrimary,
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
              if (_oddFeedback != null) ...[
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: _oddAnsweredCorrect
                        ? palette.junglePrimary.withValues(alpha: 0.14)
                        : palette.mangoAccent.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: _oddAnsweredCorrect
                          ? palette.junglePrimary
                          : palette.mangoShadow,
                      width: 2,
                    ),
                  ),
                  child: Text(
                    _oddFeedback!,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ),
              ],
              if (_oddAnsweredCorrect) ...[
                const SizedBox(height: 18),
                StoryActionButton(
                  label: 'Soal Cari Beda Berikutnya',
                  icon: Icons.arrow_forward_rounded,
                  variant: StoryButtonVariant.accent,
                  fullWidth: true,
                  onPressed: _nextOddRound,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStemLabSection(BuildContext context, AppPalette palette) {
    final round = _currentStemRound;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: [
            _FilterChip(
              label: 'Semua STEM (${MatchingCatalog.stemRounds.length})',
              selected: _stemFilter == null,
              onTap: () => _setStemFilter(null),
            ),
            _FilterChip(
              label: 'Pola Logika',
              selected: _stemFilter == StemKind.pattern,
              onTap: () => _setStemFilter(StemKind.pattern),
            ),
            _FilterChip(
              label: 'Berhitung Visual',
              selected: _stemFilter == StemKind.counting,
              onTap: () => _setStemFilter(StemKind.counting),
            ),
            _FilterChip(
              label: 'Banding Ukuran',
              selected: _stemFilter == StemKind.sizeCompare,
              onTap: () => _setStemFilter(StemKind.sizeCompare),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(22),
          decoration: AppTheme.paper(palette),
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
                        StatusTag(
                          label:
                              '${round.badgeLabel} • Soal ${_stemIndexInFiltered + 1}/${_filteredStemRounds.length}',
                          icon: Icons.science_rounded,
                          emphasized: true,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          round.question,
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              if (round.kind == StemKind.pattern) ...[
                // Pattern display strip [ A, B, A, ? ]
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: palette.warmSurface,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: palette.controlBorder, width: 2),
                  ),
                  child: Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      for (final token in round.sequence)
                        _TokenArtBox(token: token, size: 70),
                      Container(
                        width: 70,
                        height: 70,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: _stemAnsweredCorrect
                              ? palette.junglePrimary.withValues(alpha: 0.16)
                              : palette.elevatedSurface,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: _stemAnsweredCorrect
                                ? palette.junglePrimary
                                : palette.mangoShadow,
                            width: 3,
                          ),
                        ),
                        child: _stemAnsweredCorrect
                            ? _TokenArtBox(
                                token: round.choiceTokens[round.correctIndex],
                                size: 62,
                              )
                            : Text(
                                '?',
                                style: TextStyle(
                                  fontSize: 36,
                                  fontWeight: FontWeight.w900,
                                  color: palette.mangoShadow,
                                ),
                              ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Wrap(
                  spacing: 14,
                  runSpacing: 14,
                  alignment: WrapAlignment.center,
                  children: [
                    for (var i = 0; i < round.choiceTokens.length; i++)
                      _StemChoiceCard(
                        isCorrect:
                            _stemAnsweredCorrect && i == round.correctIndex,
                        isWrong: !_stemAnsweredCorrect && _stemPickedIndex == i,
                        onTap: () => _handleStemPick(i),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _TokenArtBox(
                              token: round.choiceTokens[i],
                              size: 74,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              round.choiceTokens[i].label,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ] else if (round.kind == StemKind.counting &&
                  round.countToken != null) ...[
                // Visual counting tray
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: palette.warmSurface,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: palette.controlBorder, width: 2),
                  ),
                  child: Wrap(
                    spacing: 14,
                    runSpacing: 14,
                    alignment: WrapAlignment.center,
                    children: [
                      for (var i = 0; i < round.countTarget; i++)
                        _TokenArtBox(token: round.countToken!, size: 74),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                Wrap(
                  spacing: 16,
                  runSpacing: 14,
                  alignment: WrapAlignment.center,
                  children: [
                    for (var i = 0; i < round.choiceNumbers.length; i++)
                      PhonicsTileButton(
                        text: '${round.choiceNumbers[i]}',
                        minWidth: 100,
                        isCorrect:
                            _stemAnsweredCorrect && i == round.correctIndex,
                        isSelected:
                            !_stemAnsweredCorrect && _stemPickedIndex == i,
                        onPressed: () => _handleStemPick(i),
                      ),
                  ],
                ),
              ] else if (round.kind == StemKind.sizeCompare) ...[
                // Size comparison cards (Kecil, Sedang, Besar)
                Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.end,
                  children: [
                    for (var i = 0; i < round.choiceTokens.length; i++)
                      _StemChoiceCard(
                        isCorrect:
                            _stemAnsweredCorrect && i == round.correctIndex,
                        isWrong: !_stemAnsweredCorrect && _stemPickedIndex == i,
                        onTap: () => _handleStemPick(i),
                        child: SizedBox(
                          width: 112,
                          height: 112,
                          child: Center(
                            child: _TokenArtBox(
                              token: round.choiceTokens[i],
                              size: round.choiceSizes[i],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
              if (_stemFeedback != null) ...[
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: _stemAnsweredCorrect
                        ? palette.junglePrimary.withValues(alpha: 0.14)
                        : palette.mangoAccent.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: _stemAnsweredCorrect
                          ? palette.junglePrimary
                          : palette.mangoShadow,
                      width: 2,
                    ),
                  ),
                  child: Text(
                    _stemFeedback!,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ),
              ],
              if (_stemAnsweredCorrect) ...[
                const SizedBox(height: 18),
                StoryActionButton(
                  label: 'Soal STEM Berikutnya',
                  icon: Icons.arrow_forward_rounded,
                  variant: StoryButtonVariant.accent,
                  fullWidth: true,
                  onPressed: _nextStemRound,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCircleSameSection(BuildContext context, AppPalette palette) {
    final round = _findRound;
    final allFound = _foundIndices.length == _totalTargetsInRound;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: [
            for (var i = 0; i < MatchingCatalog.findSameRounds.length; i++)
              _FilterChip(
                label:
                    'Lembar ${i + 1}: ${MatchingCatalog.findSameRounds[i].target.label}',
                selected: i == _findRoundIndex,
                onTap: () => _selectFindRound(i),
              ),
          ],
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(22),
          decoration: AppTheme.paper(palette),
          child: Column(
            children: [
              Wrap(
                spacing: 16,
                runSpacing: 12,
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  TarsiusMascot(size: 64, mood: _mood),
                  _TokenArtBox(token: round.target, size: 74),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        round.title,
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Ditemukan: ${_foundIndices.length} dari $_totalTargetsInRound gambar sama',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 22),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: round.grid.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.94,
                  ),
                  itemBuilder: (context, idx) {
                    final item = round.grid[idx];
                    final isFound = _foundIndices.contains(idx);
                    final isWrong = _wrongTapIndex == idx;

                    return GestureDetector(
                      onTap: () => _handleGridTap(idx),
                      child: MouseRegion(
                        cursor: SystemMouseCursors.click,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 140),
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: isFound
                                ? palette.junglePrimary.withValues(alpha: 0.16)
                                : (isWrong
                                      ? palette.coralRed.withValues(alpha: 0.14)
                                      : palette.warmSurface),
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(
                              color: isFound
                                  ? palette.junglePrimary
                                  : (isWrong
                                        ? palette.coralRed
                                        : palette.controlBorder),
                              width: isFound ? 3.4 : 2.0,
                            ),
                          ),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  _TokenArtBox(token: item, size: 56),
                                  const SizedBox(height: 6),
                                  Text(
                                    item.label,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w800,
                                      color: palette.inkPrimary,
                                    ),
                                  ),
                                ],
                              ),
                              if (isFound)
                                Positioned(
                                  top: 2,
                                  right: 2,
                                  child: Icon(
                                    Icons.check_circle_rounded,
                                    size: 24,
                                    color: palette.junglePrimary,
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
              if (_findFeedback != null) ...[
                const SizedBox(height: 18),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: allFound
                        ? palette.junglePrimary.withValues(alpha: 0.14)
                        : palette.warmSurface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: allFound
                          ? palette.junglePrimary
                          : palette.controlBorder,
                      width: 2,
                    ),
                  ),
                  child: Text(
                    _findFeedback!,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ),
              ],
              if (allFound) ...[
                const SizedBox(height: 18),
                StoryActionButton(
                  label: 'Lanjut Lembar Cari Berikutnya',
                  icon: Icons.arrow_forward_rounded,
                  variant: StoryButtonVariant.accent,
                  fullWidth: true,
                  onPressed: () {
                    final next =
                        (_findRoundIndex + 1) %
                        MatchingCatalog.findSameRounds.length;
                    _selectFindRound(next);
                  },
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _StemChoiceCard extends StatelessWidget {
  const _StemChoiceCard({
    required this.isCorrect,
    required this.isWrong,
    required this.onTap,
    required this.child,
  });

  final bool isCorrect;
  final bool isWrong;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return GestureDetector(
      onTap: onTap,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          padding: const EdgeInsets.all(14),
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
              width: isCorrect ? 3.4 : 2.2,
            ),
            boxShadow: [
              BoxShadow(
                color: isCorrect ? palette.jungleShadow : palette.controlBorder,
                offset: const Offset(0, 5),
                blurRadius: 0,
              ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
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

class _WorksheetConnectionBoard extends StatelessWidget {
  const _WorksheetConnectionBoard({
    required this.worksheet,
    required this.selectedLeftIndex,
    required this.matchedConnections,
    required this.lineColors,
    required this.onTapLeft,
    required this.onTapRight,
  });

  final MatchingWorksheet worksheet;
  final int? selectedLeftIndex;
  final Map<int, int> matchedConnections;
  final List<Color> lineColors;
  final ValueChanged<int> onTapLeft;
  final ValueChanged<int> onTapRight;

  static const double _rowGap = 14;

  @override
  Widget build(BuildContext context) {
    final rowCount = worksheet.pairs.length;
    final rowHeight = 76.0 + MediaQuery.textScalerOf(context).scale(32);
    final totalHeight = rowCount * rowHeight + (rowCount - 1) * _rowGap;

    return SizedBox(
      height: totalHeight,
      child: Row(
        children: [
          Expanded(
            flex: 4,
            child: Column(
              children: [
                for (var i = 0; i < rowCount; i++) ...[
                  if (i > 0) const SizedBox(height: _rowGap),
                  SizedBox(
                    height: rowHeight,
                    child: _MatchSideCard(
                      token: worksheet.pairs[i].left,
                      isShadow: false,
                      isLeft: true,
                      isSelected: selectedLeftIndex == i,
                      matchedColor: matchedConnections.containsKey(i)
                          ? lineColors[i % lineColors.length]
                          : null,
                      onTap: () => onTapLeft(i),
                    ),
                  ),
                ],
              ],
            ),
          ),
          Expanded(
            flex: 3,
            child: CustomPaint(
              size: Size(double.infinity, totalHeight),
              painter: _ConnectionLinesPainter(
                rowCount: rowCount,
                rowHeight: rowHeight,
                rowGap: _rowGap,
                connections: Map.of(matchedConnections),
                lineColors: lineColors,
              ),
            ),
          ),
          Expanded(
            flex: 4,
            child: Column(
              children: [
                for (var row = 0; row < rowCount; row++) ...[
                  if (row > 0) const SizedBox(height: _rowGap),
                  Builder(
                    builder: (_) {
                      final pairIndex = worksheet.rightOrder[row];
                      final pair = worksheet.pairs[pairIndex];
                      final matchedLeft = matchedConnections.entries
                          .where((e) => e.value == row)
                          .map((e) => e.key)
                          .firstOrNull;
                      return SizedBox(
                        height: rowHeight,
                        child: _MatchSideCard(
                          token: pair.right,
                          isShadow: pair.rightIsShadow,
                          isLeft: false,
                          isSelected: false,
                          matchedColor: matchedLeft != null
                              ? lineColors[matchedLeft % lineColors.length]
                              : null,
                          onTap: () => onTapRight(row),
                        ),
                      );
                    },
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MatchSideCard extends StatelessWidget {
  const _MatchSideCard({
    required this.token,
    required this.isShadow,
    required this.isLeft,
    required this.isSelected,
    required this.matchedColor,
    required this.onTap,
  });

  final PictureToken token;
  final bool isShadow;
  final bool isLeft;
  final bool isSelected;
  final Color? matchedColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final borderColor =
        matchedColor ??
        (isSelected ? palette.mangoShadow : palette.controlBorder);
    final bgColor = matchedColor != null
        ? matchedColor!.withValues(alpha: 0.14)
        : (isSelected
              ? palette.mangoAccent.withValues(alpha: 0.25)
              : palette.warmSurface);

    final dot = Container(
      width: 16,
      height: 16,
      decoration: BoxDecoration(
        color:
            matchedColor ??
            (isSelected ? palette.mangoAccent : palette.elevatedSurface),
        shape: BoxShape.circle,
        border: Border.all(color: borderColor, width: 2.5),
      ),
    );

    return GestureDetector(
      onTap: onTap,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: borderColor,
              width: (isSelected || matchedColor != null) ? 3.0 : 2.0,
            ),
          ),
          child: LayoutBuilder(
            builder: (context, box) {
              final compact = box.maxWidth < 160;
              final picture = _TokenArtBox(
                token: token,
                size: compact ? 46 : 62,
                isShadow: isShadow && matchedColor == null,
              );
              final caption = Text(
                isShadow && matchedColor == null ? '?' : token.label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: compact ? 12 : 14,
                  fontWeight: FontWeight.w800,
                  color: palette.inkPrimary,
                ),
              );
              if (compact) {
                return Column(
                  children: [
                    Expanded(
                      child: FittedBox(fit: BoxFit.scaleDown, child: picture),
                    ),
                    caption,
                  ],
                );
              }
              return Row(
                children: [
                  if (!isLeft) ...[dot, const SizedBox(width: 8)],
                  picture,
                  const SizedBox(width: 8),
                  Expanded(child: caption),
                  if (isLeft) ...[const SizedBox(width: 6), dot],
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _TokenArtBox extends StatelessWidget {
  const _TokenArtBox({
    required this.token,
    required this.size,
    this.isShadow = false,
  });

  final PictureToken token;
  final double size;
  final bool isShadow;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: isShadow
            ? (isDark ? const Color(0xFF101C28) : const Color(0xFFE9E2D4))
            : token.bgColor,
        borderRadius: BorderRadius.circular(size * 0.26),
        border: Border.all(
          color: const Color(0xFF2B221A).withValues(alpha: 0.16),
          width: 2,
        ),
      ),
      child: WorksheetArt(
        kind: token.artKind,
        size: size - 8,
        tintOverride: token.tintOverride,
        isShadow: isShadow,
        half: token.half,
      ),
    );
  }
}

class _ConnectionLinesPainter extends CustomPainter {
  const _ConnectionLinesPainter({
    required this.rowCount,
    required this.rowHeight,
    required this.rowGap,
    required this.connections,
    required this.lineColors,
  });

  final int rowCount;
  final double rowHeight;
  final double rowGap;
  final Map<int, int> connections;
  final List<Color> lineColors;

  double _centerY(int row) => row * (rowHeight + rowGap) + rowHeight / 2;

  @override
  void paint(Canvas canvas, Size size) {
    for (final entry in connections.entries) {
      final start = Offset(4, _centerY(entry.key));
      final end = Offset(size.width - 4, _centerY(entry.value));
      final color = lineColors[entry.key % lineColors.length];

      final path = Path()
        ..moveTo(start.dx, start.dy)
        ..cubicTo(
          size.width * 0.42,
          start.dy,
          size.width * 0.58,
          end.dy,
          end.dx,
          end.dy,
        );

      canvas.drawPath(
        path,
        Paint()
          ..color = color
          ..strokeWidth = 6
          ..strokeCap = StrokeCap.round
          ..style = PaintingStyle.stroke,
      );
      canvas.drawCircle(start, 6, Paint()..color = color);
      canvas.drawCircle(end, 6, Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(covariant _ConnectionLinesPainter old) =>
      old.rowCount != rowCount ||
      old.rowHeight != rowHeight ||
      old.rowGap != rowGap ||
      !mapEquals(old.connections, connections) ||
      !listEquals(old.lineColors, lineColors);
}
