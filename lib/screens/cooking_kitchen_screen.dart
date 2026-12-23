import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/story_controls.dart';
import '../widgets/tarsius_mascot.dart';

enum _DishKind { nasiGoreng, pizza, jusBuah, mieBasoSohun }

enum _CookingStage { picking, cooking, served }

class _IngredientSpec {
  const _IngredientSpec({
    required this.id,
    required this.name,
    required this.color,
  });

  final String id;
  final String name;
  final Color color;
  String get assetKey => id == 'sosis_pizza' ? 'ing_sosis' : 'ing_$id';
  String get imageAsset => 'assets/images/cooking/3d/$assetKey.webp';
}

class _DishSpec {
  const _DishSpec({
    required this.kind,
    required this.title,
    required this.shortLabel,
    required this.actionLabel,
    required this.cookingVerb,
    required this.accentColor,
    required this.dishImageAsset,
    required this.ingredients,
  });

  final _DishKind kind;
  final String title;
  final String shortLabel;
  final String actionLabel;
  final String cookingVerb;
  final Color accentColor;
  final String dishImageAsset;
  final List<_IngredientSpec> ingredients;
}

const List<_DishSpec> _kDishes = [
  _DishSpec(
    kind: _DishKind.nasiGoreng,
    title: 'Nasi Goreng Ceria',
    shortLabel: 'Nasi Goreng',
    actionLabel: 'Aduk-Aduk!',
    cookingVerb: 'mengaduk nasi goreng di wajan',
    accentColor: Color(0xFFFF8A4C),
    dishImageAsset: 'assets/images/cooking/3d/dish_nasi_goreng.webp',
    ingredients: [
      _IngredientSpec(id: 'nasi', name: 'Nasi', color: Color(0xFFFFF8E7)),
      _IngredientSpec(id: 'telur', name: 'Telur', color: Color(0xFFFFC226)),
      _IngredientSpec(id: 'wortel', name: 'Wortel', color: Color(0xFFFF7A2F)),
      _IngredientSpec(id: 'kecap', name: 'Kecap', color: Color(0xFF5C3317)),
      _IngredientSpec(id: 'sosis', name: 'Sosis', color: Color(0xFFE55353)),
      _IngredientSpec(
        id: 'daun_bawang',
        name: 'Daun Bawang',
        color: Color(0xFF24B47E),
      ),
    ],
  ),
  _DishSpec(
    kind: _DishKind.pizza,
    title: 'Pizza / Roti Isi',
    shortLabel: 'Pizza',
    actionLabel: 'Panggang di Oven!',
    cookingVerb: 'memanggang pizza di oven',
    accentColor: Color(0xFFFF5A5F),
    dishImageAsset: 'assets/images/cooking/3d/dish_pizza.webp',
    ingredients: [
      _IngredientSpec(id: 'saus', name: 'Saus Tomat', color: Color(0xFFE53935)),
      _IngredientSpec(id: 'keju', name: 'Keju', color: Color(0xFFFFD43B)),
      _IngredientSpec(id: 'tomat', name: 'Tomat', color: Color(0xFFFF4D4F)),
      _IngredientSpec(id: 'jamur', name: 'Jamur', color: Color(0xFFC8A98E)),
      _IngredientSpec(
        id: 'sosis_pizza',
        name: 'Sosis',
        color: Color(0xFFD94848),
      ),
      _IngredientSpec(
        id: 'selada',
        name: 'Sayur Hijau',
        color: Color(0xFF24B47E),
      ),
    ],
  ),
  _DishSpec(
    kind: _DishKind.jusBuah,
    title: 'Jus Buah Segar',
    shortLabel: 'Jus Buah',
    actionLabel: 'Nyalakan Blender!',
    cookingVerb: 'memblender jus buah segar',
    accentColor: Color(0xFF24B47E),
    dishImageAsset: 'assets/images/cooking/3d/dish_jus_buah.webp',
    ingredients: [
      _IngredientSpec(id: 'mangga', name: 'Mangga', color: Color(0xFFFFB703)),
      _IngredientSpec(
        id: 'stroberi',
        name: 'Stroberi',
        color: Color(0xFFFF4D6D),
      ),
      _IngredientSpec(id: 'pisang', name: 'Pisang', color: Color(0xFFFFE066)),
      _IngredientSpec(
        id: 'semangka',
        name: 'Semangka',
        color: Color(0xFFEF476F),
      ),
      _IngredientSpec(id: 'susu', name: 'Susu', color: Color(0xFFFFFBF0)),
      _IngredientSpec(id: 'es_batu', name: 'Es Batu', color: Color(0xFF90E0EF)),
    ],
  ),
  _DishSpec(
    kind: _DishKind.mieBasoSohun,
    title: 'Mie Baso Sohun',
    shortLabel: 'Mie Baso',
    actionLabel: 'Rebus & Aduk!',
    cookingVerb: 'memasak mie baso sohun hangat',
    accentColor: Color(0xFF2EA3F2),
    dishImageAsset: 'assets/images/cooking/3d/dish_mie_baso_sohun.webp',
    ingredients: [
      _IngredientSpec(id: 'mie', name: 'Mie Kuning', color: Color(0xFFFFC93C)),
      _IngredientSpec(id: 'sohun', name: 'Sohun', color: Color(0xFFF1F5F9)),
      _IngredientSpec(id: 'bakso', name: 'Bakso', color: Color(0xFF9C7A65)),
      _IngredientSpec(id: 'sawi', name: 'Sawi Hijau', color: Color(0xFF24B47E)),
      _IngredientSpec(id: 'kuah', name: 'Kuah Kaldu', color: Color(0xFFF6D58E)),
      _IngredientSpec(
        id: 'kecap_mie',
        name: 'Kecap & Saus',
        color: Color(0xFF7B3F00),
      ),
    ],
  ),
];

class CookingKitchenScreen extends StatefulWidget {
  const CookingKitchenScreen({super.key, required this.controller});

  final AppController controller;

  @override
  State<CookingKitchenScreen> createState() => _CookingKitchenScreenState();
}

class _CookingKitchenScreenState extends State<CookingKitchenScreen>
    with TickerProviderStateMixin {
  static const int _maxCookSteps = 4;

  late final AnimationController _dropController;
  late final AnimationController _cookController;
  late final AnimationController _serveController;

  int _dishIndex = 0;
  _CookingStage _stage = _CookingStage.picking;
  List<String> _addedIngredients = const [];
  final _sprites = <String, Widget>{};
  int _cookSteps = 0;
  int _dishesServed = 0;
  bool _tasted = false;
  TarsiusMood _mood = TarsiusMood.happy;
  String _feedback =
      'Ayo masak bebas! Ketuk bahan kesukaanmu untuk masuk ke wajan.';

  _DishSpec get _dish => _kDishes[_dishIndex];

  @override
  void initState() {
    super.initState();
    _dropController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 460),
    );
    _cookController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 720),
    );
    _serveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
  }

  @override
  void dispose() {
    _dropController.dispose();
    _cookController.dispose();
    _serveController.dispose();
    super.dispose();
  }

  String get _dishAudioKey => switch (_dish.kind) {
    _DishKind.nasiGoreng => 'cook_nasi_goreng',
    _DishKind.pizza => 'cook_pizza',
    _DishKind.jusBuah => 'cook_jus_buah',
    _DishKind.mieBasoSohun => 'cook_mie_baso',
  };

  void _selectDish(int index) {
    if (index == _dishIndex && _stage == _CookingStage.picking) return;
    _dropController.reset();
    _cookController.reset();
    _serveController.reset();
    setState(() {
      _dishIndex = index;
      _stage = _CookingStage.picking;
      _addedIngredients = const [];
      _sprites.clear();
      _cookSteps = 0;
      _tasted = false;
      _mood = TarsiusMood.speaking;
      _feedback =
          'Ayo buat ${_dish.title}! Pilih bahan apa saja yang kamu suka.';
    });
    widget.controller.speech.playGameAudio(
      _dishAudioKey,
      'Ayo masak ${_dish.title}!',
    );
  }

  void _addIngredient(_IngredientSpec ing) {
    if (_stage == _CookingStage.served) return;
    setState(() {
      if (_stage == _CookingStage.cooking) {
        _stage = _CookingStage.picking;
      }
      _addedIngredients = [..._addedIngredients, ing.id];
      _sprites.putIfAbsent(
        ing.id,
        () => IgnorePointer(
          child: Image.asset(
            ing.imageAsset,
            fit: BoxFit.contain,
            excludeFromSemantics: true,
          ),
        ),
      );
      _mood = TarsiusMood.happy;
      _feedback =
          '${ing.name} masuk! Boleh tambah bahan lagi atau langsung ${_dish.actionLabel.toLowerCase()}';
    });
    if (!context.reduceMotion) _dropController.forward(from: 0);
    widget.controller.speech.playGameAudio(ing.assetKey, ing.name);
  }

  void _cookStepTap() {
    if (_addedIngredients.isEmpty) {
      setState(() {
        _mood = TarsiusMood.calm;
        _feedback = 'Masukkan minimal 1 bahan dulu sebelum dimasak ya!';
      });
      widget.controller.speech.playGameAudio(
        'cook_pilih_dulu',
        'Pilih bahannya dulu ya!',
      );
      return;
    }

    final nextSteps = _cookSteps + 1;
    if (nextSteps < _maxCookSteps) {
      setState(() {
        _stage = _CookingStage.cooking;
        _cookSteps = nextSteps;
        _mood = TarsiusMood.speaking;
        _feedback =
            'Asyik! Terus ketuk untuk ${_dish.cookingVerb} ($nextSteps/$_maxCookSteps)...';
      });
      if (!context.reduceMotion) _cookController.forward(from: 0);
      widget.controller.speech.playGameAudio('cook_aduk', 'Aduk terus!');
    } else {
      setState(() {
        _stage = _CookingStage.served;
        _cookSteps = _maxCookSteps;
        _dishesServed++;
        widget.controller.reward('cook');
        _tasted = false;
        _mood = TarsiusMood.happy;
        _feedback =
            'Hore! ${_dish.title} buatanmu sudah matang dan siap disajikan!';
      });
      _cookController.stop();
      _dropController.stop();
      if (!context.reduceMotion) _serveController.forward(from: 0);
      widget.controller.speech.playGameAudio(
        'cook_nyamm',
        'Hore! ${_dish.title} buatanmu sudah matang! Nyamm, enak sekali!',
      );
    }
  }

  void _tasteDish() {
    setState(() {
      _tasted = true;
      _mood = TarsiusMood.happy;
      _feedback = 'Nyamm! Kata Tarsius, ${_dish.title} buatanmu enak sekali!';
    });
    if (!context.reduceMotion) _serveController.forward(from: 0);
    widget.controller.speech.playGameAudio(
      'cook_nyamm',
      'Nyamm! Enak sekali! Terima kasih koki cilik!',
    );
  }

  void _resetCurrentDish() {
    _dropController.reset();
    _cookController.reset();
    _serveController.reset();
    setState(() {
      _stage = _CookingStage.picking;
      _addedIngredients = const [];
      _sprites.clear();
      _cookSteps = 0;
      _tasted = false;
      _mood = TarsiusMood.calm;
      _feedback = 'Siap masak ${_dish.title} lagi! Pilih bahan kesukaanmu.';
    });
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
          title: const Text('Dapur Cilik', maxLines: 2),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: StatusTag(
                label: '$_dishesServed Hidangan',
                icon: Icons.restaurant_rounded,
                emphasized: _dishesServed > 0,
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
                    constraints: const BoxConstraints(maxWidth: 1100),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(24),
                          child: ColoredBox(
                            color: palette.elevatedSurface,
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    for (int i = 0; i < 14; i++)
                                      Expanded(
                                        child: Container(
                                          height: 18,
                                          decoration: BoxDecoration(
                                            color: i.isEven
                                                ? _dish.accentColor
                                                : const Color(0xffffe5ad),
                                            borderRadius:
                                                const BorderRadius.vertical(
                                                  bottom: Radius.circular(12),
                                                ),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Menu hari ini',
                                  style: Theme.of(context).textTheme.titleLarge,
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(8),
                                  child: LayoutBuilder(
                                    builder: (context, box) {
                                      final columns =
                                          box.maxWidth < 270 ||
                                              MediaQuery.textScalerOf(
                                                    context,
                                                  ).scale(14) >
                                                  18
                                          ? 2
                                          : 4;
                                      return Wrap(
                                        spacing: 6,
                                        runSpacing: 6,
                                        children: [
                                          for (
                                            int i = 0;
                                            i < _kDishes.length;
                                            i++
                                          )
                                            SizedBox(
                                              width:
                                                  (box.maxWidth -
                                                      (columns - 1) * 6) /
                                                  columns,
                                              child: Semantics(
                                                selected: i == _dishIndex,
                                                button: true,
                                                child: InkWell(
                                                  onTap: () => _selectDish(i),
                                                  child: AnimatedContainer(
                                                    duration:
                                                        context.reduceMotion
                                                        ? Duration.zero
                                                        : const Duration(
                                                            milliseconds: 180,
                                                          ),
                                                    padding:
                                                        const EdgeInsets.symmetric(
                                                          vertical: 6,
                                                          horizontal: 2,
                                                        ),
                                                    decoration: BoxDecoration(
                                                      color: i == _dishIndex
                                                          ? _dish.accentColor
                                                                .withValues(
                                                                  alpha: .20,
                                                                )
                                                          : palette.warmSurface,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            18,
                                                          ),
                                                      border: Border.all(
                                                        width: 2,
                                                        color: i == _dishIndex
                                                            ? _dish.accentColor
                                                            : Colors
                                                                  .transparent,
                                                      ),
                                                    ),
                                                    child: Column(
                                                      children: [
                                                        Image.asset(
                                                          _kDishes[i]
                                                              .dishImageAsset,
                                                          height: isWide
                                                              ? 78
                                                              : 50,
                                                          fit: BoxFit.contain,
                                                        ),
                                                        SizedBox(
                                                          height:
                                                              MediaQuery.textScalerOf(
                                                                context,
                                                              ).scale(36),
                                                          child: Center(
                                                            child: Text(
                                                              _kDishes[i]
                                                                  .shortLabel,
                                                              textAlign:
                                                                  TextAlign
                                                                      .center,
                                                              style: const TextStyle(
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w900,
                                                                fontSize: 13,
                                                                height: 1.1,
                                                              ),
                                                            ),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                        ],
                                      );
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        // Main Kitchen Card
                        Container(
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: palette.elevatedSurface,
                            borderRadius: BorderRadius.circular(
                              AppTheme.cardRadius,
                            ),
                            border: Border.all(
                              color: _dish.accentColor.withValues(alpha: 0.7),
                              width: 2.4,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // Tarsius Chef Guide
                              Row(
                                children: [
                                  TarsiusMascot(
                                    size: 58,
                                    mood: _mood,
                                    onTap: () => widget.controller.speech.speak(
                                      _feedback,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          _dish.title,
                                          style: Theme.of(
                                            context,
                                          ).textTheme.titleLarge,
                                        ),
                                        const SizedBox(height: 2),
                                        Semantics(
                                          liveRegion: true,
                                          child: Text(
                                            _feedback,
                                            style: Theme.of(
                                              context,
                                            ).textTheme.bodyMedium,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),

                              Wrap(
                                alignment: WrapAlignment.center,
                                spacing: 8,
                                runSpacing: 6,
                                children: [
                                  for (final (idx, label) in [
                                    'Bahan',
                                    'Masak',
                                    'Sajikan',
                                  ].indexed)
                                    StatusTag(
                                      label: label,
                                      icon: idx == 0
                                          ? Icons.shopping_basket_rounded
                                          : idx == 1
                                          ? Icons.soup_kitchen_rounded
                                          : Icons.dinner_dining_rounded,
                                      emphasized: _stage.index == idx,
                                    ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              if (isWide)
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      flex: 6,
                                      child: _buildCookingStage(palette),
                                    ),
                                    const SizedBox(width: 18),
                                    Expanded(
                                      flex: 5,
                                      child: _buildIngredientShelf(palette),
                                    ),
                                  ],
                                )
                              else ...[
                                _buildCookingStage(palette),
                                const SizedBox(height: 16),
                                _buildIngredientShelf(palette),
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

  Widget _buildCookingStage(AppPalette palette) {
    final progress = _cookSteps / _maxCookSteps;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Visual Cooking Station (Wok / Oven Pizza / Blender / Noodle Bowl)
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFFFFFBF2),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: palette.controlBorder, width: 2.2),
          ),
          clipBehavior: Clip.antiAlias,
          child: AspectRatio(
            aspectRatio: 4 / 3,
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (_stage != _CookingStage.served)
                  const RepaintBoundary(
                    child: CustomPaint(painter: _KitchenWall()),
                  ),
                RepaintBoundary(
                  child: AnimatedBuilder(
                    animation: _stage == _CookingStage.served
                        ? _serveController
                        : Listenable.merge([_dropController, _cookController]),
                    child: _stage != _CookingStage.served
                        ? null
                        : DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: RadialGradient(
                                colors: [
                                  palette.elevatedSurface,
                                  Color.alphaBlend(
                                    _dish.accentColor.withValues(alpha: 0.22),
                                    palette.warmSurface,
                                  ),
                                ],
                                radius: 0.76,
                              ),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(
                                16,
                                54,
                                16,
                                14,
                              ),
                              child: Image.asset(
                                _dish.dishImageAsset,
                                semanticLabel: _dish.title,
                                fit: BoxFit.contain,
                              ),
                            ),
                          ),
                    builder: (context, child) {
                      final reduce = context.reduceMotion;
                      final dropT = reduce ? 1.0 : _dropController.value;
                      final cookT = reduce ? 0.0 : _cookController.value;
                      final serveT = reduce ? 0.0 : _serveController.value;
                      final isServed = _stage == _CookingStage.served;

                      if (isServed) {
                        final popScale = serveT > 0 && serveT < 1
                            ? 1.0 + math.sin(serveT * math.pi) * 0.06
                            : 1.0;
                        return Stack(
                          fit: StackFit.expand,
                          children: [
                            Transform.scale(scale: popScale, child: child),
                            if (serveT > 0 && serveT < 1)
                              IgnorePointer(
                                child: CustomPaint(
                                  painter: _ServeSparklePainter(t: serveT),
                                ),
                              ),
                          ],
                        );
                      }

                      return LayoutBuilder(
                        builder: (context, box) {
                          final w = box.maxWidth;
                          final h = box.maxHeight;
                          final cookWave = cookT > 0 && cookT < 1
                              ? math.sin(cookT * math.pi)
                              : 0.0;
                          return Stack(
                            fit: StackFit.expand,
                            children: [
                              CustomPaint(
                                key: const ValueKey('cooking-station-canvas'),
                                isComplex: true,
                                painter: _CookingStationPainter(
                                  dish: _dish,
                                  addedIds: _addedIngredients,
                                  cookStep: _cookSteps,
                                  maxSteps: _maxCookSteps,
                                  isServed: false,
                                  dropT: dropT,
                                  cookT: cookT,
                                  serveT: serveT,
                                ),
                              ),
                              ..._buildIngredientSprites(
                                w: w,
                                h: h,
                                dropT: dropT,
                                cookT: cookT,
                                cookWave: cookWave,
                              ),
                            ],
                          );
                        },
                      );
                    },
                  ),
                ),
                if (_stage == _CookingStage.served)
                  Positioned(
                    top: 12,
                    right: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFC226),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: const Color(0xFF8D5524),
                          width: 2,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.star_rounded,
                            size: 18,
                            color: Color(0xFF5A3700),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _tasted ? 'Nyamm! Habis!' : 'Siap Disajikan!',
                            style: const TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 13,
                              color: Color(0xFF5A3700),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Cooking Progress Bar
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 14,
            backgroundColor: palette.controlBorder.withValues(alpha: 0.35),
            valueColor: AlwaysStoppedAnimation<Color>(
              _stage == _CookingStage.served
                  ? const Color(0xFF24B47E)
                  : _dish.accentColor,
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Main Action Controls
        if (_stage == _CookingStage.served)
          Wrap(
            spacing: 10,
            runSpacing: 10,
            alignment: WrapAlignment.center,
            children: [
              StoryActionButton(
                label: _tasted ? 'Enak Sekali!' : 'Cicipi Bersama Tarsius!',
                icon: Icons.emoji_emotions_rounded,
                variant: StoryButtonVariant.accent,
                onPressed: _tasteDish,
              ),
              StoryActionButton(
                label: 'Masak Lagi',
                icon: Icons.refresh_rounded,
                variant: StoryButtonVariant.jungle,
                onPressed: _resetCurrentDish,
              ),
            ],
          )
        else
          Wrap(
            spacing: 10,
            runSpacing: 10,
            alignment: WrapAlignment.center,
            children: [
              StoryActionButton(
                label: _cookSteps == 0
                    ? _dish.actionLabel
                    : '${_dish.actionLabel} ($_cookSteps/$_maxCookSteps)',
                icon: Icons.local_fire_department_rounded,
                variant: StoryButtonVariant.jungle,
                onPressed: _cookStepTap,
              ),
              StoryActionButton(
                label: 'Ulang',
                icon: Icons.refresh_rounded,
                variant: StoryButtonVariant.secondary,
                onPressed: _addedIngredients.isEmpty ? null : _resetCurrentDish,
              ),
            ],
          ),
      ],
    );
  }

  Widget _buildIngredientShelf(AppPalette palette) {
    final counts = <String, int>{};
    for (final id in _addedIngredients) {
      counts[id] = (counts[id] ?? 0) + 1;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Keranjang bahan · ${_addedIngredients.length}',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 10),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _dish.ingredients.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: MediaQuery.sizeOf(context).width >= 400 ? 3 : 2,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            mainAxisExtent: 100 + MediaQuery.textScalerOf(context).scale(32),
          ),
          itemBuilder: (context, index) {
            final ing = _dish.ingredients[index];
            final count = counts[ing.id] ?? 0;
            final disabled = _stage == _CookingStage.served;

            return Semantics(
              button: true,
              label: 'Tambah ${ing.name}',
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: disabled ? null : () => _addIngredient(ing),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 140),
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          palette.elevatedSurface,
                          Color.alphaBlend(
                            ing.color.withValues(
                              alpha: count > 0 ? 0.32 : 0.12,
                            ),
                            palette.warmSurface,
                          ),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: count > 0
                            ? palette.junglePrimary
                            : palette.controlBorder.withValues(alpha: 0.55),
                        width: 2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: palette.controlBorder.withValues(alpha: 0.35),
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Column(
                          children: [
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.all(5),
                                child: Image.asset(
                                  ing.imageAsset,
                                  fit: BoxFit.contain,
                                ),
                              ),
                            ),
                            SizedBox(
                              height: MediaQuery.textScalerOf(
                                context,
                              ).scale(34),
                              child: Center(
                                child: Text(
                                  ing.name,
                                  textAlign: TextAlign.center,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 14,
                                    height: 1.15,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (count > 0)
                          Positioned(
                            top: 0,
                            right: 0,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: palette.junglePrimary,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 3,
                                ),
                                child: Text(
                                  '×$count',
                                  style: TextStyle(
                                    color: palette.onJunglePrimary,
                                    fontWeight: FontWeight.w900,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  List<Widget> _buildIngredientSprites({
    required double w,
    required double h,
    required double dropT,
    required double cookT,
    required double cookWave,
  }) {
    final sprites = <Widget>[];
    final spriteSize = (w * 0.135).clamp(36.0, 62.0);
    final centerX = w * 0.50;
    final centerY = _dish.kind == _DishKind.mieBasoSohun ? h * 0.50 : h * 0.55;

    for (var i = 0; i < _addedIngredients.length; i++) {
      final id = _addedIngredients[i];
      final isLatest = i == _addedIngredients.length - 1;
      final dropY = (isLatest && dropT > 0 && dropT < 1)
          ? -(1.0 - Curves.bounceOut.transform(dropT)) * h * 0.36
          : 0.0;

      final angle = i * 1.45 + _cookSteps * 0.65 + cookT * math.pi * 1.2;
      final rx = w * (0.06 + (i % 3) * 0.055);
      final ry = h * (0.03 + (i % 3) * 0.032);
      final tossY = _dish.kind == _DishKind.nasiGoreng
          ? -math.sin(cookT * math.pi) * (14.0 + (i % 3) * 6.0) * cookWave
          : math.sin(cookT * math.pi * 4 + i) * 5.0 * cookWave;

      final left = centerX + math.cos(angle) * rx - spriteSize / 2;
      final top =
          centerY + math.sin(angle) * ry + tossY + dropY - spriteSize / 2;

      sprites.add(
        Positioned(
          left: 0,
          top: 0,
          width: spriteSize,
          height: spriteSize,
          child: Transform.translate(
            offset: Offset(left, top),
            child: _sprites[id],
          ),
        ),
      );
    }
    return sprites;
  }
}

class _ServeSparklePainter extends CustomPainter {
  const _ServeSparklePainter({required this.t});
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final alpha = (1.0 - t).clamp(0.0, 1.0);
    final paint = Paint()
      ..color = const Color(0xFFFFC226).withValues(alpha: alpha);
    final cx = size.width * 0.50;
    final cy = size.height * 0.48;
    for (var i = 0; i < 10; i++) {
      final a = i * (math.pi / 5) + t * 0.8;
      final dist = size.width * (0.16 + t * 0.30);
      final p = Offset(cx + math.cos(a) * dist, cy + math.sin(a) * dist);
      canvas.drawCircle(p, 6.0 + (1 - t) * 4.5, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _ServeSparklePainter oldDelegate) =>
      oldDelegate.t != t;
}

class _CookingStationPainter extends CustomPainter {
  const _CookingStationPainter({
    required this.dish,
    required this.addedIds,
    required this.cookStep,
    required this.maxSteps,
    required this.isServed,
    required this.dropT,
    required this.cookT,
    required this.serveT,
  });

  final _DishSpec dish;
  final List<String> addedIds;
  final int cookStep;
  final int maxSteps;
  final bool isServed;
  final double dropT;
  final double cookT;
  final double serveT;

  double get _cookWave =>
      cookT > 0 && cookT < 1 ? math.sin(cookT * math.pi) : 0.0;

  Paint _stroke(double w) => Paint()
    ..color = const Color(0xFF3A2718)
    ..style = PaintingStyle.stroke
    ..strokeWidth = w
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Gentle celebratory bounce when served or tasted
    final popScale = serveT > 0 && serveT < 1
        ? 1.0 + math.sin(serveT * math.pi) * 0.055
        : 1.0;

    canvas.save();
    if (popScale != 1.0) {
      canvas.translate(w * 0.5, h * 0.54);
      canvas.scale(popScale);
      canvas.translate(-w * 0.5, -h * 0.54);
    }

    switch (dish.kind) {
      case _DishKind.nasiGoreng:
        _paintNasiGoreng(canvas, w, h);
      case _DishKind.pizza:
        _paintPizza(canvas, w, h);
      case _DishKind.jusBuah:
        _paintJusBuah(canvas, w, h);
      case _DishKind.mieBasoSohun:
        _paintMieBasoSohun(canvas, w, h);
    }
    canvas.restore();

    // Animated warm steam wisps while cooking or freshly served (except cold juice)
    if (dish.kind != _DishKind.jusBuah && (cookStep > 0 || isServed)) {
      _drawSteam(canvas, w, h);
    }

    // Celebratory golden star burst when served or tasted!
    if (serveT > 0 && serveT < 1) {
      _drawCelebrationStars(canvas, w, h, serveT);
    }
  }

  /// Vertical drop offset (starts above and bounces softly into place) for the latest ingredient.
  double _dropOffsetFor(int index, double h) {
    if (index != addedIds.length - 1 || dropT >= 1.0 || dropT <= 0.0) {
      return 0.0;
    }
    final eased = Curves.bounceOut.transform(dropT);
    return -(1.0 - eased) * h * 0.34;
  }

  void _paintNasiGoreng(Canvas canvas, double w, double h) {
    final s = _stroke(3.0);
    // Wok gently shakes & hops while stirring!
    final shakeX = math.sin(cookT * math.pi * 4) * 7.0 * _cookWave;
    final shakeY = -_cookWave * 6.0;
    final center = Offset(w * 0.50 + shakeX, h * 0.56 + shakeY);

    // Wok handle
    canvas.drawLine(
      Offset(center.dx + w * 0.28, center.dy - h * 0.02),
      Offset(center.dx + w * 0.43, center.dy - h * 0.12),
      _stroke(10)..color = const Color(0xFF3A2718),
    );

    // Wok / serving plate body
    final panRect = Rect.fromCenter(
      center: center,
      width: w * 0.62,
      height: h * 0.48,
    );
    canvas.drawOval(
      panRect,
      Paint()
        ..color = isServed ? const Color(0xFFFFFFFF) : const Color(0xFF475569),
    );
    canvas.drawOval(panRect, s);

    final innerRect = Rect.fromCenter(
      center: center,
      width: w * 0.52,
      height: h * 0.38,
    );
    canvas.drawOval(
      innerRect,
      Paint()
        ..color = isServed ? const Color(0xFFFFF5E1) : const Color(0xFF334155),
    );

    // Rice mound when nasi or cooked
    final hasNasi = addedIds.contains('nasi');
    final hasKecap = addedIds.contains('kecap');
    if (hasNasi || addedIds.isNotEmpty) {
      final riceColor = isServed || cookStep >= 2
          ? (hasKecap ? const Color(0xFFD98A3C) : const Color(0xFFF5B942))
          : (hasKecap ? const Color(0xFFE6B57A) : const Color(0xFFFFF6DC));
      canvas.drawOval(
        Rect.fromCenter(center: center, width: w * 0.42, height: h * 0.28),
        Paint()..color = riceColor,
      );
    }

    // Scattered ingredient pieces tossing & swirling inside the wok!
    final shift = cookStep * 0.7 + cookT * math.pi * 1.4;
    for (var i = 0; i < addedIds.length; i++) {
      final id = addedIds[i];
      final angle = i * 1.45 + shift;
      final radiusX = w * (0.06 + (i % 3) * 0.055);
      final radiusY = h * (0.04 + (i % 3) * 0.038);
      final tossY =
          -math.sin(cookT * math.pi) * (12.0 + (i % 3) * 6.0) * _cookWave;
      final dropY = _dropOffsetFor(i, h);
      final pos = Offset(
        center.dx + math.cos(angle) * radiusX,
        center.dy + math.sin(angle) * radiusY + tossY + dropY,
      );

      if (id == 'telur') {
        canvas.drawCircle(pos, 15, Paint()..color = Colors.white);
        canvas.drawCircle(pos, 15, _stroke(1.8));
        canvas.drawCircle(pos, 7, Paint()..color = const Color(0xFFFFC226));
      } else if (id == 'wortel') {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: pos, width: 14, height: 14),
            const Radius.circular(4),
          ),
          Paint()..color = const Color(0xFFFF7A2F),
        );
      } else if (id == 'sosis') {
        canvas.drawCircle(pos, 10, Paint()..color = const Color(0xFFE55353));
        canvas.drawCircle(pos, 10, _stroke(1.6));
      } else if (id == 'daun_bawang') {
        canvas.drawCircle(pos, 7, Paint()..color = const Color(0xFF24B47E));
      } else if (id == 'kecap') {
        canvas.drawCircle(pos, 6, Paint()..color = const Color(0xFF5C3317));
      }
    }

    // Animated wooden spatula sweeping across the wok while stirring!
    if (!isServed && _cookWave > 0.02) {
      final sweep = math.sin(cookT * math.pi * 2) * w * 0.14;
      final tip = Offset(center.dx + sweep, center.dy - h * 0.02);
      final handleTop = Offset(tip.dx + w * 0.14, tip.dy - h * 0.28);
      canvas.drawLine(
        tip,
        handleTop,
        _stroke(8)..color = const Color(0xFFC68B59),
      );
      canvas.drawOval(
        Rect.fromCenter(center: tip, width: 28, height: 16),
        Paint()..color = const Color(0xFFD99B66),
      );
      canvas.drawOval(
        Rect.fromCenter(center: tip, width: 28, height: 16),
        _stroke(2.0),
      );
    }
  }

  void _paintPizza(Canvas canvas, double w, double h) {
    final s = _stroke(3.0);
    final center = Offset(w * 0.50, h * 0.54);
    final r = math.min(w, h) * 0.34;

    // Pulsing warm oven glow while baking!
    if (cookStep > 0 && !isServed) {
      final pulse = 1.14 + _cookWave * 0.14;
      canvas.drawCircle(
        center,
        r * pulse,
        Paint()
          ..color = const Color(
            0xFFFF9F1C,
          ).withValues(alpha: 0.22 + _cookWave * 0.25),
      );
    }

    // Wooden pizza board
    canvas.drawCircle(
      center,
      r * 1.08,
      Paint()..color = const Color(0xFFD69F68),
    );
    canvas.drawCircle(center, r * 1.08, s);

    // Pizza crust (turns golden-brown when baked!)
    final crustColor = isServed || cookStep >= 3
        ? const Color(0xFFE5A44D)
        : const Color(0xFFF6D7A7);
    canvas.drawCircle(center, r, Paint()..color = crustColor);
    canvas.drawCircle(center, r, s);

    // Sauce base
    if (addedIds.contains('saus')) {
      canvas.drawCircle(
        center,
        r * 0.84,
        Paint()..color = const Color(0xFFE53935),
      );
    }
    // Melted cheese layer with shimmering bubbles while baking
    if (addedIds.contains('keju')) {
      canvas.drawCircle(
        center,
        r * 0.80,
        Paint()
          ..color = isServed
              ? const Color(0xFFFFC93C)
              : const Color(0xFFFFE57F),
      );
      if (_cookWave > 0.05) {
        for (var i = 0; i < 4; i++) {
          final a = i * 1.6 + cookT * 3;
          final bp = Offset(
            center.dx + math.cos(a) * r * 0.45,
            center.dy + math.sin(a) * r * 0.45,
          );
          canvas.drawCircle(
            bp,
            4 + _cookWave * 5,
            Paint()..color = Colors.white.withValues(alpha: 0.55),
          );
        }
      }
    }

    // Toppings (with drop-in bounce!)
    for (var i = 0; i < addedIds.length; i++) {
      final id = addedIds[i];
      if (id == 'saus' || id == 'keju') continue;
      final angle = i * 1.35 + cookStep * 0.15;
      final dist = r * (0.22 + (i % 3) * 0.20);
      final dropY = _dropOffsetFor(i, h);
      final pos = Offset(
        center.dx + math.cos(angle) * dist,
        center.dy + math.sin(angle) * dist + dropY,
      );
      if (id == 'tomat') {
        canvas.drawCircle(pos, 12, Paint()..color = const Color(0xFFFF4D4F));
        canvas.drawCircle(pos, 12, _stroke(1.6));
      } else if (id == 'sosis_pizza') {
        canvas.drawCircle(pos, 11, Paint()..color = const Color(0xFFC93B3B));
        canvas.drawCircle(pos, 11, _stroke(1.6));
      } else if (id == 'jamur') {
        canvas.drawArc(
          Rect.fromCenter(center: pos, width: 20, height: 18),
          math.pi,
          math.pi,
          true,
          Paint()..color = const Color(0xFFD6B99D),
        );
        canvas.drawRect(
          Rect.fromCenter(
            center: pos + const Offset(0, 4),
            width: 8,
            height: 8,
          ),
          Paint()..color = const Color(0xFFE8D5C2),
        );
      } else if (id == 'selada') {
        canvas.drawCircle(pos, 9, Paint()..color = const Color(0xFF24B47E));
      }
    }

    // Pizza slice lines once baked!
    if (isServed) {
      final slicePaint = _stroke(2.0);
      for (var i = 0; i < 4; i++) {
        final a = i * math.pi / 4;
        canvas.drawLine(
          Offset(center.dx - math.cos(a) * r, center.dy - math.sin(a) * r),
          Offset(center.dx + math.cos(a) * r, center.dy + math.sin(a) * r),
          slicePaint,
        );
      }
    }
  }

  void _paintJusBuah(Canvas canvas, double w, double h) {
    final s = _stroke(3.0);

    // Compute blended juice color from chosen fruits
    Color blendColor = const Color(0xFFFFB703);
    if (addedIds.isNotEmpty) {
      var rSum = 0.0;
      var gSum = 0.0;
      var bSum = 0.0;
      for (final id in addedIds) {
        final spec = dish.ingredients.firstWhere(
          (e) => e.id == id,
          orElse: () => dish.ingredients.first,
        );
        rSum += spec.color.r;
        gSum += spec.color.g;
        bSum += spec.color.b;
      }
      blendColor = Color.from(
        alpha: 1.0,
        red: rSum / addedIds.length,
        green: gSum / addedIds.length,
        blue: bSum / addedIds.length,
      );
    }

    if (isServed) {
      // Festive tropical juice glass with straw!
      canvas.drawLine(
        Offset(w * 0.56, h * 0.24),
        Offset(w * 0.66, h * 0.12),
        _stroke(6)..color = const Color(0xFFFF5A5F),
      );
      canvas.drawLine(
        Offset(w * 0.52, h * 0.58),
        Offset(w * 0.56, h * 0.24),
        _stroke(6)..color = const Color(0xFFFF5A5F),
      );

      final glass = Path()
        ..moveTo(w * 0.34, h * 0.28)
        ..lineTo(w * 0.66, h * 0.28)
        ..lineTo(w * 0.60, h * 0.80)
        ..lineTo(w * 0.40, h * 0.80)
        ..close();
      canvas.drawPath(
        glass,
        Paint()..color = Colors.white.withValues(alpha: 0.7),
      );

      final liquid = Path()
        ..moveTo(w * 0.36, h * 0.38)
        ..lineTo(w * 0.64, h * 0.38)
        ..lineTo(w * 0.60, h * 0.79)
        ..lineTo(w * 0.40, h * 0.79)
        ..close();
      canvas.drawPath(liquid, Paint()..color = blendColor);
      canvas.drawPath(glass, s);

      // Cute orange slice on rim
      canvas.drawCircle(
        Offset(w * 0.35, h * 0.28),
        16,
        Paint()..color = const Color(0xFFFFB703),
      );
      canvas.drawCircle(Offset(w * 0.35, h * 0.28), 16, _stroke(2.2));
      return;
    }

    // Blender vibrates rapidly while blending!
    final buzzX = math.sin(cookT * math.pi * 10) * 5.0 * _cookWave;
    canvas.save();
    canvas.translate(buzzX, 0);

    // Blender base
    final base = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.34, h * 0.66, w * 0.32, h * 0.20),
      const Radius.circular(14),
    );
    canvas.drawRRect(base, Paint()..color = const Color(0xFF24B47E));
    canvas.drawRRect(base, s);
    canvas.drawCircle(
      Offset(w * 0.50, h * 0.76),
      10,
      Paint()..color = const Color(0xFFFFC226),
    );
    canvas.drawCircle(Offset(w * 0.50, h * 0.76), 10, _stroke(2.0));

    // Blender pitcher
    final pitcher = Path()
      ..moveTo(w * 0.33, h * 0.20)
      ..lineTo(w * 0.67, h * 0.20)
      ..lineTo(w * 0.62, h * 0.66)
      ..lineTo(w * 0.38, h * 0.66)
      ..close();
    canvas.drawPath(
      pitcher,
      Paint()..color = Colors.white.withValues(alpha: 0.85),
    );

    // Blended juice rises & waves while blending!
    if (cookStep > 0 && addedIds.isNotEmpty) {
      final fillRatio = 0.35 + (cookStep / maxSteps) * 0.45;
      final topY = h * 0.66 - (h * 0.44 * fillRatio);
      final waveDip = math.sin(cookT * math.pi * 4) * 8.0 * _cookWave;
      final juice = Path()
        ..moveTo(w * 0.36, topY)
        ..quadraticBezierTo(w * 0.50, topY + waveDip, w * 0.64, topY)
        ..lineTo(w * 0.62, h * 0.66)
        ..lineTo(w * 0.38, h * 0.66)
        ..close();
      canvas.drawPath(juice, Paint()..color = blendColor);
    }

    // Spinning whirlpool blades at bottom of pitcher
    if (_cookWave > 0.02) {
      final bladeCenter = Offset(w * 0.50, h * 0.61);
      final bladeLen = w * 0.09 * math.cos(cookT * math.pi * 8);
      canvas.drawLine(
        Offset(bladeCenter.dx - bladeLen, bladeCenter.dy),
        Offset(bladeCenter.dx + bladeLen, bladeCenter.dy),
        _stroke(4.0)..color = const Color(0xFF475569),
      );
    }

    // Fruit chunks dropping in & swirling rapidly while blending!
    if (cookStep < maxSteps) {
      for (var i = 0; i < addedIds.length; i++) {
        final spec = dish.ingredients.firstWhere(
          (e) => e.id == addedIds[i],
          orElse: () => dish.ingredients.first,
        );
        final col = i % 3;
        final row = i ~/ 3;
        final swirlX = math.cos(cookT * math.pi * 6 + i) * 16.0 * _cookWave;
        final swirlY = math.sin(cookT * math.pi * 6 + i) * 12.0 * _cookWave;
        final dropY = _dropOffsetFor(i, h);
        final pos = Offset(
          w * (0.43 + col * 0.07) + swirlX,
          h * (0.58 - (row % 3) * 0.09) + swirlY + dropY,
        );
        canvas.drawCircle(pos, 12, Paint()..color = spec.color);
        canvas.drawCircle(pos, 12, _stroke(1.8));
      }
    }

    canvas.drawPath(pitcher, s);
    // Blender lid
    final lid = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.31, h * 0.14, w * 0.38, h * 0.07),
      const Radius.circular(8),
    );
    canvas.drawRRect(lid, Paint()..color = const Color(0xFF24B47E));
    canvas.drawRRect(lid, s);
    canvas.restore();
  }

  void _paintMieBasoSohun(Canvas canvas, double w, double h) {
    final s = _stroke(3.0);
    final bowlTopCenter = Offset(w * 0.50, h * 0.50);

    // Classic Nusantara Bakso Bowl
    final bowlBody = Path()
      ..moveTo(w * 0.20, h * 0.50)
      ..quadraticBezierTo(w * 0.24, h * 0.84, w * 0.50, h * 0.84)
      ..quadraticBezierTo(w * 0.76, h * 0.84, w * 0.80, h * 0.50)
      ..close();
    canvas.drawPath(bowlBody, Paint()..color = Colors.white);
    canvas.drawPath(bowlBody, s);

    // Bowl rim oval
    final rimRect = Rect.fromCenter(
      center: bowlTopCenter,
      width: w * 0.60,
      height: h * 0.26,
    );
    canvas.drawOval(rimRect, Paint()..color = const Color(0xFFFFF8EC));
    canvas.drawOval(rimRect, s);

    // Warm golden broth + animated simmering bubbles when boiling!
    if (addedIds.contains('kuah') || cookStep > 0) {
      canvas.drawOval(
        Rect.fromCenter(
          center: bowlTopCenter,
          width: w * 0.54,
          height: h * 0.21,
        ),
        Paint()
          ..color = addedIds.contains('kecap_mie')
              ? const Color(0xFFD9A05B)
              : const Color(0xFFF8DB8E),
      );
      if (_cookWave > 0.05) {
        for (var i = 0; i < 5; i++) {
          final bx = w * (0.32 + i * 0.09);
          final by = h * (0.48 + (i.isEven ? -0.02 : 0.03)) - cookT * 6;
          canvas.drawCircle(
            Offset(bx, by),
            3.5 + _cookWave * 3.5,
            Paint()..color = Colors.white.withValues(alpha: 0.65),
          );
        }
      }
    }

    final bobY = math.sin(cookT * math.pi * 4) * 5.0 * _cookWave;

    // Yellow curly noodles (Mie Kuning) gently bobbing in soup
    if (addedIds.contains('mie')) {
      final miePaint = Paint()
        ..color = const Color(0xFFFFC226)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.5
        ..strokeCap = StrokeCap.round;
      for (var i = 0; i < 4; i++) {
        final y = h * (0.45 + i * 0.032) + bobY;
        final path = Path()
          ..moveTo(w * 0.30, y)
          ..quadraticBezierTo(w * 0.38, y - 9, w * 0.45, y)
          ..quadraticBezierTo(w * 0.52, y + 9, w * 0.60, y);
        canvas.drawPath(path, miePaint);
      }
    }

    // Silky white glass noodles (Sohun)
    if (addedIds.contains('sohun')) {
      final sohunPaint = Paint()
        ..color = const Color(0xFFFFFFFF)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.2
        ..strokeCap = StrokeCap.round;
      for (var i = 0; i < 4; i++) {
        final y = h * (0.46 + i * 0.03) - bobY * 0.7;
        final path = Path()
          ..moveTo(w * 0.42, y)
          ..quadraticBezierTo(w * 0.50, y + 8, w * 0.58, y)
          ..quadraticBezierTo(w * 0.64, y - 8, w * 0.70, y);
        canvas.drawPath(path, sohunPaint);
      }
    }

    // Sawi Hijau & Bakso meatballs (with drop-in bounce & simmering bob!)
    var baksoCount = 0;
    for (var i = 0; i < addedIds.length; i++) {
      final id = addedIds[i];
      final dropY = _dropOffsetFor(i, h);
      final itemBob = (i.isEven ? bobY : -bobY);
      if (id == 'sawi') {
        final pos = Offset(
          w * (0.34 + (i % 3) * 0.14),
          h * (0.47 + (i % 2) * 0.05) + dropY + itemBob,
        );
        canvas.drawOval(
          Rect.fromCenter(center: pos, width: 24, height: 14),
          Paint()..color = const Color(0xFF24B47E),
        );
        canvas.drawOval(
          Rect.fromCenter(center: pos, width: 24, height: 14),
          _stroke(1.6),
        );
      } else if (id == 'bakso') {
        final pos = Offset(
          w * (0.38 + (baksoCount % 3) * 0.12),
          h * (0.49 + ((baksoCount ~/ 3) % 2) * 0.06) + dropY + itemBob,
        );
        baksoCount++;
        canvas.drawCircle(pos, 15, Paint()..color = const Color(0xFF9C7A65));
        canvas.drawCircle(pos, 15, _stroke(2.0));
        canvas.drawLine(
          pos + const Offset(-5, -5),
          pos + const Offset(5, 5),
          _stroke(1.5),
        );
        canvas.drawLine(
          pos + const Offset(5, -5),
          pos + const Offset(-5, 5),
          _stroke(1.5),
        );
      }
    }

    // Red decorative stripe on bowl exterior
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(w * 0.50, h * 0.65),
        width: w * 0.42,
        height: h * 0.18,
      ),
      0.2,
      math.pi - 0.4,
      false,
      _stroke(4.0)..color = const Color(0xFFFF5A5F),
    );
  }

  void _drawSteam(Canvas canvas, double w, double h) {
    final sway = math.sin(cookT * math.pi * 2) * 8.0 * _cookWave;
    final rise = cookT * 14.0 * _cookWave;
    final steamPaint = Paint()
      ..color = const Color(
        0xFF94A3B8,
      ).withValues(alpha: 0.48 + _cookWave * 0.30)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round;

    for (var i = 0; i < 3; i++) {
      final x = w * (0.38 + i * 0.12);
      final p = Path()
        ..moveTo(x, h * 0.30 - rise * 0.4)
        ..quadraticBezierTo(
          x - 10 + sway,
          h * 0.22 - rise * 0.6,
          x,
          h * 0.16 - rise * 0.8,
        )
        ..quadraticBezierTo(x + 10 - sway, h * 0.10 - rise, x, h * 0.05 - rise);
      canvas.drawPath(p, steamPaint);
    }
  }

  void _drawCelebrationStars(Canvas canvas, double w, double h, double t) {
    final alpha = (1.0 - t).clamp(0.0, 1.0);
    final starPaint = Paint()
      ..color = const Color(0xFFFFC226).withValues(alpha: alpha);
    final cx = w * 0.50;
    final cy = h * 0.48;
    for (var i = 0; i < 8; i++) {
      final a = i * (math.pi / 4) + t * 0.6;
      final dist = w * (0.14 + t * 0.26);
      final p = Offset(cx + math.cos(a) * dist, cy + math.sin(a) * dist);
      canvas.drawCircle(p, 5.5 + (1 - t) * 4.0, starPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _CookingStationPainter oldDelegate) =>
      oldDelegate.dish.kind != dish.kind ||
      oldDelegate.addedIds != addedIds ||
      oldDelegate.cookStep != cookStep ||
      oldDelegate.isServed != isServed ||
      oldDelegate.dropT != dropT ||
      oldDelegate.cookT != cookT ||
      oldDelegate.serveT != serveT;
}

class _KitchenWall extends CustomPainter {
  const _KitchenWall();
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 400, size.height / 300);
    final p = Paint();
    void box(double x, double y, double w, double h, double radius, int color) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, y, w, h),
          Radius.circular(radius),
        ),
        p..color = Color(color),
      );
    }

    box(0, 0, 400, 300, 0, 0xfffef3de);
    for (int i = 0; i < 9; i++) {
      for (int j = 0; j < 6; j++) {
        box(
          i * 50 - 24 * (j % 2).toDouble(),
          j * 35.0,
          48,
          33,
          4,
          j.isEven ? 0xfff0dfc1 : 0xfff5e6cc,
        );
      }
    }
    box(236, -14, 139, 108, 8, 0xffbc8050);
    box(242, -14, 127, 102, 6, 0xffa4e1ef);
    canvas.drawCircle(
      const Offset(329, 32),
      16,
      p..color = const Color(0xffffe58d),
    );
    for (int i = 0; i < 5; i++) {
      canvas.drawCircle(
        Offset(260.0 + i * 23, 70.0 + i % 2 * 6),
        18,
        p..color = Color(i.isEven ? 0xff75ba74 : 0xff559e70),
      );
    }
    box(303, 0, 6, 88, 0, 0xfffbefdb);
    box(242, 42, 127, 6, 0, 0xfffbefdb);
    box(229, 85, 152, 12, 5, 0xff98532f);
    box(24, 68, 142, 11, 5, 0xffad6441);
    for (int i = 0; i < 3; i++) {
      final x = 37.0 + 42 * i;
      box(x, 28, 33, 40, 9, 0xfffdf8e9);
      box(x + 3, 40, 27, 25, 6, [0xffdb7144, 0xffebb948, 0xff659f54][i]);
      box(x + 1, 24, 31, 8, 3, 0xff845733);
      box(x + 8, 42, 17, 12, 4, 0xffffefcf);
    }
    box(0, 204, 400, 96, 0, 0xffe8b078);
    for (int i = 0; i < 4; i++) {
      box(0, 204.0 + i * 27, 400, 3, 1, 0xffce905e);
      for (int j = 0; j < 5; j++) {
        box(17.0 + j * 82 + i % 2 * 23, 219.0 + i * 27, 48, 2, 1, 0xffffc990);
      }
    }
    canvas.drawOval(
      const Rect.fromLTWH(63, 228, 270, 37),
      p..color = const Color(0x443f2712),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_KitchenWall old) => false;
}
