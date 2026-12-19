import 'package:flutter/material.dart';

import '../models/child_profile.dart';
import '../models/phonics_curriculum.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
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

enum _MobileTab {
  islands,
  smartReview,
}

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
          title: '${lesson.orderLabel}: ${lesson.title}',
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
        builder: (_) => HijaiyahPlaygroundScreen(
          controller: widget.controller,
        ),
      ),
    );
  }

  void _openMatchingPlayground() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MatchingPlaygroundScreen(
          controller: widget.controller,
        ),
      ),
    );
  }

  void _openAlphabetTracing() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AlphabetTracingScreen(
          controller: widget.controller,
        ),
      ),
    );
  }

  void _openNumberGarden() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => NumberGardenScreen(
          controller: widget.controller,
        ),
      ),
    );
  }

  void _openColoringStudio() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ColoringStudioScreen(
          controller: widget.controller,
        ),
      ),
    );
  }

  void _openMemoryMatch() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MemoryMatchScreen(
          controller: widget.controller,
        ),
      ),
    );
  }

  void _openCookingKitchen() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CookingKitchenScreen(
          controller: widget.controller,
        ),
      ),
    );
  }

  void _openHomeAppliances() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => HomeAppliancesScreen(
          controller: widget.controller,
        ),
      ),
    );
  }

  void _openCodingLab() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CodingLabScreen(
          controller: widget.controller,
        ),
      ),
    );
  }

  Future<void> _openParentZone() async {
    final allowed = await showParentalGateDialog(context);
    if (!allowed || !mounted) return;
    final nextLesson =
        widget.controller.buildNextRecommendedLesson(widget.profile);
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
    final recommended =
        widget.controller.buildNextRecommendedLesson(widget.profile).id;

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
        final isPhone = width < 640;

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
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: palette.elevatedSurface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: palette.controlBorder, width: 1.8),
            ),
            child: const TarsiusMascot(size: 38, mood: TarsiusMood.happy),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Peta PustakaCilik',
                  style: Theme.of(context).textTheme.titleLarge,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  'Pembaca: ${profile.name} • $starsEarned/${NusantaraCurriculum.totalLessonsCount} Bintang',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontSize: 13,
                      ),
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
        border: Border(
          top: BorderSide(color: palette.controlBorder, width: 2),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: Row(
            children: [
              Expanded(
                child: _MobileNavButton(
                  label: 'Peta Pulau',
                  icon: Icons.explore_outlined,
                  activeIcon: Icons.explore_rounded,
                  isActive: _mobileTab == _MobileTab.islands,
                  onTap: () => setState(() => _mobileTab = _MobileTab.islands),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _MobileNavButton(
                  label: reviewCount > 0 ? 'Ulang ($reviewCount)' : 'Ulang Pintar',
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final pulau1 = NusantaraCurriculum.islands[0];
    final pulau2 = NusantaraCurriculum.islands[1];
    final pulau3 = NusantaraCurriculum.islands[2];

    int doneFor(PhonicsIsland island) => island.lessons
        .where((l) => profile.completedLessonIds.contains(l.id))
        .length;

    final int columns = maxWidth >= 920 ? 3 : (maxWidth >= 560 ? 2 : 1);

    final landmarks = [
      _MapLandmarkCard(
        buildingKind: MapBuildingKind.soundTreehouse,
        title: 'Rumah Bunyi Rimba',
        subtitle: 'Kenal bunyi vokal & konsonan',
        badgeLabel: '${doneFor(pulau1)}/${pulau1.lessons.length} Pos',
        accentColor: palette.junglePrimary,
        shadowColor: palette.jungleShadow,
        onTap: () =>
            _openIslandPosSheet(pulau1, MapBuildingKind.soundTreehouse),
      ),
      _MapLandmarkCard(
        buildingKind: MapBuildingKind.syllableLighthouse,
        title: 'Menara Suku Kata',
        subtitle: 'Gabung bunyi ba-bi-bu-ma-mi-mu',
        badgeLabel: '${doneFor(pulau2)}/${pulau2.lessons.length} Pos',
        accentColor: palette.oceanBlue,
        shadowColor: palette.oceanShadow,
        onTap: () =>
            _openIslandPosSheet(pulau2, MapBuildingKind.syllableLighthouse),
      ),
      _MapLandmarkCard(
        buildingKind: MapBuildingKind.wordLibraryHut,
        title: 'Pondok Cerita Kata',
        subtitle: 'Susun suku kata jadi kata benda',
        badgeLabel: '${doneFor(pulau3)}/${pulau3.lessons.length} Pos',
        accentColor: palette.terracottaSecondary,
        shadowColor: palette.coralShadow,
        onTap: () =>
            _openIslandPosSheet(pulau3, MapBuildingKind.wordLibraryHut),
      ),
      _MapLandmarkCard(
        buildingKind: MapBuildingKind.alphabetStudio,
        title: 'Sanggar Alfabet A-Z',
        subtitle: 'Tracing node berurutan & suara',
        badgeLabel: 'Latihan Tracing Alfabet A-Z',
        accentColor: palette.oceanBlue,
        shadowColor: palette.oceanShadow,
        onTap: _openAlphabetTracing,
      ),
      _MapLandmarkCard(
        buildingKind: MapBuildingKind.hijaiyahDome,
        title: 'Kubah Taman Hijaiyah',
        subtitle: '28 huruf, harakat, tebak & tulis',
        badgeLabel: 'Buka Playground Hijaiyah',
        accentColor: palette.berryPurple,
        shadowColor: palette.berryShadow,
        onTap: _openHijaiyahPlayground,
      ),
      _MapLandmarkCard(
        buildingKind: MapBuildingKind.stemWorkshop,
        title: 'Bengkel Cocokkan & STEM',
        subtitle: 'Sebelah badan, beda bentuk & pola',
        badgeLabel: 'Main Worksheet Cocokkan',
        accentColor: palette.coralRed,
        shadowColor: palette.coralShadow,
        onTap: _openMatchingPlayground,
      ),
      _MapLandmarkCard(
        buildingKind: MapBuildingKind.numberGarden,
        title: 'Kebun Angka 0-10',
        subtitle: 'Tracing angka, hitung & tambah kurang',
        badgeLabel: 'Buka Kebun Angka 0-10',
        accentColor: palette.junglePrimary,
        shadowColor: palette.jungleShadow,
        onTap: _openNumberGarden,
      ),
      _MapLandmarkCard(
        buildingKind: MapBuildingKind.coloringStudio,
        title: 'Sanggar Mewarnai',
        subtitle: 'Warnai pemandangan, karakter & bus Tayo',
        badgeLabel: 'Buka Sanggar Mewarnai',
        accentColor: palette.berryPurple,
        shadowColor: palette.berryShadow,
        onTap: _openColoringStudio,
      ),
      _MapLandmarkCard(
        buildingKind: MapBuildingKind.memoryHouse,
        title: 'Rumah Kartu Memori',
        subtitle: 'Cocokkan pasangan bus, hewan & buah',
        badgeLabel: 'Main Kartu Memori',
        accentColor: palette.oceanBlue,
        shadowColor: palette.oceanShadow,
        onTap: _openMemoryMatch,
      ),
      _MapLandmarkCard(
        buildingKind: MapBuildingKind.cookingKitchen,
        title: 'Dapur Cilik',
        subtitle: 'Masak nasi goreng, pizza, jus & mie baso',
        badgeLabel: 'Buka Dapur Cilik',
        accentColor: palette.terracottaSecondary,
        shadowColor: palette.coralShadow,
        onTap: _openCookingKitchen,
      ),
      _MapLandmarkCard(
        buildingKind: MapBuildingKind.smartHome,
        title: 'Rumah Pintar',
        subtitle: 'Cara menyalakan lampu, TV, kipas & AC',
        badgeLabel: 'Buka Rumah Pintar',
        accentColor: palette.mangoAccent,
        shadowColor: palette.mangoShadow,
        onTap: _openHomeAppliances,
      ),
      _MapLandmarkCard(
        buildingKind: MapBuildingKind.codingLab,
        title: 'Lab Koding Cilik',
        subtitle: 'Jalan panah, kalau-maka & cari bug',
        badgeLabel: 'Buka Lab Koding',
        accentColor: palette.berryPurple,
        shadowColor: palette.berryShadow,
        onTap: _openCodingLab,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Welcome Tarsius quick-play banner right at the entrance of the map
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                palette.junglePrimary,
                Color.alphaBlend(
                  palette.oceanBlue.withValues(alpha: 0.25),
                  palette.junglePrimary,
                ),
              ],
            ),
            borderRadius: BorderRadius.circular(AppTheme.cardRadius),
            border: Border.all(color: palette.jungleShadow, width: 2.4),
            boxShadow: [
              BoxShadow(
                color: palette.jungleShadow,
                offset: const Offset(0, 6),
                blurRadius: 0,
              ),
            ],
          ),
          child: Wrap(
            spacing: 16,
            runSpacing: 14,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.22),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: TarsiusMascot(
                      size: 64,
                      mood: TarsiusMood.happy,
                      onTap: () {
                        widget.controller.speech.playClip(
                          'sfx_welcome',
                          'Halo teman kecil! Aku Tarsius. Ayo bermain membaca bersama!',
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Flexible(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 380),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Halo ${profile.name}! Mau main di gedung mana?',
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(
                                  color: Colors.white,
                                ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Ketuk gedung di peta kepulauan, atau lanjutkan ${nextLesson.orderLabel}: ${nextLesson.title}.',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              StoryActionButton(
                label: nextLesson.ctaLabel,
                icon: Icons.play_arrow_rounded,
                variant: StoryButtonVariant.accent,
                onPressed: () => _openLesson(nextLesson),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),

        // Scenic Map Canvas containing the 6 Illustrated Buildings + Winding Trail!
        Container(
          padding: EdgeInsets.all(maxWidth < 640 ? 14 : 24),
          decoration: BoxDecoration(
            color: isDark
                ? const Color(0xFF163244).withValues(alpha: 0.72)
                : const Color(0xFFE0F7FF).withValues(alpha: 0.78),
            borderRadius: BorderRadius.circular(32),
            border: Border.all(
              color: palette.oceanBlue.withValues(alpha: 0.45),
              width: 3,
            ),
          ),
          child: Stack(
            children: [
              Positioned.fill(
                child: RepaintBoundary(
                  child: IgnorePointer(
                    child: CustomPaint(
                      isComplex: true,
                      painter: MapAdventurePathPainter(isDark: isDark),
                    ),
                  ),
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const LeafTrailDivider(
                    label: 'Peta Kepulauan & Gedung Bermain',
                  ),
                  const SizedBox(height: 18),
                  LayoutBuilder(
                    builder: (context, inner) {
                      const gap = 18.0;
                      final itemWidth =
                          (inner.maxWidth - gap * (columns - 1)) / columns;
                      return Wrap(
                        spacing: gap,
                        runSpacing: gap,
                        children: [
                          for (final card in landmarks)
                            SizedBox(width: itemWidth, child: card),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),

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
      decoration: BoxDecoration(
        color: palette.elevatedSurface,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        border: Border.all(
          color: palette.oceanBlue.withValues(alpha: 0.5),
          width: 2.2,
        ),
        boxShadow: [
          BoxShadow(
            color: palette.oceanBlue.withValues(alpha: 0.25),
            offset: const Offset(0, 5),
            blurRadius: 0,
          ),
        ],
      ),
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
              'Perahu latihan ulang masih kosong. Jika anak sempat ragu saat bermain di rumah pulau, bunyinya otomatis berkumpul di sini.',
              style: Theme.of(context).textTheme.bodyMedium,
            )
          else ...[
            Text(
              'Ada ${reviewItems.length} bunyi seru yang siap diulang santai bersama Tarsius:',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: palette.inkPrimary,
                  ),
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

class _MapLandmarkCard extends StatefulWidget {
  const _MapLandmarkCard({
    required this.buildingKind,
    required this.title,
    required this.subtitle,
    required this.badgeLabel,
    required this.accentColor,
    required this.shadowColor,
    required this.onTap,
  });

  final MapBuildingKind buildingKind;
  final String title;
  final String subtitle;
  final String badgeLabel;
  final Color accentColor;
  final Color shadowColor;
  final VoidCallback onTap;

  @override
  State<_MapLandmarkCard> createState() => _MapLandmarkCardState();
}

class _MapLandmarkCardState extends State<_MapLandmarkCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Semantics(
      button: true,
      label: '${widget.title}: ${widget.subtitle}',
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: GestureDetector(
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 120),
            transform: Matrix4.translationValues(0, _hovered ? -4 : 0, 0),
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
            decoration: BoxDecoration(
              color: palette.elevatedSurface,
              borderRadius: BorderRadius.circular(26),
              border: Border.all(
                color: _hovered ? widget.accentColor : palette.controlBorder,
                width: 2.6,
              ),
              boxShadow: [
                BoxShadow(
                  color: _hovered ? widget.shadowColor : palette.controlBorder,
                  offset: const Offset(0, 6),
                  blurRadius: 0,
                ),
              ],
            ),
            child: Column(
              children: [
                MapBuildingArt(kind: widget.buildingKind, size: 100),
                const SizedBox(height: 10),
                Text(
                  widget.title,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 4),
                Text(
                  widget.subtitle,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: widget.accentColor,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: widget.shadowColor,
                        offset: const Offset(0, 3.5),
                        blurRadius: 0,
                      ),
                    ],
                  ),
                  child: Text(
                    widget.badgeLabel,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                    ),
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
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 52),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          decoration: BoxDecoration(
            color: isActive ? palette.junglePrimary : palette.warmSurface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isActive ? palette.jungleShadow : palette.controlBorder,
              width: 2,
            ),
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
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color:
                      isActive ? palette.onJunglePrimary : palette.inkPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
