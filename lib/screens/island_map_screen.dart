import 'dart:math' as math;
import 'dart:ui' show PathMetric;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../models/child_profile.dart';
import '../models/phonics_curriculum.dart';
import '../state/app_controller.dart';
import '../state/adventure_book.dart';
import '../widgets/play_session.dart';
import '../widgets/word_illustration.dart';
import 'discovery_screen.dart';
import '../theme/app_theme.dart';
import '../widgets/island_horizon.dart';
import '../widgets/nusantara_map_buildings.dart';
import '../widgets/story_controls.dart';
import '../widgets/tarsius_mascot.dart';
import 'alphabet_tracing_screen.dart';
import 'coding_lab_screen.dart';
import 'coloring_studio_screen.dart';
import 'cooking_kitchen_screen.dart';
import 'hijaiyah_playground_screen.dart';
import 'home_appliances_screen.dart';
import 'lesson_play_screen.dart';
import 'matching_playground_screen.dart';
import 'memory_match_screen.dart';
import 'number_garden_screen.dart';
import 'parent_zone_screen.dart';

part 'adventure_map.dart';
part 'tarsius_house.dart';

enum _MobileTab { islands, smartReview }

class IslandMapScreen extends StatefulWidget {
  const IslandMapScreen({
    super.key,
    required this.controller,
    required this.profile,
  });

  final AppController controller;
  final ChildProfile profile;

  @override
  State<IslandMapScreen> createState() => _IslandMapScreenState();
}

class _IslandMapScreenState extends State<IslandMapScreen> {
  _MobileTab _mobileTab = _MobileTab.islands;

  AdventureBook get book => widget.controller.book;
  double _zoom = 1;
  final _mapKey = GlobalKey<_AdventureMapState>();
  final _scroll = ScrollController();
  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _choosePlace(List<_Place> places) async {
    final selected = await showModalBottomSheet<int>(
      context: context,
      showDragHandle: true,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (ctx) => FractionallySizedBox(
        heightFactor: .8,
        child: Column(
          children: [
            Text('Mau ke mana?', style: Theme.of(ctx).textTheme.headlineSmall),
            const SizedBox(height: 10),
            Expanded(
              child: ListView.builder(
                itemCount: places.length,
                itemBuilder: (ctx, i) {
                  final place = places[i];
                  return ListTile(
                    leading: place.game == null
                        ? MapBuildingArt(kind: place.buildingKind, size: 46)
                        : WordPictureBadge(word: place.game!.word, size: 44),
                    title: Text(place.title),
                    trailing: Icon(
                      place.locked
                          ? Icons.lock_rounded
                          : Icons.chevron_right_rounded,
                    ),
                    onTap: () => Navigator.pop(ctx, i),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
    if (mounted && selected != null) {
      await _mapKey.currentState?.visit(selected);
    }
  }

  void _play(Widget screen, String guide, IconData icon, Color color) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PlaySession(
          controller: widget.controller,
          guide: guide,
          icon: icon,
          color: color,
          child: screen,
        ),
      ),
    );
  }

  void _discover(Discovery game) {
    if (game == Discovery.secret && book.wins < 5) {
      final hint =
          'Selesaikan ${5 - book.wins} tantangan lagi untuk membuka Pulau Misteri.';
      widget.controller.speech.speak(hint);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(hint)));
      return;
    }
    _play(
      DiscoveryScreen(controller: widget.controller, game: game),
      game.guide,
      Icons.explore_rounded,
      context.palette.oceanBlue,
    );
  }

  void _house() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (ctx) => _House(
        controller: widget.controller,
        mission: () {
          Navigator.pop(ctx);
          final review = widget.controller.getReviewItems(widget.profile);
          if (review.isNotEmpty) {
            _openSmartReview(review.take(3).toList());
          } else if (book.todayWins % 3 == 0) {
            _openLesson(
              widget.controller.buildNextRecommendedLesson(widget.profile),
            );
          } else if (book.todayWins % 3 == 1) {
            _openAlphabetTracing();
          } else {
            _openNumberGarden();
          }
        },
        secret: () {
          Navigator.pop(ctx);
          _discover(Discovery.secret);
        },
      ),
    );
  }

  void _openLesson(PhonicsLesson lesson) {
    _play(
      LessonPlayScreen(
        controller: widget.controller,
        lessonId: lesson.id,
        title: lesson.title,
        items: lesson.items,
      ),
      'Dengar dan ikuti bunyinya. Ketuk Bantu aku kalau kamu butuh petunjuk.',
      Icons.menu_book_rounded,
      context.palette.junglePrimary,
    );
  }

  void _openSmartReview(List<PhonicsItem> reviewItems) {
    if (reviewItems.isEmpty) return;
    _play(
      LessonPlayScreen(
        controller: widget.controller,
        lessonId: 'smart_review',
        title: 'Dermaga Ulang Pintar',
        items: reviewItems,
        isSmartReview: true,
      ),
      'Yuk, ulangi bunyi yang sudah kita pelajari.',
      Icons.sailing_rounded,
      context.palette.oceanBlue,
    );
  }

  void _openHijaiyahPlayground() {
    _play(
      HijaiyahPlaygroundScreen(controller: widget.controller),
      'Pilih huruf, dengar bunyinya, lalu coba tulis.',
      Icons.auto_awesome_rounded,
      context.palette.berryPurple,
    );
  }

  void _openMatchingPlayground() {
    _play(
      MatchingPlaygroundScreen(controller: widget.controller),
      'Pilih dua gambar yang berpasangan atau ikuti contoh.',
      Icons.extension_rounded,
      context.palette.oceanBlue,
    );
  }

  void _openAlphabetTracing() {
    _play(
      AlphabetTracingScreen(controller: widget.controller),
      'Mulai dari angka satu. Tarik garis mengikuti panah.',
      Icons.edit_rounded,
      context.palette.oceanBlue,
    );
  }

  void _openNumberGarden() {
    _play(
      NumberGardenScreen(controller: widget.controller),
      'Pilih angka lalu ikuti arah panah atau hitung bendanya.',
      Icons.looks_one_rounded,
      context.palette.junglePrimary,
    );
  }

  void _openColoringStudio() {
    _play(
      ColoringStudioScreen(controller: widget.controller),
      'Pilih warna lalu sentuh bagian gambar yang ingin diwarnai.',
      Icons.palette_rounded,
      context.palette.berryPurple,
    );
  }

  void _openMemoryMatch() {
    _play(
      MemoryMatchScreen(controller: widget.controller),
      'Buka dua kartu. Cari pasangan yang sama.',
      Icons.grid_view_rounded,
      context.palette.oceanBlue,
    );
  }

  void _openCookingKitchen() {
    _play(
      CookingKitchenScreen(controller: widget.controller),
      'Pilih hidangan. Ketuk bahan, aduk empat kali, lalu cicipi.',
      Icons.restaurant_rounded,
      context.palette.terracottaSecondary,
    );
  }

  void _openHomeAppliances() {
    _play(
      HomeAppliancesScreen(controller: widget.controller),
      'Pilih alat dan cari tombol untuk menyalakannya.',
      Icons.lightbulb_rounded,
      context.palette.mangoAccent,
    );
  }

  void _openCodingLab() {
    _play(
      CodingLabScreen(controller: widget.controller),
      'Susun panah agar Tarsius sampai di bintang. Ketuk jalankan.',
      Icons.code_rounded,
      context.palette.berryPurple,
    );
  }

  Future<void> _openParentZone() async {
    final allowed = await showParentalGateDialog(context);
    if (!allowed || !mounted) return;
    final nextLesson = widget.controller.buildNextRecommendedLesson(
      widget.profile,
    );
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ParentZoneScreen(
          controller: widget.controller,
          onStartFirstLesson: () => _openLesson(nextLesson),
        ),
      ),
    );
  }

  void _openIslandPosSheet(PhonicsIsland island, MapBuildingKind buildingKind) {
    final palette = context.palette;
    final completed = widget.profile.completedLessonIds;
    final recommended = widget.controller
        .buildNextRecommendedLesson(widget.profile)
        .id;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: palette.elevatedSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(22, 16, 22, 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 48,
                    height: 5,
                    decoration: BoxDecoration(
                      color: palette.controlBorder,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    MapBuildingArt(kind: buildingKind, size: 74),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            island.name,
                            style: Theme.of(ctx).textTheme.headlineMedium,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            island.tagline,
                            style: Theme.of(ctx).textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                for (var i = 0; i < island.lessons.length; i++) ...[
                  if (i > 0) const SizedBox(height: 12),
                  _SheetLessonTile(
                    lesson: island.lessons[i],
                    isCompleted: completed.contains(island.lessons[i].id),
                    isRecommended: island.lessons[i].id == recommended,
                    onPlay: () {
                      Navigator.of(ctx).pop();
                      _openLesson(island.lessons[i]);
                    },
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final profile = widget.profile;
    final nextLesson = widget.controller.buildNextRecommendedLesson(profile);
    final reviewItems = widget.controller.getReviewItems(profile);

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final isPhone = width < 760;

        return TropicalWorldBackdrop(
          child: Scaffold(
            backgroundColor: Colors.transparent,
            appBar: _buildTopShell(context, palette, profile, isPhone),
            bottomNavigationBar: isPhone
                ? _buildMobileBottomNav(context, palette, reviewItems.length)
                : null,
            body: SafeArea(
              child: SingleChildScrollView(
                controller: _scroll,
                padding: EdgeInsets.fromLTRB(
                  isPhone ? 14 : 28,
                  10,
                  isPhone ? 14 : 28,
                  isPhone ? 32 : 44,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1120),
                    child: isPhone && _mobileTab == _MobileTab.smartReview
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _buildSmartReviewBoatCard(
                                context,
                                palette,
                                reviewItems,
                              ),
                              const SizedBox(height: 18),
                              StoryActionButton(
                                label: 'Kembali ke Peta Pulau',
                                icon: Icons.explore_rounded,
                                variant: StoryButtonVariant.ocean,
                                onPressed: () => setState(
                                  () => _mobileTab = _MobileTab.islands,
                                ),
                              ),
                            ],
                          )
                        : _buildInteractiveVillageMap(
                            context: context,
                            palette: palette,
                            profile: profile,
                            nextLesson: nextLesson,
                            reviewItems: reviewItems,
                            maxWidth: width,
                          ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  PreferredSizeWidget _buildTopShell(
    BuildContext context,
    AppPalette palette,
    ChildProfile profile,
    bool isPhone,
  ) {
    final starsEarned = profile.completedLessonIds.length;
    return AppBar(
      toolbarHeight: 72,
      title: Row(
        children: [
          Icon(Icons.stars_rounded, color: palette.mangoShadow, size: 36),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Hai, ${profile.name}!',
                  style: Theme.of(context).textTheme.titleLarge,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  '$starsEarned/${NusantaraCurriculum.totalLessonsCount} bintang',
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(fontSize: 13),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          tooltip: widget.controller.soundEnabled
              ? 'Matikan suara panduan'
              : 'Nyalakan suara panduan',
          icon: Icon(
            widget.controller.soundEnabled
                ? Icons.volume_up_rounded
                : Icons.volume_off_rounded,
          ),
          onPressed: widget.controller.toggleSound,
        ),
        IconButton(
          tooltip: widget.controller.isDarkMode
              ? 'Ganti ke Mode Siang'
              : 'Ganti ke Mode Malam',
          icon: Icon(
            widget.controller.isDarkMode
                ? Icons.wb_sunny_rounded
                : Icons.nights_stay_rounded,
          ),
          onPressed: widget.controller.toggleThemeMode,
        ),
        if (!isPhone) ...[
          const SizedBox(width: 6),
          StoryActionButton(
            label: 'Ganti Anak',
            icon: Icons.switch_account_rounded,
            onPressed: () => widget.controller.selectProfile(null),
          ),
          const SizedBox(width: 10),
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: StoryActionButton(
              label: 'Pojok Orang Tua',
              icon: Icons.lock_rounded,
              onPressed: _openParentZone,
            ),
          ),
        ] else
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: IconButton(
              tooltip: 'Ganti Profil Anak',
              icon: const Icon(Icons.switch_account_rounded),
              onPressed: () => widget.controller.selectProfile(null),
            ),
          ),
      ],
    );
  }

  Widget _buildMobileBottomNav(
    BuildContext context,
    AppPalette palette,
    int reviewCount,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: palette.elevatedSurface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border(top: BorderSide(color: palette.controlBorder, width: 2)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: Row(
            children: [
              Expanded(
                child: _MobileNavButton(
                  label: 'Peta',
                  icon: Icons.explore_outlined,
                  activeIcon: Icons.explore_rounded,
                  isActive: _mobileTab == _MobileTab.islands,
                  onTap: () {
                    if (_mobileTab == _MobileTab.islands &&
                        _scroll.hasClients) {
                      if (context.reduceMotion) {
                        _scroll.jumpTo(0);
                      } else {
                        _scroll.animateTo(
                          0,
                          duration: const Duration(milliseconds: 320),
                          curve: Curves.easeOut,
                        );
                      }
                    }
                    setState(() => _mobileTab = _MobileTab.islands);
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _MobileNavButton(
                  label: reviewCount > 0 ? 'Ulang ($reviewCount)' : 'Ulang',
                  icon: Icons.sailing_outlined,
                  activeIcon: Icons.sailing_rounded,
                  isActive: _mobileTab == _MobileTab.smartReview,
                  onTap: () =>
                      setState(() => _mobileTab = _MobileTab.smartReview),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _MobileNavButton(
                  label: 'Hijaiyah',
                  icon: Icons.auto_awesome_outlined,
                  activeIcon: Icons.auto_awesome_rounded,
                  isActive: false,
                  onTap: _openHijaiyahPlayground,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _MobileNavButton(
                  label: 'Orang Tua',
                  icon: Icons.lock_outline_rounded,
                  activeIcon: Icons.lock_rounded,
                  isActive: false,
                  onTap: _openParentZone,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInteractiveVillageMap({
    required BuildContext context,
    required AppPalette palette,
    required ChildProfile profile,
    required PhonicsLesson nextLesson,
    required List<PhonicsItem> reviewItems,
    required double maxWidth,
  }) {
    final pulau1 = NusantaraCurriculum.islands[0];
    final pulau2 = NusantaraCurriculum.islands[1];
    final pulau3 = NusantaraCurriculum.islands[2];

    int doneFor(PhonicsIsland island) => island.lessons
        .where((l) => profile.completedLessonIds.contains(l.id))
        .length;

    final landmarks = [
      _Place(
        buildingKind: MapBuildingKind.soundTreehouse,
        title: 'Rumah Bunyi Rimba',
        progress: (doneFor(pulau1), pulau1.lessons.length),
        recommended:
            nextLesson.islandId == pulau1.id &&
            !profile.completedLessonIds.contains(nextLesson.id),
        accentColor: palette.junglePrimary,
        onTap: () =>
            _openIslandPosSheet(pulau1, MapBuildingKind.soundTreehouse),
      ),
      _Place(
        buildingKind: MapBuildingKind.syllableLighthouse,
        title: 'Menara Suku Kata',
        progress: (doneFor(pulau2), pulau2.lessons.length),
        recommended:
            nextLesson.islandId == pulau2.id &&
            !profile.completedLessonIds.contains(nextLesson.id),
        accentColor: palette.oceanBlue,
        onTap: () =>
            _openIslandPosSheet(pulau2, MapBuildingKind.syllableLighthouse),
      ),
      _Place(
        buildingKind: MapBuildingKind.wordLibraryHut,
        title: 'Pondok Cerita Kata',
        progress: (doneFor(pulau3), pulau3.lessons.length),
        recommended:
            nextLesson.islandId == pulau3.id &&
            !profile.completedLessonIds.contains(nextLesson.id),
        accentColor: palette.terracottaSecondary,
        onTap: () =>
            _openIslandPosSheet(pulau3, MapBuildingKind.wordLibraryHut),
      ),
      _Place(
        buildingKind: MapBuildingKind.alphabetStudio,
        title: 'Menulis Huruf',
        accentColor: palette.oceanBlue,
        onTap: _openAlphabetTracing,
      ),
      _Place(
        buildingKind: MapBuildingKind.hijaiyahDome,
        title: 'Taman Hijaiyah',
        accentColor: palette.berryPurple,
        onTap: _openHijaiyahPlayground,
      ),
      _Place(
        buildingKind: MapBuildingKind.stemWorkshop,
        title: 'Cocokkan Gambar',
        accentColor: palette.coralRed,
        onTap: _openMatchingPlayground,
      ),
      _Place(
        buildingKind: MapBuildingKind.numberGarden,
        title: 'Kebun Angka',
        accentColor: palette.junglePrimary,
        onTap: _openNumberGarden,
      ),
      _Place(
        buildingKind: MapBuildingKind.coloringStudio,
        title: 'Sanggar Mewarnai',
        accentColor: palette.berryPurple,
        onTap: _openColoringStudio,
      ),
      _Place(
        buildingKind: MapBuildingKind.memoryHouse,
        title: 'Kartu Memori',
        accentColor: palette.oceanBlue,
        onTap: _openMemoryMatch,
      ),
      _Place(
        buildingKind: MapBuildingKind.cookingKitchen,
        title: 'Dapur Cilik',
        accentColor: palette.terracottaSecondary,
        onTap: _openCookingKitchen,
      ),
      _Place(
        buildingKind: MapBuildingKind.smartHome,
        title: 'Rumah Pintar',
        accentColor: palette.mangoAccent,
        onTap: _openHomeAppliances,
      ),
      _Place(
        buildingKind: MapBuildingKind.codingLab,
        title: 'Lab Koding',
        accentColor: palette.berryPurple,
        onTap: _openCodingLab,
      ),
    ];

    final wide = maxWidth >= 700;
    final start = StoryActionButton(
      label: nextLesson.ctaLabel,
      icon: Icons.play_arrow_rounded,
      variant: StoryButtonVariant.accent,
      fullWidth: !wide,
      onPressed: () => _openLesson(nextLesson),
    );
    return ListenableBuilder(
      listenable: book,
      builder: (context, _) {
        final places = [
          ...landmarks,
          for (final game in Discovery.values)
            _Place(
              buildingKind: MapBuildingKind.wordLibraryHut,
              game: game,
              title: game.title,
              accentColor: game.index.isEven
                  ? palette.oceanBlue
                  : palette.berryPurple,
              onTap: () => _discover(game),
              locked: game == Discovery.secret && book.wins < 5,
            ),
          _Place(
            buildingKind: MapBuildingKind.soundTreehouse,
            title: 'Pulang ke Rumah',
            accentColor: palette.junglePrimary,
            onTap: _house,
          ),
        ];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(30),
              child: CustomPaint(
                painter: IslandHorizon(widget.controller.isDarkMode),
                child: Padding(
                  padding: EdgeInsets.all(wide ? 22 : 12),
                  child: Column(
                    children: [
                      InkWell(
                        onTap: _house,
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Rumah Tarsius',
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineSmall
                                        ?.copyWith(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w900,
                                        ),
                                  ),
                                  Text(
                                    '${book.coins} koin   •   ${math.min(3, book.todayWins)}/3 misi',
                                    style: const TextStyle(
                                      color: Color(0xffffe9ae),
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  TextButton.icon(
                                    style: TextButton.styleFrom(
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 4,
                                      ),
                                    ),
                                    onPressed: _house,
                                    icon: Icon(
                                      book.chestReady
                                          ? Icons.redeem_rounded
                                          : Icons.home_rounded,
                                    ),
                                    label: Text(
                                      book.chestReady
                                          ? 'Buka peti'
                                          : 'Masuk rumah',
                                    ),
                                  ),
                                  if (wide) start,
                                ],
                              ),
                            ),
                            _HouseArt(
                              book: book,
                              width: wide ? 270 : math.min(142, maxWidth * .36),
                            ),
                          ],
                        ),
                      ),
                      if (!wide) ...[const SizedBox(height: 6), start],
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Icon(
                  Icons.explore_rounded,
                  color: palette.junglePrimary,
                  size: 32,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      'Peta Petualangan',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Dengar cara bermain',
                  onPressed: () => widget.controller.speech.speak(
                    'Pilih gambar tempat yang ingin kamu kunjungi. Tarsius akan berjalan ke sana!',
                  ),
                  icon: const Icon(Icons.volume_up_rounded),
                ),
              ],
            ),
            Row(
              children: [
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: () => _choosePlace(places),
                      icon: const Icon(Icons.list_alt_rounded),
                      label: const Text('Pilih tujuan'),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Perkecil peta',
                  onPressed: _zoom <= 1
                      ? null
                      : () => setState(() => _zoom -= .25),
                  icon: const Icon(Icons.zoom_out_rounded),
                ),
                Text('${(_zoom * 100).round()}%'),
                IconButton(
                  tooltip: 'Perbesar peta',
                  onPressed: _zoom >= 2
                      ? null
                      : () => setState(() => _zoom += .25),
                  icon: const Icon(Icons.zoom_in_rounded),
                ),
              ],
            ),
            const SizedBox(height: 12),
            LayoutBuilder(
              builder: (ctx, box) => SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SizedBox(
                  width: box.maxWidth * _zoom,
                  child: _AdventureMap(
                    key: _mapKey,
                    places: places,
                    book: book,
                    zoom: _zoom,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            // Anchored Smart Review Boat Dock
            _buildSmartReviewBoatCard(context, palette, reviewItems),
          ],
        );
      },
    );
  }

  Widget _buildSmartReviewBoatCard(
    BuildContext context,
    AppPalette palette,
    List<PhonicsItem> reviewItems,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: AppTheme.paper(palette),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: palette.oceanBlue.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  Icons.sailing_rounded,
                  color: palette.oceanBlue,
                  size: 26,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Dermaga Ulang Pintar',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              StatusTag(label: '${reviewItems.length} butir'),
            ],
          ),
          const SizedBox(height: 10),
          if (reviewItems.isEmpty)
            Text(
              'Nanti, bunyi yang perlu kamu coba lagi akan muncul di sini.',
              style: Theme.of(context).textTheme.bodyMedium,
            )
          else ...[
            Text(
              'Ada ${reviewItems.length} bunyi seru yang siap diulang santai bersama Tarsius:',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: palette.inkPrimary),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final item in reviewItems.take(6))
                  StatusTag(label: item.display, emphasized: true),
              ],
            ),
            const SizedBox(height: 16),
            StoryActionButton(
              label: 'Latih Ulang ${reviewItems.length} Butir Sekarang',
              icon: Icons.replay_rounded,
              variant: StoryButtonVariant.ocean,
              fullWidth: true,
              onPressed: () => _openSmartReview(reviewItems),
            ),
          ],
        ],
      ),
    );
  }
}

class _SheetLessonTile extends StatelessWidget {
  const _SheetLessonTile({
    required this.lesson,
    required this.isCompleted,
    required this.isRecommended,
    required this.onPlay,
  });

  final PhonicsLesson lesson;
  final bool isCompleted;
  final bool isRecommended;
  final VoidCallback onPlay;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: palette.warmSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isCompleted
              ? palette.junglePrimary
              : (isRecommended ? palette.mangoShadow : palette.controlBorder),
          width: 2.2,
        ),
      ),
      child: LayoutBuilder(
        builder: (context, box) {
          final stacked =
              box.maxWidth < 450 ||
              MediaQuery.textScalerOf(context).scale(16) > 20;
          final details = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              StatusTag(
                label: lesson.orderLabel,
                icon: isCompleted
                    ? Icons.star_rounded
                    : Icons.auto_stories_rounded,
                emphasized: isCompleted,
              ),
              const SizedBox(height: 8),
              Text(
                lesson.title,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 4),
              Text(
                lesson.items.map((e) => e.display).join(' • '),
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          );
          final button = StoryActionButton(
            label: isCompleted ? 'Main Lagi' : 'Buka ${lesson.orderLabel}',
            icon: Icons.play_arrow_rounded,
            variant: isCompleted
                ? StoryButtonVariant.secondary
                : StoryButtonVariant.accent,
            onPressed: onPlay,
            fullWidth: stacked,
          );
          if (stacked) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [details, const SizedBox(height: 12), button],
            );
          }
          return Row(
            children: [
              Expanded(child: details),
              const SizedBox(width: 12),
              Flexible(child: button),
            ],
          );
        },
      ),
    );
  }
}

class _MobileNavButton extends StatelessWidget {
  const _MobileNavButton({
    required this.label,
    required this.icon,
    required this.activeIcon,
    required this.isActive,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final IconData activeIcon;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Semantics(
      button: true,
      selected: isActive,
      label: label,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 52),
          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 8),
          decoration: BoxDecoration(
            color: isActive ? palette.junglePrimary : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isActive ? activeIcon : icon,
                size: 22,
                color: isActive ? palette.onJunglePrimary : palette.inkPrimary,
              ),
              const SizedBox(height: 3),
              Text(
                label,
                maxLines: 2,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: isActive
                      ? palette.onJunglePrimary
                      : palette.inkPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
