import 'package:flutter/material.dart';

import '../models/coloring_pages.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/coloring_canvas.dart';
import '../widgets/story_controls.dart';
import '../widgets/tarsius_mascot.dart';

/// Hasil warna per halaman disimpan selama aplikasi terbuka, jadi anak bisa
/// keluar-masuk sanggar tanpa kehilangan gambarnya.
final Map<String, Map<String, Color>> _sessionArtwork = {};

class _FillStep {
  const _FillStep(this.pageId, this.regionId, this.previous);

  final String pageId;
  final String regionId;
  final Color? previous;
}

class ColoringStudioScreen extends StatefulWidget {
  const ColoringStudioScreen({
    super.key,
    required this.controller,
  });

  final AppController controller;

  @override
  State<ColoringStudioScreen> createState() => _ColoringStudioScreenState();
}

class _ColoringStudioScreenState extends State<ColoringStudioScreen> {
  ColoringCategory _category = ColoringCategory.scenery;
  late ColoringPage _page =
      ColoringCatalog.byCategory(ColoringCategory.scenery).first;
  CrayonColor _crayon = Crayons.merah;
  bool _eraser = false;
  final List<_FillStep> _history = <_FillStep>[];
  String _feedback =
      'Pilih krayon, lalu ketuk bagian gambar yang ingin diwarnai.';
  TarsiusMood _mood = TarsiusMood.happy;

  Map<String, Color> get _fills => _sessionArtwork[_page.id] ?? const {};

  bool _isComplete(Map<String, Color> fills) =>
      _page.regions.every((r) => fills.containsKey(r.id));

  void _selectCategory(ColoringCategory category) {
    if (category == _category) return;
    _selectPage(ColoringCatalog.byCategory(category).first);
    setState(() => _category = category);
  }

  void _selectPage(ColoringPage page) {
    setState(() {
      _page = page;
      _history.clear();
      _mood = TarsiusMood.speaking;
      _feedback = page.prompt;
    });
    if (page.audioKey != null) {
      widget.controller.speech.playBus(page.audioKey!, page.prompt);
    } else {
      widget.controller.speech.speak(page.prompt);
    }
  }

  void _selectCrayon(CrayonColor crayon) {
    setState(() {
      _crayon = crayon;
      _eraser = false;
      _mood = TarsiusMood.calm;
      _feedback = 'Krayon ${crayon.name.toLowerCase()} siap! Ketuk gambarnya.';
    });
    final slug = crayon.name.toLowerCase().replaceAll(RegExp(r'[^a-z]+'), '_');
    widget.controller.speech.playGameAudio('crayon_$slug', crayon.name);
  }

  void _onRegionTap(ColoringRegion region) {
    final before = _fills;
    final previous = before[region.id];
    final next = _eraser ? null : _crayon.color;
    if (previous == next) return;

    final wasComplete = _isComplete(before);
    final updated = Map<String, Color>.of(before);
    if (next == null) {
      updated.remove(region.id);
    } else {
      updated[region.id] = next;
    }
    final nowComplete = _isComplete(updated);

    setState(() {
      _sessionArtwork[_page.id] = updated;
      _history.add(_FillStep(_page.id, region.id, previous));
      if (!wasComplete && nowComplete) {
        _mood = TarsiusMood.happy;
        _feedback =
            'Hore! Gambar ${_page.title} sudah penuh warna! Kamu hebat sekali!';
      } else if (_eraser) {
        _mood = TarsiusMood.calm;
        _feedback = '${region.label} dihapus, boleh diwarnai lagi.';
      } else {
        _mood = TarsiusMood.happy;
        _feedback =
            '${region.label} jadi warna ${_crayon.name.toLowerCase()}!';
      }
    });

    if (!wasComplete && nowComplete) {
      widget.controller.speech.playClip(
        'sfx_lesson_done',
        'Hore! Gambarmu sudah penuh warna! Kamu hebat sekali!',
      );
    }
  }

  void _undo() {
    final step = _history.isEmpty ? null : _history.removeLast();
    if (step == null) return;
    final updated = Map<String, Color>.of(_sessionArtwork[step.pageId] ?? {});
    if (step.previous == null) {
      updated.remove(step.regionId);
    } else {
      updated[step.regionId] = step.previous!;
    }
    setState(() {
      _sessionArtwork[step.pageId] = updated;
      _mood = TarsiusMood.calm;
      _feedback = 'Satu langkah dibatalkan.';
    });
  }

  Future<void> _resetPage() async {
    if (_fills.isEmpty) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus semua warna?'),
        content: Text(
          'Gambar ${_page.title} akan kembali putih bersih seperti baru.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Tidak'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Ya, Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() {
      _sessionArtwork.remove(_page.id);
      _history.clear();
      _mood = TarsiusMood.calm;
      _feedback = 'Kertas bersih lagi! Ayo mulai mewarnai.';
    });
  }

  Map<String, Color> _exampleFills(ColoringPage page) => {
        for (final r in page.regions) r.id: r.suggested.color,
      };

  @override
  Widget build(BuildContext context) {
    final filled =
        _page.regions.where((r) => _fills.containsKey(r.id)).length;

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
          title: const Text('Sanggar Mewarnai'),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: StatusTag(
                label: '$filled/${_page.regions.length} Bagian',
                icon: Icons.palette_rounded,
                emphasized: filled == _page.regions.length,
              ),
            ),
          ],
        ),
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 860;
              final pad = constraints.maxWidth >= 640 ? 28.0 : 16.0;
              return SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(pad, 8, pad, 36),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1100),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildCategorySwitcher(),
                        const SizedBox(height: 16),
                        _buildPagePicker(),
                        const SizedBox(height: 18),
                        _buildStudioCard(context, isWide),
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

  Widget _buildCategorySwitcher() {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      alignment: WrapAlignment.center,
      children: [
        StoryActionButton(
          label: 'Pemandangan',
          icon: Icons.landscape_rounded,
          variant: _category == ColoringCategory.scenery
              ? StoryButtonVariant.jungle
              : StoryButtonVariant.secondary,
          onPressed: () => _selectCategory(ColoringCategory.scenery),
        ),
        StoryActionButton(
          label: 'Karakter',
          icon: Icons.pets_rounded,
          variant: _category == ColoringCategory.character
              ? StoryButtonVariant.coral
              : StoryButtonVariant.secondary,
          onPressed: () => _selectCategory(ColoringCategory.character),
        ),
        StoryActionButton(
          label: 'Bus Tayo',
          icon: Icons.directions_bus_rounded,
          variant: _category == ColoringCategory.bus
              ? StoryButtonVariant.ocean
              : StoryButtonVariant.secondary,
          onPressed: () => _selectCategory(ColoringCategory.bus),
        ),
      ],
    );
  }

  Widget _buildPagePicker() {
    final pages = ColoringCatalog.byCategory(_category);
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      alignment: WrapAlignment.center,
      children: [
        for (final page in pages)
          _PageThumbnail(
            page: page,
            fills: _sessionArtwork[page.id] ?? const {},
            selected: page.id == _page.id,
            onTap: () => _selectPage(page),
          ),
      ],
    );
  }

  Widget _buildStudioCard(BuildContext context, bool isWide) {
    final palette = context.palette;
    final canvas = Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: palette.controlBorder, width: 2.4),
      ),
      clipBehavior: Clip.antiAlias,
      child: Semantics(
        label: 'Kanvas mewarnai ${_page.title}. Ketuk bagian gambar untuk '
            'memberi warna.',
        child: ColoringCanvas(
          key: const ValueKey('coloring-canvas'),
          page: _page,
          fills: _fills,
          onRegionTap: _onRegionTap,
        ),
      ),
    );

    final tools = _buildToolPanel(context, palette);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: palette.elevatedSurface,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        border: Border.all(color: palette.controlBorder, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              TarsiusMascot(size: 56, mood: _mood),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _page.title,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 2),
                    Semantics(
                      liveRegion: true,
                      child: Text(
                        _feedback,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (isWide)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: canvas),
                const SizedBox(width: 18),
                SizedBox(width: 300, child: tools),
              ],
            )
          else ...[
            canvas,
            const SizedBox(height: 16),
            tools,
          ],
        ],
      ),
    );
  }

  Widget _buildToolPanel(BuildContext context, AppPalette palette) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Pilih Krayon', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final crayon in Crayons.all)
              _CrayonSwatch(
                crayon: crayon,
                selected: !_eraser && crayon == _crayon,
                onTap: () => _selectCrayon(crayon),
              ),
          ],
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            StoryActionButton(
              label: 'Kuas',
              icon: Icons.brush_rounded,
              variant: _eraser
                  ? StoryButtonVariant.secondary
                  : StoryButtonVariant.jungle,
              onPressed: () => setState(() {
                _eraser = false;
                _feedback = 'Kuas siap! Ketuk bagian gambar.';
              }),
            ),
            StoryActionButton(
              label: 'Penghapus',
              icon: Icons.cleaning_services_rounded,
              variant: _eraser
                  ? StoryButtonVariant.coral
                  : StoryButtonVariant.secondary,
              onPressed: () => setState(() {
                _eraser = true;
                _feedback = 'Ketuk bagian yang warnanya mau dihapus.';
              }),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            StoryActionButton(
              label: 'Urungkan',
              icon: Icons.undo_rounded,
              onPressed: _history.isEmpty ? null : _undo,
            ),
            StoryActionButton(
              label: 'Ulang',
              icon: Icons.refresh_rounded,
              onPressed: _fills.isEmpty ? null : _resetPage,
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          'Contoh Warna',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 6),
        Container(
          key: const ValueKey('coloring-example-preview'),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: palette.controlBorder, width: 2),
          ),
          clipBehavior: Clip.antiAlias,
          child: ExcludeSemantics(
            child: Opacity(
              opacity: 0.92,
              child: ColoringCanvas(
                page: _page,
                fills: _exampleFills(_page),
                lineWidth: 3,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _PageThumbnail extends StatelessWidget {
  const _PageThumbnail({
    required this.page,
    required this.fills,
    required this.selected,
    required this.onTap,
  });

  final ColoringPage page;
  final Map<String, Color> fills;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Semantics(
      button: true,
      selected: selected,
      label: 'Gambar ${page.title}',
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 120),
            width: 160,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: palette.elevatedSurface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: selected ? palette.junglePrimary : palette.controlBorder,
                width: selected ? 3.2 : 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: selected ? palette.jungleShadow : palette.controlBorder,
                  offset: const Offset(0, 4),
                  blurRadius: 0,
                ),
              ],
            ),
            child: ExcludeSemantics(
              child: Column(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: ColoringCanvas(
                      page: page,
                      fills: fills,
                      lineWidth: 4,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    page.title,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: palette.inkPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CrayonSwatch extends StatelessWidget {
  const _CrayonSwatch({
    required this.crayon,
    required this.selected,
    required this.onTap,
  });

  final CrayonColor crayon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isLight = crayon.color.computeLuminance() > 0.45;
    return Semantics(
      button: true,
      selected: selected,
      label: 'Krayon ${crayon.name}',
      child: Tooltip(
        message: crayon.name,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            onTap: onTap,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 100),
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: crayon.color,
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? palette.mangoShadow : palette.controlBorder,
                  width: selected ? 4 : 2,
                ),
                boxShadow: selected
                    ? [
                        BoxShadow(
                          color: palette.mangoAccent,
                          spreadRadius: 3,
                          blurRadius: 0,
                        ),
                      ]
                    : null,
              ),
              child: selected
                  ? Icon(
                      Icons.check_rounded,
                      size: 26,
                      color: isLight ? const Color(0xFF261F18) : Colors.white,
                    )
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}
