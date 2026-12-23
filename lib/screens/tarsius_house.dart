part of 'island_map_screen.dart';

class _HouseArt extends StatelessWidget {
  const _HouseArt({required this.book, required this.width});
  final AdventureBook book;
  final double width;
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: width * .78,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          if (book.equipped('Bintang'))
            Positioned(
              top: 0,
              left: 0,
              child: Icon(
                Icons.auto_awesome_rounded,
                color: Colors.amberAccent,
                size: width * .22,
              ),
            ),
          MapBuildingArt(
            kind: MapBuildingKind.soundTreehouse,
            size: width * .77,
          ),
          if (book.equipped('Bunga'))
            Positioned(
              right: 0,
              bottom: 0,
              child: WordPictureBadge(word: 'bunga', size: width * .3),
            ),
          if (book.equipped('Lampion'))
            Positioned(
              top: width * .25,
              right: width * .08,
              child: Text('🏮', style: TextStyle(fontSize: width * .18)),
            ),
          Positioned(
            left: 0,
            bottom: 0,
            child: SizedBox.square(
              dimension: width * .52,
              child: FittedBox(
                child: CustomPaint(
                  size: const Size(72, 72),
                  painter: _Traveler(0, false, 1, book),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _House extends StatelessWidget {
  const _House({
    required this.controller,
    required this.mission,
    required this.secret,
  });
  final AppController controller;
  final VoidCallback mission, secret;
  static const pets = ['Sendiri', 'Kucing', 'Kelinci'];
  static const stickers = [
    'kancil',
    'kupu',
    'kura',
    'gajah',
    'elang',
    'kumbang',
  ];
  @override
  Widget build(BuildContext context) {
    final book = controller.book;
    final theme = Theme.of(context).textTheme;
    final p = context.palette;
    return ListenableBuilder(
      listenable: book,
      builder: (context, _) {
        final review =
            controller.activeProfile?.reviewItemIds.isNotEmpty == true;
        final goal = review
            ? 'Ulangi bunyi'
            : ['Baca bersama', 'Menulis huruf', 'Kebun angka'][book.todayWins %
                  3];
        final left = 3 - math.min(book.todayWins, 3);
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 38),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text('Rumah Tarsius', style: theme.headlineSmall),
                  ),
                  IconButton(
                    tooltip: 'Kembali ke peta',
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              ClipRRect(
                borderRadius: BorderRadius.circular(28),
                child: CustomPaint(
                  painter: IslandHorizon(controller.isDarkMode),
                  child: Column(
                    children: [
                      _HouseArt(book: book, width: 222),
                      Padding(
                        padding: const EdgeInsets.all(12),
                        child: Text(
                          '${book.coins} koin  •  ${book.wins} tantangan',
                          style: theme.titleMedium?.copyWith(
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text('Misi hari ini', style: theme.titleLarge),
              Text(
                left == 0
                    ? 'Tiga tantangan tuntas!'
                    : 'Selesaikan $left tantangan lagi untuk membuka peti.',
              ),
              const SizedBox(height: 10),
              LinearProgressIndicator(
                value: (3 - left) / 3,
                minHeight: 10,
                borderRadius: BorderRadius.circular(12),
              ),
              const SizedBox(height: 16),
              if (book.chestReady)
                StoryActionButton(
                  label: 'Buka peti hadiah',
                  variant: StoryButtonVariant.accent,
                  icon: Icons.redeem_rounded,
                  onPressed: () {
                    book.chest();
                    controller.speech.playClip(
                      'sfx_lesson_done',
                      'Hadiah untukmu!',
                    );
                  },
                )
              else ...[
                if (left == 0)
                  Text(
                    'Peti sudah dibuka. Bonus 3 koin! Lihat album di bawah.',
                  ),
                StoryActionButton(
                  label: goal,
                  icon: Icons.play_arrow_rounded,
                  variant: StoryButtonVariant.accent,
                  onPressed: mission,
                ),
              ],
              const SizedBox(height: 20),
              Text('Teman perjalanan', style: theme.titleLarge),
              Wrap(
                spacing: 8,
                children: [
                  for (int i = 0; i < pets.length; i++)
                    ChoiceChip(
                      label: Text(pets[i]),
                      avatar: i == 0
                          ? null
                          : WordPictureBadge(
                              word: pets[i].toLowerCase(),
                              size: 26,
                            ),
                      selected: book.companion == i,
                      onSelected: (_) => book.setValue('companion', i),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Text('Pakaian dan dekorasi', style: theme.titleLarge),
              const Text(
                'Satu tantangan memberi 1 koin. Ketuk lagi untuk melepas barang yang sudah dibeli.',
              ),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  for (final (item, icon, price) in [
                    ('Topi', '👒', 1),
                    ('Tas', '🎒', 2),
                    ('Jaket', '🧥', 3),
                    ('Bunga', '🌺', 1),
                    ('Lampion', '🏮', 2),
                    ('Bintang', '✨', 2),
                  ])
                    FilterChip(
                      label: Text(
                        '$icon $item${book.owned(item) ? "" : " · $price koin"}',
                      ),
                      selected: book.equipped(item),
                      onSelected: book.owned(item) || book.coins >= price
                          ? (_) => book.toggle(item, price)
                          : null,
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Text('Album satwa Nusantara', style: theme.titleLarge),
              Wrap(
                spacing: 10,
                runSpacing: 8,
                children: [
                  for (int i = 0; i < stickers.length; i++)
                    CircleAvatar(
                      radius: 36,
                      backgroundColor: p.warmSurface,
                      child: i < book.stickers
                          ? WordPictureBadge(word: stickers[i], size: 58)
                          : Icon(
                              Icons.lock_outline_rounded,
                              color: p.inkSecondary,
                            ),
                    ),
                ],
              ),
              const SizedBox(height: 18),
              Text('Medali petualang', style: theme.titleLarge),
              Wrap(
                spacing: 8,
                children: [
                  for (final n in [1, 5, 10, 25])
                    Chip(
                      avatar: Icon(
                        Icons.workspace_premium_rounded,
                        color: book.wins >= n ? p.mangoShadow : p.controlBorder,
                      ),
                      label: Text('$n tantangan'),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              StoryActionButton(
                label: book.wins >= 5
                    ? 'Ke Pulau Misteri'
                    : 'Pulau Misteri · ${book.wins}/5',
                icon: book.wins >= 5
                    ? Icons.sailing_rounded
                    : Icons.lock_rounded,
                onPressed: book.wins >= 5 ? secret : null,
              ),
            ],
          ),
        );
      },
    );
  }
}
