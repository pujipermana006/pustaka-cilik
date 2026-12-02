import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/story_controls.dart';
import '../widgets/tarsius_mascot.dart';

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
    required this.icon,
    this.badge,
    this.busAudioKey,
  });

  final String id;
  final String label;
  final Color color;
  final IconData icon;
  final String? badge;
  final String? busAudioKey;
}

class _MemoryTile {
  _MemoryTile({
    required this.uid,
    required this.spec,
  });

  final int uid;
  final _CardSpec spec;
  bool isFaceUp = false;
  bool isMatched = false;
}

const Map<_MemoryTheme, List<_CardSpec>> _kThemeDecks = {
  _MemoryTheme.fruits: [
    _CardSpec(
      id: 'apel',
      label: 'Apel',
      color: Color(0xFFFF5A5F),
      icon: Icons.apple_rounded,
    ),
    _CardSpec(
      id: 'pisang',
      label: 'Pisang',
      color: Color(0xFFFFC226),
      icon: Icons.bakery_dining_rounded,
    ),
    _CardSpec(
      id: 'bintang',
      label: 'Bintang',
      color: Color(0xFFFF9F1C),
      icon: Icons.star_rounded,
    ),
    _CardSpec(
      id: 'bunga',
      label: 'Bunga',
      color: Color(0xFFFF7EB6),
      icon: Icons.local_florist_rounded,
    ),
    _CardSpec(
      id: 'daun',
      label: 'Daun',
      color: Color(0xFF24B47E),
      icon: Icons.eco_rounded,
    ),
    _CardSpec(
      id: 'awan',
      label: 'Awan',
      color: Color(0xFF2EA3F2),
      icon: Icons.cloud_rounded,
    ),
  ],
  _MemoryTheme.animals: [
    _CardSpec(
      id: 'kucing',
      label: 'Kucing',
      color: Color(0xFFFF8A4C),
      icon: Icons.pets_rounded,
    ),
    _CardSpec(
      id: 'ikan',
      label: 'Ikan',
      color: Color(0xFF2EA3F2),
      icon: Icons.set_meal_rounded,
    ),
    _CardSpec(
      id: 'kupu',
      label: 'Kupu-kupu',
      color: Color(0xFF8B6CF6),
      icon: Icons.flutter_dash_rounded,
    ),
    _CardSpec(
      id: 'kumbang',
      label: 'Kumbang',
      color: Color(0xFFFF5A5F),
      icon: Icons.bug_report_rounded,
    ),
    _CardSpec(
      id: 'kelinci',
      label: 'Kelinci',
      color: Color(0xFFFF7EB6),
      icon: Icons.cruelty_free_rounded,
    ),
    _CardSpec(
      id: 'kura',
      label: 'Kura-kura',
      color: Color(0xFF24B47E),
      icon: Icons.forest_rounded,
    ),
  ],
  _MemoryTheme.vehicles: [
    _CardSpec(
      id: 'tayo',
      label: 'Tayo',
      badge: '120',
      busAudioKey: 'bus_tayo',
      color: Color(0xFF2EA3F2),
      icon: Icons.directions_bus_rounded,
    ),
    _CardSpec(
      id: 'lani',
      label: 'Lani',
      badge: '02',
      busAudioKey: 'bus_lani',
      color: Color(0xFFFFC226),
      icon: Icons.directions_bus_rounded,
    ),
    _CardSpec(
      id: 'rogi',
      label: 'Rogi',
      badge: '1000',
      busAudioKey: 'bus_rogi',
      color: Color(0xFF24B47E),
      icon: Icons.directions_bus_rounded,
    ),
    _CardSpec(
      id: 'gani',
      label: 'Gani',
      badge: '1339',
      busAudioKey: 'bus_gani',
      color: Color(0xFFFF5A5F),
      icon: Icons.directions_bus_rounded,
    ),
    _CardSpec(
      id: 'kapal',
      label: 'Kapal',
      color: Color(0xFF0EA5E9),
      icon: Icons.directions_boat_rounded,
    ),
    _CardSpec(
      id: 'pesawat',
      label: 'Pesawat',
      color: Color(0xFF8B6CF6),
      icon: Icons.flight_rounded,
    ),
  ],
};

class MemoryMatchScreen extends StatefulWidget {
  const MemoryMatchScreen({
    super.key,
    required this.controller,
  });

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
  Timer? _flipBackTimer;
  Timer? _peekTimer;
  String _feedback = 'Ketuk 2 kartu untuk mencari pasangan yang sama!';
  TarsiusMood _mood = TarsiusMood.happy;

  @override
  void initState() {
    super.initState();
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
      widget.controller.speech.speak(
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
    _peekTimer = Timer(const Duration(milliseconds: 1800), () {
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

    // Speak the card name
    if (tile.spec.busAudioKey != null) {
      widget.controller.speech.speak(tile.spec.label);
    } else {
      widget.controller.speech.speak(tile.spec.label);
    }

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
      _flipBackTimer = Timer(const Duration(milliseconds: 850), () {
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
          title: const Text('Rumah Kartu Memori'),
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
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          alignment: WrapAlignment.center,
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
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleMedium,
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
                                  final showFront = tile.isFaceUp ||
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
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutBack,
            decoration: BoxDecoration(
              color: showFront
                  ? (tile.isMatched
                      ? spec.color.withValues(alpha: 0.16)
                      : Colors.white)
                  : palette.oceanBlue,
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
                          padding: const EdgeInsets.all(8),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 54,
                                height: 54,
                                decoration: BoxDecoration(
                                  color: spec.color.withValues(alpha: 0.16),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  spec.icon,
                                  size: 34,
                                  color: spec.color,
                                ),
                              ),
                              const SizedBox(height: 6),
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
                        Icons.question_mark_rounded,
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
