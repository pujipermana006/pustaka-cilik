import 'package:flutter/material.dart';

import '../models/child_profile.dart';
import '../models/phonics_curriculum.dart';
import '../state/app_controller.dart';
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

  void _openLesson(PhonicsLesson lesson) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => LessonPlayScreen(
          controller: widget.controller,
          lessonId: lesson.id,
          title: lesson.title,
          items: lesson.items,
        ),
      ),
    );
  }

  void _openSmartReview(List<PhonicsItem> reviewItems) {
    if (reviewItems.isEmpty) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => LessonPlayScreen(
          controller: widget.controller,
          lessonId: 'smart_review',
          title: 'Dermaga Ulang Pintar',
          items: reviewItems,
          isSmartReview: true,
        ),
      ),
    );
  }

  void _openHijaiyahPlayground() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => HijaiyahPlaygroundScreen(controller: widget.controller),
      ),
    );
  }

  void _openMatchingPlayground() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MatchingPlaygroundScreen(controller: widget.controller),
      ),
    );
  }

  void _openAlphabetTracing() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AlphabetTracingScreen(controller: widget.controller),
      ),
    );
  }

  void _openNumberGarden() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => NumberGardenScreen(controller: widget.controller),
      ),
    );
  }

  void _openColoringStudio() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ColoringStudioScreen(controller: widget.controller),
      ),
    );
  }

  void _openMemoryMatch() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MemoryMatchScreen(controller: widget.controller),
      ),
    );
  }

  void _openCookingKitchen() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CookingKitchenScreen(controller: widget.controller),
      ),
    );
  }

  void _openHomeAppliances() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => HomeAppliancesScreen(controller: widget.controller),
      ),
    );
  }

  void _openCodingLab() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CodingLabScreen(controller: widget.controller),
      ),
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
                  onTap: () => setState(() => _mobileTab = _MobileTab.islands),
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
      _MapLandmarkCard(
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
      _MapLandmarkCard(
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
      _MapLandmarkCard(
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
      _MapLandmarkCard(
        buildingKind: MapBuildingKind.alphabetStudio,
        title: 'Menulis Huruf',
        accentColor: palette.oceanBlue,
        onTap: _openAlphabetTracing,
      ),
      _MapLandmarkCard(
        buildingKind: MapBuildingKind.hijaiyahDome,
        title: 'Taman Hijaiyah',
        accentColor: palette.berryPurple,
        onTap: _openHijaiyahPlayground,
      ),
      _MapLandmarkCard(
        buildingKind: MapBuildingKind.stemWorkshop,
        title: 'Cocokkan Gambar',
        accentColor: palette.coralRed,
        onTap: _openMatchingPlayground,
      ),
      _MapLandmarkCard(
        buildingKind: MapBuildingKind.numberGarden,
        title: 'Kebun Angka',
        accentColor: palette.junglePrimary,
        onTap: _openNumberGarden,
      ),
      _MapLandmarkCard(
        buildingKind: MapBuildingKind.coloringStudio,
        title: 'Sanggar Mewarnai',
        accentColor: palette.berryPurple,
        onTap: _openColoringStudio,
      ),
      _MapLandmarkCard(
        buildingKind: MapBuildingKind.memoryHouse,
        title: 'Kartu Memori',
        accentColor: palette.oceanBlue,
        onTap: _openMemoryMatch,
      ),
      _MapLandmarkCard(
        buildingKind: MapBuildingKind.cookingKitchen,
        title: 'Dapur Cilik',
        accentColor: palette.terracottaSecondary,
        onTap: _openCookingKitchen,
      ),
      _MapLandmarkCard(
        buildingKind: MapBuildingKind.smartHome,
        title: 'Rumah Pintar',
        accentColor: palette.mangoAccent,
        onTap: _openHomeAppliances,
      ),
      _MapLandmarkCard(
        buildingKind: MapBuildingKind.codingLab,
        title: 'Lab Koding',
        accentColor: palette.berryPurple,
        onTap: _openCodingLab,
      ),
    ];

    final active = NusantaraCurriculum.islands.indexWhere(
      (island) => island.id == nextLesson.islandId,
    );
    final wide = maxWidth >= 700;
    final finished = profile.completedLessonIds.contains(nextLesson.id);
    final start = StoryActionButton(
      label: nextLesson.ctaLabel,
      icon: Icons.play_arrow_rounded,
      variant: StoryButtonVariant.accent,
      fullWidth: !wide,
      onPressed: () => _openLesson(nextLesson),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(AppTheme.cardRadius),
          child: CustomPaint(
            painter: IslandHorizon(widget.controller.isDarkMode),
            child: Padding(
              padding: EdgeInsets.all(wide ? 26 : 16),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              finished
                                  ? 'Main lagi'
                                  : 'Petualanganmu  •  ${nextLesson.orderLabel}',
                              style: Theme.of(context).textTheme.labelLarge
                                  ?.copyWith(color: const Color(0xffffe29a)),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              nextLesson.title,
                              style: Theme.of(context).textTheme.headlineMedium
                                  ?.copyWith(color: Colors.white, height: 1.12),
                            ),
                            if (wide) ...[const SizedBox(height: 18), start],
                          ],
                        ),
                      ),
                      SizedBox(
                        width: wide
                            ? 264
                            : maxWidth < 370
                            ? 112
                            : 144,
                        child: Stack(
                          alignment: Alignment.bottomLeft,
                          children: [
                            Align(
                              alignment: Alignment.centerRight,
                              child: MapBuildingArt(
                                kind: landmarks[active].buildingKind,
                                size: wide ? 176 : 104,
                              ),
                            ),
                            TarsiusMascot(
                              size: wide ? 110 : 64,
                              mood: TarsiusMood.speaking,
                              semanticLabel: 'Dengar petunjuk Tarsius',
                              onTap: () => widget.controller.speech.speak(
                                'Ketuk tombol kuning untuk mulai. ${nextLesson.subtitle}',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (!wide) ...[const SizedBox(height: 14), start],
                ],
              ),
            ),
          ),
        ),
        for (final section in [
          ('Pulau membaca', landmarks.take(3), false),
          ('Ayo bermain', landmarks.skip(3), true),
        ]) ...[
          const SizedBox(height: 24),
          Row(
            children: [
              Icon(
                section.$3 ? Icons.toys_rounded : Icons.explore_rounded,
                color: section.$3 ? palette.berryPurple : palette.junglePrimary,
                size: 30,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    section.$1,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, box) {
              final columns = box.maxWidth >= (section.$3 ? 820 : 580)
                  ? 3
                  : section.$3 && box.maxWidth >= 292
                  ? 2
                  : 1;
              final gap = maxWidth < 640 ? 12.0 : 18.0;
              final width = (box.maxWidth - (columns - 1) * gap) / columns;
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (final card in section.$2)
                    SizedBox(width: width, child: card),
                ],
              );
            },
          ),
        ],
        const SizedBox(height: 24),
        // Anchored Smart Review Boat Dock
        _buildSmartReviewBoatCard(context, palette, reviewItems),
      ],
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

class _MapLandmarkCard extends StatelessWidget {
  const _MapLandmarkCard({
    required this.buildingKind,
    required this.title,
    this.progress,
    this.recommended = false,
    required this.accentColor,
    required this.onTap,
  });

  final MapBuildingKind buildingKind;
  final String title;
  final (int, int)? progress;
  final bool recommended;
  final Color accentColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final radius = BorderRadius.circular(24);
    final tint = Color.alphaBlend(
      accentColor.withValues(alpha: .14),
      palette.elevatedSurface,
    );
    return _PressCard(
      builder: (highlight) => Material(
        color: palette.elevatedSurface,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(
            color: recommended
                ? palette.mangoShadow
                : palette.controlBorder.withValues(alpha: .48),
            width: recommended ? 2.5 : 1,
          ),
        ),
        elevation: 3,
        shadowColor: palette.jungleShadow.withValues(alpha: .32),
        child: InkWell(
          onTap: onTap,
          onHighlightChanged: highlight,
          child: LayoutBuilder(
            builder: (context, box) {
              final horizontal =
                  progress != null &&
                  box.maxWidth >= 258 &&
                  MediaQuery.sizeOf(context).width < 636;
              final art = Ink(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [tint, palette.elevatedSurface],
                  ),
                ),
                child: Center(
                  child: MapBuildingArt(
                    kind: buildingKind,
                    size: horizontal
                        ? 86
                        : box.maxWidth < 190
                        ? 104
                        : 134,
                  ),
                ),
              );
              final (done, total) = progress ?? (0, 0);
              final caption = Padding(
                padding: const EdgeInsets.fromLTRB(10, 6, 10, 14),
                child: Column(
                  crossAxisAlignment: horizontal
                      ? CrossAxisAlignment.start
                      : CrossAxisAlignment.center,
                  children: [
                    Text(
                      title,
                      textAlign: horizontal
                          ? TextAlign.start
                          : TextAlign.center,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontSize: box.maxWidth < 190 ? 16 : 18,
                      ),
                    ),
                    if (progress != null) ...[
                      const SizedBox(height: 6),
                      Semantics(
                        label: '$done dari $total pos selesai',
                        child: Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            for (int i = 0; i < total; i++)
                              Icon(
                                i < done
                                    ? Icons.star_rounded
                                    : Icons.star_outline_rounded,
                                color: i < done
                                    ? palette.mangoShadow
                                    : palette.inkSecondary,
                                size: 22,
                              ),
                            if (recommended)
                              Text(
                                '  Lanjut',
                                style: Theme.of(context).textTheme.labelLarge,
                              ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              );
              return horizontal
                  ? Row(
                      children: [
                        SizedBox(width: 100, child: art),
                        Expanded(child: caption),
                        Icon(Icons.chevron_right_rounded, color: accentColor),
                        const SizedBox(width: 8),
                      ],
                    )
                  : Column(children: [art, caption]);
            },
          ),
        ),
      ),
    );
  }
}

class _PressCard extends StatefulWidget {
  const _PressCard({required this.builder});
  final Widget Function(ValueChanged<bool>) builder;
  @override
  State<_PressCard> createState() => _PressCardState();
}

class _PressCardState extends State<_PressCard> {
  bool pressed = false;
  @override
  Widget build(BuildContext context) => AnimatedScale(
    duration: context.reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 120),
    scale: pressed && !context.reduceMotion ? 0.96 : 1,
    child: widget.builder((value) => setState(() => pressed = value)),
  );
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
      child: Row(
        children: [
          Expanded(
            child: Column(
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
            ),
          ),
          const SizedBox(width: 12),
          StoryActionButton(
            label: isCompleted ? 'Main Lagi' : 'Buka ${lesson.orderLabel}',
            icon: Icons.play_arrow_rounded,
            variant: isCompleted
                ? StoryButtonVariant.secondary
                : StoryButtonVariant.accent,
            onPressed: onPlay,
          ),
        ],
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
