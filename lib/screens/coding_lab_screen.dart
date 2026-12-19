import 'dart:async';

import 'package:flutter/material.dart';

import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/story_controls.dart';
import '../widgets/tarsius_mascot.dart';

enum _CodingTab { sequence, ifElse, debug }

enum _ArrowDir {
  up(label: 'Atas', icon: Icons.arrow_upward_rounded, dr: -1, dc: 0, color: Color(0xFF2EA3F2)),
  right(label: 'Kanan', icon: Icons.arrow_forward_rounded, dr: 0, dc: 1, color: Color(0xFF24B47E)),
  down(label: 'Bawah', icon: Icons.arrow_downward_rounded, dr: 1, dc: 0, color: Color(0xFFFF8A4C)),
  left(label: 'Kiri', icon: Icons.arrow_back_rounded, dr: 0, dc: -1, color: Color(0xFF8B6CF6));

  const _ArrowDir({
    required this.label,
    required this.icon,
    required this.dr,
    required this.dc,
    required this.color,
  });

  final String label;
  final IconData icon;
  final int dr;
  final int dc;
  final Color color;

  _ArrowDir get next => _ArrowDir.values[(index + 1) % _ArrowDir.values.length];
}

class _GridPos {
  const _GridPos(this.r, this.c);
  final int r;
  final int c;

  @override
  bool operator ==(Object other) =>
      other is _GridPos && other.r == r && other.c == c;

  @override
  int get hashCode => Object.hash(r, c);
}

class _GridLevel {
  const _GridLevel({
    required this.title,
    required this.hint,
    required this.start,
    required this.goal,
    required this.obstacles,
    this.buggyProgram,
  });

  final String title;
  final String hint;
  final _GridPos start;
  final _GridPos goal;
  final List<_GridPos> obstacles;
  final List<_ArrowDir>? buggyProgram;
}

const List<_GridLevel> _kSequenceLevels = [
  _GridLevel(
    title: 'Level 1: Jalan Lurus',
    hint: 'Susun panah ke kanan 2 kali supaya Tarsius sampai ke bintang!',
    start: _GridPos(1, 0),
    goal: _GridPos(1, 2),
    obstacles: [_GridPos(0, 1), _GridPos(2, 1)],
  ),
  _GridLevel(
    title: 'Level 2: Belok Bawah',
    hint: 'Jalan ke kanan 2 kali, lalu belok ke bawah 1 kali!',
    start: _GridPos(0, 0),
    goal: _GridPos(1, 2),
    obstacles: [_GridPos(1, 0), _GridPos(1, 1)],
  ),
  _GridLevel(
    title: 'Level 3: Hindari Batu',
    hint: 'Ada batu di tengah! Coba lewat bawah lalu naik ke bintang.',
    start: _GridPos(1, 0),
    goal: _GridPos(1, 2),
    obstacles: [_GridPos(1, 1), _GridPos(0, 1)],
  ),
  _GridLevel(
    title: 'Level 4: Tangga Bintang',
    hint: 'Ayo susun jalan zig-zag menuju bintang di pojok kanan atas!',
    start: _GridPos(2, 0),
    goal: _GridPos(0, 2),
    obstacles: [_GridPos(0, 0), _GridPos(2, 2), _GridPos(1, 2)],
  ),
];

const List<_GridLevel> _kDebugLevels = [
  _GridLevel(
    title: 'Bug 1: Panah Salah Arah',
    hint: 'Ada 1 panah yang salah! Ketuk blok panah untuk mengubah arahnya.',
    start: _GridPos(1, 0),
    goal: _GridPos(1, 2),
    obstacles: [_GridPos(0, 1)],
    buggyProgram: [_ArrowDir.right, _ArrowDir.down],
  ),
  _GridLevel(
    title: 'Bug 2: Salah Belok',
    hint: 'Harusnya belok ke bawah, tapi panah terakhir salah. Ayo perbaiki!',
    start: _GridPos(0, 0),
    goal: _GridPos(1, 2),
    obstacles: [_GridPos(1, 0), _GridPos(1, 1)],
    buggyProgram: [_ArrowDir.right, _ArrowDir.right, _ArrowDir.up],
  ),
  _GridLevel(
    title: 'Bug 3: Hampir Menabrak Batu',
    hint: 'Langkah pertama menabrak batu! Ubah panah pertama agar belok dulu.',
    start: _GridPos(0, 0),
    goal: _GridPos(1, 2),
    obstacles: [_GridPos(0, 1)],
    buggyProgram: [_ArrowDir.right, _ArrowDir.right, _ArrowDir.right],
  ),
];

class _IfElseOption {
  const _IfElseOption({
    required this.id,
    required this.label,
    required this.icon,
    required this.color,
  });

  final String id;
  final String label;
  final IconData icon;
  final Color color;
}

class _IfElsePuzzle {
  const _IfElsePuzzle({
    required this.conditionLabel,
    required this.conditionIcon,
    required this.conditionColor,
    required this.correctId,
    required this.successMessage,
    required this.options,
  });

  final String conditionLabel;
  final IconData conditionIcon;
  final Color conditionColor;
  final String correctId;
  final String successMessage;
  final List<_IfElseOption> options;
}

const List<_IfElsePuzzle> _kIfElsePuzzles = [
  _IfElsePuzzle(
    conditionLabel: 'Lampu Lalu Lintas MERAH',
    conditionIcon: Icons.traffic_rounded,
    conditionColor: Color(0xFFFF5A5F),
    correctId: 'berhenti',
    successMessage: 'Benar! KALAU lampu merah, MAKA Bus Tayo harus BERHENTI!',
    options: [
      _IfElseOption(
        id: 'berhenti',
        label: 'Bus Berhenti',
        icon: Icons.pan_tool_rounded,
        color: Color(0xFFFF5A5F),
      ),
      _IfElseOption(
        id: 'jalan',
        label: 'Bus Jalan Terus',
        icon: Icons.directions_bus_rounded,
        color: Color(0xFF24B47E),
      ),
      _IfElseOption(
        id: 'tidur',
        label: 'Tidur di Jalan',
        icon: Icons.bedtime_rounded,
        color: Color(0xFF8B6CF6),
      ),
    ],
  ),
  _IfElsePuzzle(
    conditionLabel: 'Cuaca Sedang HUJAN',
    conditionIcon: Icons.thunderstorm_rounded,
    conditionColor: Color(0xFF2EA3F2),
    correctId: 'payung',
    successMessage: 'Pintar! KALAU hujan turun, MAKA kita pakai PAYUNG!',
    options: [
      _IfElseOption(
        id: 'kacamata',
        label: 'Kacamata Hitam',
        icon: Icons.wb_sunny_rounded,
        color: Color(0xFFFFC226),
      ),
      _IfElseOption(
        id: 'payung',
        label: 'Pakai Payung',
        icon: Icons.umbrella_rounded,
        color: Color(0xFF2EA3F2),
      ),
      _IfElseOption(
        id: 'es_krim',
        label: 'Main Es Batu',
        icon: Icons.ac_unit_rounded,
        color: Color(0xFF38BDF8),
      ),
    ],
  ),
  _IfElsePuzzle(
    conditionLabel: 'Lampu Lalu Lintas HIJAU',
    conditionIcon: Icons.traffic_rounded,
    conditionColor: Color(0xFF24B47E),
    correctId: 'jalan_hijau',
    successMessage: 'Hebat! KALAU lampu hijau, MAKA Bus Tayo boleh JALAN!',
    options: [
      _IfElseOption(
        id: 'jalan_hijau',
        label: 'Bus Boleh Jalan',
        icon: Icons.directions_bus_rounded,
        color: Color(0xFF24B47E),
      ),
      _IfElseOption(
        id: 'berhenti_hijau',
        label: 'Diam di Tempat',
        icon: Icons.pan_tool_rounded,
        color: Color(0xFFFF5A5F),
      ),
      _IfElseOption(
        id: 'mundur',
        label: 'Mundur ke Belakang',
        icon: Icons.undo_rounded,
        color: Color(0xFFFF8A4C),
      ),
    ],
  ),
  _IfElsePuzzle(
    conditionLabel: 'Kamar Terasa GELAP',
    conditionIcon: Icons.dark_mode_rounded,
    conditionColor: Color(0xFF475569),
    correctId: 'nyalakan_lampu',
    successMessage: 'Betul! KALAU kamar gelap, MAKA kita NYALAKAN LAMPU!',
    options: [
      _IfElseOption(
        id: 'buka_keran',
        label: 'Buka Keran Air',
        icon: Icons.water_drop_rounded,
        color: Color(0xFF38BDF8),
      ),
      _IfElseOption(
        id: 'nyalakan_lampu',
        label: 'Nyalakan Lampu',
        icon: Icons.lightbulb_rounded,
        color: Color(0xFFFFC226),
      ),
      _IfElseOption(
        id: 'matikan_kipas',
        label: 'Ambil Sendok',
        icon: Icons.restaurant_rounded,
        color: Color(0xFFFF8A4C),
      ),
    ],
  ),
  _IfElsePuzzle(
    conditionLabel: 'Tangan Kotor Setelah Bermain',
    conditionIcon: Icons.front_hand_rounded,
    conditionColor: Color(0xFFFF8A4C),
    correctId: 'cuci_tangan',
    successMessage: 'Keren! KALAU tangan kotor, MAKA kita CUCI TANGAN pakai sabun!',
    options: [
      _IfElseOption(
        id: 'cuci_tangan',
        label: 'Cuci Tangan',
        icon: Icons.clean_hands_rounded,
        color: Color(0xFF2EA3F2),
      ),
      _IfElseOption(
        id: 'langsung_makan',
        label: 'Langsung Makan',
        icon: Icons.lunch_dining_rounded,
        color: Color(0xFFFF5A5F),
      ),
      _IfElseOption(
        id: 'nonton_tv',
        label: 'Nyalakan TV',
        icon: Icons.tv_rounded,
        color: Color(0xFF8B6CF6),
      ),
    ],
  ),
];

class CodingLabScreen extends StatefulWidget {
  const CodingLabScreen({
    super.key,
    required this.controller,
  });

  final AppController controller;

  @override
  State<CodingLabScreen> createState() => _CodingLabScreenState();
}

class _CodingLabScreenState extends State<CodingLabScreen> {
  static const int _gridRows = 3;
  static const int _gridCols = 4;

  _CodingTab _tab = _CodingTab.sequence;
  int _seqLevelIdx = 0;
  int _debugLevelIdx = 0;
  int _ifElseIdx = 0;

  late List<_ArrowDir> _program;
  late _GridPos _playerPos;
  int _activeStepIdx = -1;
  bool _isRunning = false;
  bool _levelWon = false;
  Timer? _runTimer;

  bool _ifElseSolved = false;
  String? _ifElseWrongId;
  int _stars = 0;
  TarsiusMood _mood = TarsiusMood.happy;
  String _feedback = _kSequenceLevels.first.hint;

  _GridLevel get _currentGridLevel => _tab == _CodingTab.debug
      ? _kDebugLevels[_debugLevelIdx]
      : _kSequenceLevels[_seqLevelIdx];

  @override
  void initState() {
    super.initState();
    _loadGridLevel(speak: false);
  }

  @override
  void dispose() {
    _runTimer?.cancel();
    super.dispose();
  }

  void _loadGridLevel({bool speak = true}) {
    _runTimer?.cancel();
    final level = _currentGridLevel;
    setState(() {
      _playerPos = level.start;
      _program = level.buggyProgram != null
          ? List<_ArrowDir>.of(level.buggyProgram!)
          : <_ArrowDir>[];
      _activeStepIdx = -1;
      _isRunning = false;
      _levelWon = false;
      _mood = TarsiusMood.happy;
      _feedback = level.hint;
    });
    if (speak) {
      widget.controller.speech.speak(level.hint);
    }
  }

  void _selectTab(_CodingTab tab) {
    if (tab == _tab) return;
    _runTimer?.cancel();
    setState(() {
      _tab = tab;
      _isRunning = false;
      _activeStepIdx = -1;
      _ifElseWrongId = null;
    });
    if (tab == _CodingTab.ifElse) {
      final p = _kIfElsePuzzles[_ifElseIdx];
      setState(() {
        _ifElseSolved = false;
        _mood = TarsiusMood.speaking;
        _feedback = 'Kalau ${p.conditionLabel.toLowerCase()}, maka apa yang harus dilakukan?';
      });
      widget.controller.speech.speak(_feedback);
    } else {
      _loadGridLevel(speak: true);
    }
  }

  String _arrowAudioKey(_ArrowDir dir) => switch (dir) {
        _ArrowDir.up => 'code_atas',
        _ArrowDir.right => 'code_kanan',
        _ArrowDir.down => 'code_bawah',
        _ArrowDir.left => 'code_kiri',
      };

  void _addArrow(_ArrowDir dir) {
    if (_isRunning || _levelWon) return;
    if (_program.length >= 6) {
      setState(() {
        _mood = TarsiusMood.calm;
        _feedback = 'Maksimal 6 blok panah ya! Tekan Jalankan untuk mencoba.';
      });
      return;
    }
    setState(() {
      _program.add(dir);
      _mood = TarsiusMood.calm;
      _feedback = 'Blok ${dir.label} ditambahkan! Total ${_program.length} langkah.';
    });
    widget.controller.speech.playGameAudio(_arrowAudioKey(dir), dir.label);
  }

  void _tapProgramBlock(int index) {
    if (_isRunning || _levelWon) return;
    if (_tab == _CodingTab.debug) {
      // In Debugging mode, tapping a block cycles its arrow direction to fix the bug!
      final nextDir = _program[index].next;
      setState(() {
        _program[index] = nextDir;
        _playerPos = _currentGridLevel.start;
        _mood = TarsiusMood.calm;
        _feedback =
            'Langkah ${index + 1} diubah jadi ${nextDir.label}! Ayo tekan Jalankan!';
      });
      widget.controller.speech.playGameAudio(
        _arrowAudioKey(nextDir),
        nextDir.label,
      );
    } else {
      // In Sequence mode, tapping a block removes it
      setState(() {
        _program.removeAt(index);
        _playerPos = _currentGridLevel.start;
        _feedback = 'Satu langkah dihapus.';
      });
    }
  }

  void _runProgram() {
    if (_isRunning) return;
    if (_program.isEmpty) {
      setState(() {
        _mood = TarsiusMood.calm;
        _feedback = 'Susun blok panah dulu sebelum menekan Jalankan ya!';
      });
      widget.controller.speech.playGameAudio(
        'code_pilih_panah',
        'Pilih panahnya dulu ya!',
      );
      return;
    }

    _runTimer?.cancel();
    final level = _currentGridLevel;
    setState(() {
      _playerPos = level.start;
      _activeStepIdx = -1;
      _isRunning = true;
      _levelWon = false;
      _mood = TarsiusMood.speaking;
      _feedback = 'Menjalankan perintah kodingmu satu per satu...';
    });

    var step = 0;
    _runTimer = Timer.periodic(const Duration(milliseconds: 420), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (step >= _program.length) {
        timer.cancel();
        setState(() {
          _isRunning = false;
          _activeStepIdx = -1;
          if (_playerPos != level.goal) {
            _mood = TarsiusMood.calm;
            _feedback = _tab == _CodingTab.debug
                ? 'Belum sampai bintang! Ketuk blok panah yang salah untuk mengubahnya.'
                : 'Belum sampai bintang! Coba tambah atau ubah urutan panahnya ya.';
          }
        });
        return;
      }

      final dir = _program[step];
      final nextPos = _GridPos(_playerPos.r + dir.dr, _playerPos.c + dir.dc);
      final outOfBounds = nextPos.r < 0 ||
          nextPos.r >= _gridRows ||
          nextPos.c < 0 ||
          nextPos.c >= _gridCols;
      final hitObstacle = level.obstacles.contains(nextPos);

      if (outOfBounds || hitObstacle) {
        timer.cancel();
        setState(() {
          _isRunning = false;
          _activeStepIdx = step;
          _mood = TarsiusMood.calm;
          _feedback = hitObstacle
              ? 'Ups! Langkah ${step + 1} menabrak batu! Ayo perbaiki panahnya.'
              : 'Ups! Langkah ${step + 1} keluar jalur! Ayo coba ubah panahnya.';
        });
        widget.controller.speech.playGameAudio(
          'code_ups_perbaiki',
          'Ups, coba perbaiki arahnya ya!',
        );
        return;
      }

      setState(() {
        _activeStepIdx = step;
        _playerPos = nextPos;
      });

      if (nextPos == level.goal) {
        timer.cancel();
        setState(() {
          _isRunning = false;
          _levelWon = true;
          _stars++;
          _mood = TarsiusMood.happy;
          _feedback = _tab == _CodingTab.debug
              ? 'Hore! Bug berhasil diperbaiki! Kamu detektif koding hebat!'
              : 'Hore! Tarsius sampai ke bintang! Urutan kodemu berhasil!';
        });
        widget.controller.speech.playClip(
          'sfx_lesson_done',
          'Hore! Urutan perintahmu berhasil! Kamu hebat sekali!',
        );
        return;
      }

      step++;
    });
  }

  void _nextGridLevel() {
    if (_tab == _CodingTab.debug) {
      _debugLevelIdx = (_debugLevelIdx + 1) % _kDebugLevels.length;
    } else {
      _seqLevelIdx = (_seqLevelIdx + 1) % _kSequenceLevels.length;
    }
    _loadGridLevel(speak: true);
  }

  void _answerIfElse(String optionId) {
    if (_ifElseSolved) return;
    final puzzle = _kIfElsePuzzles[_ifElseIdx];
    const ifElseKeys = [
      'code_if_merah',
      'code_if_hujan',
      'code_if_hijau',
      'code_if_gelap',
      'code_if_kotor',
    ];
    if (optionId == puzzle.correctId) {
      setState(() {
        _ifElseSolved = true;
        _ifElseWrongId = null;
        _stars++;
        _mood = TarsiusMood.happy;
        _feedback = puzzle.successMessage;
      });
      widget.controller.speech.playGameAudio(
        ifElseKeys[_ifElseIdx % ifElseKeys.length],
        puzzle.successMessage,
      );
    } else {
      setState(() {
        _ifElseWrongId = optionId;
        _mood = TarsiusMood.calm;
        _feedback =
            'Belum tepat! Coba pikirkan: kalau ${puzzle.conditionLabel.toLowerCase()}, maka pilih yang mana?';
      });
      widget.controller.speech.playGameAudio('code_if_coba_lagi', _feedback);
    }
  }

  void _nextIfElse() {
    setState(() {
      _ifElseIdx = (_ifElseIdx + 1) % _kIfElsePuzzles.length;
      _ifElseSolved = false;
      _ifElseWrongId = null;
      _mood = TarsiusMood.speaking;
      final p = _kIfElsePuzzles[_ifElseIdx];
      _feedback =
          'Kalau ${p.conditionLabel.toLowerCase()}, maka apa yang harus dilakukan?';
    });
    widget.controller.speech.speak(_feedback);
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
          title: const Text('Lab Koding Cilik'),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: StatusTag(
                label: '$_stars Bintang',
                icon: Icons.code_rounded,
                emphasized: _stars > 0,
              ),
            ),
          ],
        ),
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 860;
              final pad = constraints.maxWidth >= 640 ? 28.0 : 14.0;
              return SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(pad, 8, pad, 36),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1080),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // 3 Coding Pillars Tabs
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          alignment: WrapAlignment.center,
                          children: [
                            StoryActionButton(
                              label: 'Jalan Panah',
                              icon: Icons.route_rounded,
                              variant: _tab == _CodingTab.sequence
                                  ? StoryButtonVariant.jungle
                                  : StoryButtonVariant.secondary,
                              onPressed: () => _selectTab(_CodingTab.sequence),
                            ),
                            StoryActionButton(
                              label: 'Kalau–Maka',
                              icon: Icons.alt_route_rounded,
                              variant: _tab == _CodingTab.ifElse
                                  ? StoryButtonVariant.ocean
                                  : StoryButtonVariant.secondary,
                              onPressed: () => _selectTab(_CodingTab.ifElse),
                            ),
                            StoryActionButton(
                              label: 'Cari Bug',
                              icon: Icons.bug_report_rounded,
                              variant: _tab == _CodingTab.debug
                                  ? StoryButtonVariant.coral
                                  : StoryButtonVariant.secondary,
                              onPressed: () => _selectTab(_CodingTab.debug),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Main Lab Card
                        Container(
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: palette.elevatedSurface,
                            borderRadius:
                                BorderRadius.circular(AppTheme.cardRadius),
                            border: Border.all(
                              color: palette.controlBorder,
                              width: 2.2,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // Tarsius Coder Guide
                              Row(
                                children: [
                                  TarsiusMascot(
                                    size: 56,
                                    mood: _mood,
                                    onTap: () => widget.controller.speech
                                        .speak(_feedback),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          _tab == _CodingTab.ifElse
                                              ? 'Logika Kalau–Maka (${_ifElseIdx + 1}/${_kIfElsePuzzles.length})'
                                              : _currentGridLevel.title,
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleLarge,
                                        ),
                                        const SizedBox(height: 2),
                                        Semantics(
                                          liveRegion: true,
                                          child: Text(
                                            _feedback,
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodyMedium,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),

                              if (_tab == _CodingTab.ifElse)
                                _buildIfElseView(palette)
                              else if (isWide)
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      flex: 6,
                                      child: _buildGridBoard(palette),
                                    ),
                                    const SizedBox(width: 18),
                                    Expanded(
                                      flex: 5,
                                      child: _buildCodeControls(palette),
                                    ),
                                  ],
                                )
                              else ...[
                                _buildGridBoard(palette),
                                const SizedBox(height: 16),
                                _buildCodeControls(palette),
                              ],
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

  Widget _buildGridBoard(AppPalette palette) {
    final level = _currentGridLevel;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFE0F7E9),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFF24B47E), width: 2.6),
      ),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: _gridRows * _gridCols,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: _gridCols,
          crossAxisSpacing: 8,
          mainAxisSpacing: 8,
          childAspectRatio: 1.0,
        ),
        itemBuilder: (context, index) {
          final r = index ~/ _gridCols;
          final c = index % _gridCols;
          final pos = _GridPos(r, c);
          final isPlayer = pos == _playerPos;
          final isGoal = pos == level.goal;
          final isRock = level.obstacles.contains(pos);

          return AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            decoration: BoxDecoration(
              color: isRock
                  ? const Color(0xFFCBD5E1)
                  : (isGoal
                      ? const Color(0xFFFFF3BF)
                      : Colors.white),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isPlayer
                    ? const Color(0xFF2EA3F2)
                    : (isGoal
                        ? const Color(0xFFFFC226)
                        : const Color(0xFF86EFAC)),
                width: isPlayer ? 3.2 : 2.0,
              ),
            ),
            child: Center(
              child: isPlayer
                  ? const TarsiusMascot(size: 46, mood: TarsiusMood.happy)
                  : isGoal
                      ? const Icon(
                          Icons.star_rounded,
                          color: Color(0xFFFFB703),
                          size: 42,
                        )
                      : isRock
                          ? const Icon(
                              Icons.landscape_rounded,
                              color: Color(0xFF64748B),
                              size: 36,
                            )
                          : null,
            ),
          );
        },
      ),
    );
  }

  Widget _buildCodeControls(AppPalette palette) {
    final isDebug = _tab == _CodingTab.debug;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          isDebug
              ? 'Urutan Kode (Ketuk panah yang salah untuk mengubah):'
              : 'Urutan Kode Kamu (${_program.length}/6):',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),

        // Visual Program Block Bar
        Container(
          constraints: const BoxConstraints(minHeight: 68),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: palette.warmSurface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: palette.controlBorder, width: 2),
          ),
          child: _program.isEmpty
              ? Center(
                  child: Text(
                    'Ketuk tombol panah di bawah untuk menyusun langkah!',
                    style: Theme.of(context).textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                )
              : Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (var i = 0; i < _program.length; i++)
                      Semantics(
                        button: true,
                        label: 'Blok ${i + 1} ${_program[i].label}',
                        child: InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () => _tapProgramBlock(i),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 140),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: _program[i].color,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: i == _activeStepIdx
                                    ? const Color(0xFFFFE066)
                                    : const Color(0xFF3A2718),
                                width: i == _activeStepIdx ? 3.5 : 1.8,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  '${i + 1}.',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w900,
                                    fontSize: 13,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Icon(
                                  _program[i].icon,
                                  color: Colors.white,
                                  size: 22,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
        ),
        const SizedBox(height: 14),

        // Arrow Palette (Sequence mode)
        if (!isDebug) ...[
          Text(
            'Tambah Blok Panah:',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              for (final dir in _ArrowDir.values)
                ElevatedButton.icon(
                  onPressed: (_isRunning || _levelWon)
                      ? null
                      : () => _addArrow(dir),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: dir.color,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  icon: Icon(dir.icon, size: 22),
                  label: Text(
                    dir.label,
                    style: const TextStyle(fontWeight: FontWeight.w900),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
        ],

        // Run / Reset / Next Level buttons
        Wrap(
          spacing: 10,
          runSpacing: 10,
          alignment: WrapAlignment.center,
          children: [
            if (_levelWon)
              StoryActionButton(
                label: 'Level Berikutnya',
                icon: Icons.arrow_forward_rounded,
                variant: StoryButtonVariant.accent,
                onPressed: _nextGridLevel,
              )
            else
              StoryActionButton(
                label: _isRunning ? 'Berjalan...' : 'Jalankan ▶',
                icon: Icons.play_arrow_rounded,
                variant: StoryButtonVariant.jungle,
                onPressed: _isRunning ? null : _runProgram,
              ),
            StoryActionButton(
              label: 'Ulang',
              icon: Icons.refresh_rounded,
              variant: StoryButtonVariant.secondary,
              onPressed: _isRunning ? null : () => _loadGridLevel(speak: false),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildIfElseView(AppPalette palette) {
    final puzzle = _kIfElsePuzzles[_ifElseIdx];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Visual KALAU -> MAKA Coding Block!
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: puzzle.conditionColor.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: puzzle.conditionColor, width: 2.6),
          ),
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: puzzle.conditionColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'KALAU',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 15,
                  ),
                ),
              ),
              Icon(
                puzzle.conditionIcon,
                color: puzzle.conditionColor,
                size: 36,
              ),
              Text(
                puzzle.conditionLabel,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const Icon(Icons.arrow_forward_rounded, size: 28),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFF24B47E),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'MAKA ... ?',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 15,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // 3 Answer Choices
        Wrap(
          spacing: 12,
          runSpacing: 12,
          alignment: WrapAlignment.center,
          children: [
            for (final opt in puzzle.options)
              _buildIfElseOptionCard(palette, opt, puzzle),
          ],
        ),

        if (_ifElseSolved) ...[
          const SizedBox(height: 16),
          Center(
            child: StoryActionButton(
              label: 'Soal Berikutnya',
              icon: Icons.arrow_forward_rounded,
              variant: StoryButtonVariant.accent,
              onPressed: _nextIfElse,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildIfElseOptionCard(
    AppPalette palette,
    _IfElseOption opt,
    _IfElsePuzzle puzzle,
  ) {
    final isCorrect = _ifElseSolved && opt.id == puzzle.correctId;
    final isWrong = _ifElseWrongId == opt.id;

    return SizedBox(
      width: 240,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: _ifElseSolved ? null : () => _answerIfElse(opt.id),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isCorrect
                  ? const Color(0xFFD1FAE5)
                  : (isWrong ? const Color(0xFFFEE2E2) : palette.warmSurface),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isCorrect
                    ? const Color(0xFF24B47E)
                    : (isWrong ? const Color(0xFFFF5A5F) : opt.color),
                width: (isCorrect || isWrong) ? 3.0 : 2.2,
              ),
            ),
            child: Column(
              children: [
                Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    color: opt.color,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(opt.icon, color: Colors.white, size: 30),
                ),
                const SizedBox(height: 8),
                Text(
                  opt.label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 15,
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
