import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../state/app_controller.dart';
import '../services/foreground_timer.dart';
import '../theme/app_theme.dart';
import '../widgets/story_controls.dart';
import '../widgets/tarsius_mascot.dart';
import '../widgets/word_illustration.dart';

enum Discovery {
  market(
    'Pasar Cilik',
    'apel',
    'Pilih uang sampai jumlahnya sama dengan harga buah.',
  ),
  fish('Memancing Huruf', 'ikan', 'Tangkap ikan dengan huruf awal yang cocok.'),
  train(
    'Kereta Kata',
    'kapal',
    'Isi gerbong dari kiri ke kanan dengan suku kata.',
  ),
  zoo(
    'Kebun Binatang',
    'kucing',
    'Dengarkan suara hewan, lalu ketuk gambarnya.',
  ),
  puzzle(
    'Puzzle Gambar',
    'kupu',
    'Ketuk dua potongan untuk menukar tempatnya.',
  ),
  traffic(
    'Kota Lalu Lintas',
    'pesawat',
    'Perhatikan rambu dan pilih tindakan yang sesuai.',
  ),
  garden('Kebun Tarsius', 'bunga', 'Rawat tanaman dari biji hingga berbunga.'),
  tale(
    'Dongeng Interaktif',
    'buku',
    'Dengarkan cerita, lalu pilih jalan untuk Kancil.',
  ),
  music(
    'Studio Musik',
    'xilofon',
    'Dengar dan ikuti urutan bunyi dari kiri ke kanan.',
  ),
  routine('Rumah Mandiri', 'sikat', 'Urutkan kegiatan sampai selesai.'),
  secret(
    'Pulau Misteri',
    'bintang',
    'Ingat urutan gambar, lalu carilah harta karun.',
  );

  const Discovery(this.title, this.word, this.guide);
  final String title, word, guide;
}

class DiscoveryScreen extends StatefulWidget {
  const DiscoveryScreen({
    super.key,
    required this.controller,
    required this.game,
  });
  final AppController controller;
  final Discovery game;
  @override
  State<DiscoveryScreen> createState() => _DiscoveryScreenState();
}

class _DiscoveryScreenState extends State<DiscoveryScreen> {
  Discovery get game => widget.game;
  AppController get c => widget.controller;
  late int round, level;
  int step = 0, money = 0, errors = 0, branch = 0;
  int? first;
  bool won = false, hidden = false;
  String? feedback;
  List<int> pieces = [];
  List<int> pattern = [];
  static const words = [
    'buku',
    'baju',
    'sapi',
    'bola',
    'kuda',
    'kaki',
    'susu',
    'padi',
  ];
  static const pictures = [
    'apel',
    'ikan',
    'bunga',
    'sapi',
    'kucing',
    'padi',
    'topi',
    'daun',
  ];
  static const animals = ['kucing', 'sapi', 'ayam'];
  static const instruments = ['🥁', '🔔', '🪵'];
  static const treasures = ['⭐', '🐚', '💎', '🪸'];
  static const garden = [
    '🌱 Tanam biji',
    '💧 Siram',
    '☀️ Beri cahaya',
    '🌷 Petik bunga',
  ];
  static const habits = [
    ['🧼 Sabuni tangan', '🫧 Gosok tangan', '💧 Bilas', '🧺 Keringkan'],
    [
      '🪥 Siapkan sikat',
      '⚪ Beri pasta gigi',
      '😁 Sikat gigi',
      '💧 Bilas sikat',
    ],
    [
      '🧸 Kumpulkan mainan',
      '🧩 Kelompokkan',
      '📦 Masukkan ke kotak',
      '🧹 Rapikan lantai',
    ],
  ];
  static const road = [
    (
      '🔴',
      'Lampu merah menyala. Apa yang dilakukan pengemudi?',
      'Berhenti',
      'Terus melaju',
    ),
    (
      '🟢',
      'Lampu hijau dan jalan sudah aman. Apa yang dilakukan pengemudi?',
      'Maju hati-hati',
      'Mundur',
    ),
    (
      '🚸',
      'Kamu ingin menyeberang jalan. Apa yang kamu lakukan?',
      'Minta bantuan orang dewasa',
      'Lari sendirian',
    ),
    (
      '⛔',
      'Ada rambu dilarang masuk. Pilih jalanmu.',
      'Cari jalan lain',
      'Masuk saja',
    ),
    (
      '🟡',
      'Lampu berubah kuning. Apa yang dilakukan pengemudi?',
      'Bersiap berhenti',
      'Tambah kecepatan',
    ),
  ];
  String get word => words[round % words.length];
  String get picture => pictures[round % pictures.length];
  int get price => [2, 4, 6][level] + round % 3;
  int get cols => level == 2 ? 3 : 2;
  int get animal => round % 3;
  List<String> get sequence =>
      game == Discovery.garden ? garden : habits[round % habits.length];
  String get story {
    if (step == 0) {
      return 'Kancil menemukan telur di tepi sungai. Ia ingin mencari induknya. Ia pergi ke mana?';
    }
    if (step == 1) {
      return branch == 0
          ? 'Di kebun, Kancil mendengar suara induk ayam. Ia mencari anaknya di dekat pagar. Siapa yang Kancil temui?'
          : 'Di tepi kolam, Kancil melihat seekor bebek mencari telurnya. Siapa yang mencari telur?';
    }
    return branch == 0
        ? 'Induk ayam menghangatkan telur itu. Krek! Anak ayam menetas. Apa yang menetas?'
        : 'Bebek membawa telur ke sarang. Kancil melambaikan tangan. Ke mana telur dibawa?';
  }

  String get prompt => switch (game) {
    Discovery.market =>
      'Bayar ${price * 1000} rupiah untuk ${round.isEven ? "apel" : "jeruk"}.',
    Discovery.fish => 'Huruf apa di awal kata $picture?',
    Discovery.train => 'Susun kata $word.',
    Discovery.zoo => 'Hewan mana yang bersuara tadi?',
    Discovery.puzzle => 'Susun gambar $picture.',
    Discovery.traffic => road[round % road.length].$2,
    Discovery.garden => [
      'Apa yang ditanam?',
      'Biji butuh air.',
      'Tunas perlu sinar.',
      'Bunganya mekar!',
    ][step.clamp(0, 3)],
    Discovery.routine =>
      "${['Cuci tangan', 'Gosok gigi', 'Rapikan mainan'][round % 3]}. Pilih langkah ${math.min(step + 1, 4)}.",
    Discovery.tale => story,
    Discovery.music => 'Ikuti pola bunyi.',
    Discovery.secret =>
      hidden ? 'Temukan urutan harta.' : 'Ingat gambar dari kiri ke kanan.',
  };
  @override
  void initState() {
    super.initState();
    round = c.book.done(game.name);
    _prepare();
  }

  void _prepare() {
    final help = c.book.value('help.${game.name}') > 0;
    level = help ? 0 : (c.book.done(game.name) ~/ 2).clamp(0, 2);
    if (help) round = c.book.value('repeat.${game.name}');
    first = null;
    step = 0;
    errors = 0;
    money = 0;
    won = false;
    hidden = false;
    feedback = null;
    pieces = List.generate(cols * 2, (i) => i);
    final random = math.Random(round + 19);
    for (int i = 0; i <= level; i++) {
      final a = i % cols, b = cols + (i + round) % cols;
      final temp = pieces[a];
      pieces[a] = pieces[b];
      pieces[b] = temp;
    }
    pattern = List.generate(
      3 + level,
      (_) => random.nextInt(game == Discovery.music ? 3 : 4),
    );
    _read();
  }

  ForegroundTimer? _beat;
  @override
  void dispose() {
    _beat?.cancel();
    super.dispose();
  }

  void _read() {
    if (game == Discovery.zoo) {
      c.speech.playGameAudio(
        'wild_$animal',
        ['Meong', 'Mooo', 'Kukuruyuk'][animal],
      );
    } else if (game == Discovery.music) {
      _beat?.cancel();
      int note = 0;
      void play() {
        c.speech.playGameAudio('beat_${pattern[note++]}', 'Ikuti bunyinya');
        if (note < pattern.length) {
          _beat = ForegroundTimer(const Duration(milliseconds: 650), play);
        }
      }

      play();
    } else {
      c.speech.speak(won ? 'Hebat! Tantangan selesai.' : prompt);
    }
  }

  void _miss(String hint) {
    setState(() {
      errors++;
      feedback = hint;
    });
    c.speech.speak(hint);
  }

  void _win({bool sound = true}) {
    if (won) return;
    setState(() {
      won = true;
      feedback = null;
    });
    c.book.rememberDifficulty(game.name, round, errors);
    c.reward(
      game.name,
      skill: switch (game) {
        Discovery.market => 'hitung',
        Discovery.fish || Discovery.train || Discovery.tale => 'baca',
        _ => null,
      },
    );
    if (sound) c.speech.playClip('sfx_correct', 'Hebat!');
  }

  void _next() {
    setState(() {
      step++;
      feedback = null;
    });
    if (game != Discovery.music &&
        game != Discovery.train &&
        game != Discovery.secret) {
      _read();
    }
  }

  Widget _choices(List<Widget> children) => Wrap(
    alignment: WrapAlignment.center,
    spacing: 10,
    runSpacing: 12,
    children: children,
  );
  Widget _button(
    String label,
    void Function() tap, {
    bool mark = false,
    Widget? art,
  }) => StoryActionButton(
    label: label,
    leading: art,
    variant: mark ? StoryButtonVariant.accent : StoryButtonVariant.secondary,
    onPressed: tap,
  );
  List<T> _mix<T>(Iterable<T> list) {
    final result = list.toList()
      ..shuffle(math.Random(round * 43 + game.index + 5));
    return result;
  }

  Widget _image(String name, [double size = 116]) =>
      WordPictureBadge(word: name, size: size);
  Widget _symbol(String emoji) => Text(
    emoji,
    textAlign: TextAlign.center,
    style: const TextStyle(fontSize: 66, height: 1.3),
  );
  Widget _body() {
    switch (game) {
      case Discovery.market:
        return Column(
          children: [
            _image(round.isEven ? 'apel' : 'jeruk'),
            Text(
              'Rp$price.000',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 12),
            _choices([
              for (int i = 0; i < price; i++)
                Icon(
                  Icons.stars_rounded,
                  size: 32,
                  color: i < money
                      ? context.palette.mangoShadow
                      : context.palette.controlBorder,
                ),
            ]),
            Text('Sudah dibayar Rp${money * 1000}'),
            const SizedBox(height: 14),
            _choices([
              for (int n in [1, 2, 5])
                _button('Rp$n.000', () {
                  if (money + n > price) {
                    _miss('Terlalu banyak. Pilih uang yang lebih kecil.');
                    return;
                  }
                  setState(() {
                    money += n;
                    feedback = null;
                  });
                  if (money == price) {
                    _win();
                  } else {
                    c.speech.speak('Kurang ${(price - money) * 1000} rupiah.');
                  }
                }, mark: errors > 0 && n == 1),
            ]),
            TextButton(
              onPressed: () => setState(() => money = 0),
              child: const Text('Hitung ulang'),
            ),
          ],
        );
      case Discovery.fish:
        final target = picture[0];
        final letters = _mix([
          target,
          ...'mknbtr'.split('').where((v) => v != target).take(level + 1),
        ]);
        return Column(
          children: [
            _image(picture),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(28),
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xff86e9ec), Color(0xff1475a2)],
                ),
              ),
              child: _choices([
                for (final l in letters)
                  _button(
                    l,
                    () {
                      if (l == target) {
                        _win();
                      } else {
                        _miss('Dengarkan lagi. $picture.');
                      }
                    },
                    mark: errors > 0 && l == target,
                    art: _image('ikan', 48),
                  ),
              ]),
            ),
          ],
        );
      case Discovery.train:
        final parts = [word.substring(0, 2), word.substring(2)];
        final tiles = _mix([
          ...parts,
          ...['ne', 'ti', 'mo'].take(level + 1),
        ]);
        if (step > 0) tiles.remove(parts.first);
        return Column(
          children: [
            _image(word),
            const SizedBox(height: 8),
            _choices([
              const Text('🚂', style: TextStyle(fontSize: 42)),
              for (int i = 0; i < 2; i++)
                Chip(
                  label: Text(
                    i < step ? parts[i] : '＿',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
            ]),
            const SizedBox(height: 18),
            _choices([
              for (final syllable in tiles)
                PhonicsTileButton(
                  text: syllable,
                  isHint: errors > 0 && syllable == parts[step],
                  onPressed: () {
                    if (syllable != parts[step]) {
                      _miss('Cari bunyi ${parts[step]}.');
                      return;
                    }
                    if (step == 1) {
                      _win();
                    } else {
                      _next();
                      c.speech.speakTile(syllable);
                    }
                  },
                ),
            ]),
          ],
        );
      case Discovery.zoo:
        return _choices([
          for (int i in _mix([0, 1, 2]))
            _button(
              animals[i],
              () {
                if (i == animal) {
                  _win();
                } else {
                  _miss('Itu ${animals[i]}. Dengar lagi, ya.');
                }
              },
              mark: errors > 0 && i == animal,
              art: _image(animals[i], 88),
            ),
        ]);
      case Discovery.puzzle:
        return Column(
          children: [
            _image(picture, 78),
            const SizedBox(height: 10),
            LayoutBuilder(
              builder: (context, box) {
                final size = math.min(box.maxWidth - 12, 324.0);
                return SizedBox(
                  width: size,
                  child: Wrap(
                    children: [
                      for (int i = 0; i < pieces.length; i++)
                        Semantics(
                          button: true,
                          label: 'Potongan ${i + 1}',
                          selected: first == i,
                          child: InkWell(
                            onTap: () {
                              if (first == null) {
                                setState(() => first = i);
                                return;
                              }
                              setState(() {
                                final temp = pieces[i];
                                pieces[i] = pieces[first!];
                                pieces[first!] = temp;
                                first = null;
                              });
                              if (pieces.indexed.every((e) => e.$1 == e.$2)) {
                                _win();
                              }
                            },
                            child: Container(
                              width: size / cols - 0.01,
                              height: size / 2,
                              decoration: BoxDecoration(
                                color: context.palette.warmSurface,
                                border: Border.all(
                                  width: first == i ? 4 : 1,
                                  color: first == i
                                      ? context.palette.mangoShadow
                                      : context.palette.controlBorder,
                                ),
                              ),
                              child: ClipRect(
                                child: OverflowBox(
                                  minWidth: size,
                                  maxWidth: size,
                                  minHeight: size,
                                  maxHeight: size,
                                  alignment: Alignment(
                                    (pieces[i] % cols) * 2 / (cols - 1) - 1,
                                    pieces[i] ~/ cols == 0 ? -1 : 1,
                                  ),
                                  child: _image(picture, size),
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
          ],
        );
      case Discovery.traffic:
        final r = road[round % road.length];
        return Column(
          children: [
            _symbol(r.$1),
            _choices([
              for (final option in _mix([r.$3, r.$4]))
                _button(option, () {
                  if (option == r.$3) {
                    _win();
                  } else {
                    _miss('Coba pilih yang lebih aman.');
                  }
                }, mark: errors > 0 && option == r.$3),
            ]),
          ],
        );
      case Discovery.garden:
      case Discovery.routine:
        return Column(
          children: [
            if (game == Discovery.garden) ...[
              AnimatedSwitcher(
                duration: context.reduceMotion
                    ? Duration.zero
                    : const Duration(milliseconds: 260),
                child: KeyedSubtree(
                  key: ValueKey(step),
                  child: step == 0
                      ? _symbol('🪴')
                      : _image(
                          ['padi', 'daun', 'pohon', 'bunga'][step],
                          76 + step * 16.0,
                        ),
                ),
              ),
            ] else
              _symbol(sequence[step].split(' ').first),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: LinearProgressIndicator(
                value: step / sequence.length,
                minHeight: 8,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            _choices([
              for (final text in _mix(
                sequence,
              ).where((s) => sequence.indexOf(s) >= step))
                _button(text, () {
                  if (sequence[step] != text) {
                    _miss('Sekarang ${sequence[step]}.');
                    return;
                  }
                  if (step == 3) {
                    _win();
                  } else {
                    _next();
                  }
                }, mark: errors > 0 && sequence[step] == text),
            ]),
          ],
        );
      case Discovery.tale:
        final options = step == 0
            ? ['Ke kebun', 'Ke kolam']
            : step == 1
            ? (branch == 0 ? ['Induk ayam', 'Kuda'] : ['Bebek', 'Kelinci'])
            : (branch == 0
                  ? ['Anak ayam', 'Kucing']
                  : ['Ke sarang', 'Ke pasar']);
        return Column(
          children: [
            _image(
              step == 0
                  ? 'kancil'
                  : branch == 0
                  ? 'ayam'
                  : 'laut',
              148,
            ),
            const SizedBox(height: 10),
            _choices([
              for (final choice in _mix(options))
                _button(choice, () {
                  if (step == 0) {
                    branch = options.indexOf(choice);
                    _next();
                  } else if (choice != options.first) {
                    _miss('Yuk, dengar ceritanya lagi.');
                  } else if (step == 1) {
                    _next();
                  } else {
                    _win();
                  }
                }, mark: errors > 0 && choice == options.first),
            ]),
          ],
        );
      case Discovery.music:
      case Discovery.secret:
        final music = game == Discovery.music;
        final symbols = music ? instruments : treasures;
        return Column(
          children: [
            _choices([
              for (int i = 0; i < pattern.length; i++)
                Text(
                  i < step
                      ? '✅'
                      : hidden
                      ? '❔'
                      : symbols[pattern[i]],
                  style: const TextStyle(fontSize: 32),
                ),
            ]),
            const SizedBox(height: 18),
            if (!music && !hidden)
              _button(
                'Aku ingat!',
                () => setState(() => hidden = true),
                mark: true,
              )
            else
              _choices([
                for (int i = 0; i < symbols.length; i++)
                  _button(
                    music
                        ? ['Drum', 'Lonceng', 'Kayu'][i]
                        : ['Bintang', 'Kerang', 'Berlian', 'Karang'][i],
                    () {
                      if (music) {
                        _beat?.cancel();
                        c.speech.playGameAudio('beat_$i', symbols[i]);
                      }
                      if (pattern[step] != i) {
                        setState(() {
                          errors++;
                          feedback = 'Coba lagi, pelan-pelan.';
                          if (!music) hidden = false;
                        });
                        return;
                      }
                      if (step == pattern.length - 1) {
                        _win(sound: !music);
                      } else {
                        _next();
                      }
                    },
                    mark: errors >= 2 && i == pattern[step],
                    art: Text(symbols[i], style: const TextStyle(fontSize: 38)),
                  ),
              ]),
          ],
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return TropicalWorldBackdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          leading: BackButton(onPressed: () => Navigator.pop(context)),
          title: Text(game.title),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: AppTheme.paper(p),
                  child: Column(
                    children: [
                      StatusTag(
                        label:
                            'Tantangan ${round + 1}  •  Tingkat ${level + 1}',
                        icon: Icons.explore_rounded,
                      ),
                      const SizedBox(height: 14),
                      if (won) ...[
                        const TarsiusMascot(size: 140, mood: TarsiusMood.happy),
                        Text(
                          'Hebat! +1 koin',
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                        const SizedBox(height: 16),
                        StoryActionButton(
                          label: 'Main lagi',
                          icon: Icons.replay_rounded,
                          variant: StoryButtonVariant.accent,
                          onPressed: () => setState(() {
                            round++;
                            _prepare();
                          }),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Ke Rumah Tarsius'),
                        ),
                      ] else ...[
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: p.warmSurface,
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: Row(
                            children: [
                              TarsiusMascot(
                                size: 54,
                                mood: feedback == null
                                    ? TarsiusMood.curious
                                    : TarsiusMood.thinking,
                                onTap: _read,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  prompt,
                                  style: Theme.of(
                                    context,
                                  ).textTheme.titleMedium,
                                ),
                              ),
                            ],
                          ),
                        ),
                        TextButton.icon(
                          onPressed: _read,
                          icon: const Icon(Icons.volume_up_rounded),
                          label: const Text('Dengar lagi'),
                        ),
                        _body(),
                        if (feedback != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 16),
                            child: Text(feedback!, textAlign: TextAlign.center),
                          ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
