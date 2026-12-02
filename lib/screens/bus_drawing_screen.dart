import 'package:flutter/material.dart';

import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/story_controls.dart';
import '../widgets/tarsius_mascot.dart';

enum _BusId { tayo, lani, rogi, gani }

enum _DrawTool { crayon, bucket }

class _BusSpec {
  const _BusSpec({
    required this.id,
    required this.name,
    required this.number,
    required this.audioKey,
    required this.tagline,
    required this.voiceText,
    required this.primaryColor,
    required this.stripeColor,
    required this.shadowColor,
    required this.hasEyelashes,
    required this.hasSportyBrows,
  });

  final _BusId id;
  final String name;
  final String number;
  final String audioKey;
  final String tagline;
  final String voiceText;
  final Color primaryColor;
  final Color stripeColor;
  final Color shadowColor;
  final bool hasEyelashes;
  final bool hasSportyBrows;
}

const List<_BusSpec> _kBuses = [
  _BusSpec(
    id: _BusId.tayo,
    name: 'Tayo',
    number: '120',
    audioKey: 'bus_tayo',
    tagline: 'Bus Biru Ceria',
    voiceText:
        'Ini Tayo, bus kecil berwarna biru bernomor seratus dua puluh! Ayo gambar dan warnai Tayo!',
    primaryColor: Color(0xFF2EA3F2),
    stripeColor: Color(0xFFFFE066),
    shadowColor: Color(0xFF1A77B8),
    hasEyelashes: false,
    hasSportyBrows: false,
  ),
  _BusSpec(
    id: _BusId.lani,
    name: 'Lani',
    number: '02',
    audioKey: 'bus_lani',
    tagline: 'Bus Kuning Ramah',
    voiceText:
        'Ini Lani, bus kuning yang ramah bernomor nol dua! Ayo gambar dan warnai Lani!',
    primaryColor: Color(0xFFFFC226),
    stripeColor: Color(0xFFFF7A9A),
    shadowColor: Color(0xFFC48A00),
    hasEyelashes: true,
    hasSportyBrows: false,
  ),
  _BusSpec(
    id: _BusId.rogi,
    name: 'Rogi',
    number: '1000',
    audioKey: 'bus_rogi',
    tagline: 'Bus Hijau Lincah',
    voiceText:
        'Ini Rogi, bus hijau yang lincah bernomor seribu! Ayo gambar dan warnai Rogi!',
    primaryColor: Color(0xFF24B47E),
    stripeColor: Color(0xFFFFC226),
    shadowColor: Color(0xFF16835B),
    hasEyelashes: false,
    hasSportyBrows: true,
  ),
  _BusSpec(
    id: _BusId.gani,
    name: 'Gani',
    number: '1339',
    audioKey: 'bus_gani',
    tagline: 'Bus Merah Baik Hati',
    voiceText:
        'Ini Gani, bus merah yang baik hati bernomor seribu tiga ratus tiga puluh sembilan! Ayo gambar dan warnai Gani!',
    primaryColor: Color(0xFFFF5A5F),
    stripeColor: Color(0xFFFFE066),
    shadowColor: Color(0xFFC7363B),
    hasEyelashes: false,
    hasSportyBrows: false,
  ),
];

class _CrayonSwatch {
  const _CrayonSwatch(this.name, this.color, {this.isEraser = false});

  final String name;
  final Color color;
  final bool isEraser;
}

const List<_CrayonSwatch> _kSwatches = [
  _CrayonSwatch('Biru Tayo', Color(0xFF2EA3F2)),
  _CrayonSwatch('Kuning Lani', Color(0xFFFFC226)),
  _CrayonSwatch('Hijau Rogi', Color(0xFF24B47E)),
  _CrayonSwatch('Merah Gani', Color(0xFFFF5A5F)),
  _CrayonSwatch('Oranye', Color(0xFFFF8A4C)),
  _CrayonSwatch('Ungu', Color(0xFF8B6CF6)),
  _CrayonSwatch('Pink', Color(0xFFFF7EB6)),
  _CrayonSwatch('Biru Muda', Color(0xFF9BE0FF)),
  _CrayonSwatch('Abu-abu', Color(0xFF6B7280)),
  _CrayonSwatch('Cokelat', Color(0xFF8D5524)),
  _CrayonSwatch('Hapus', Color(0xFFFFFFFF), isEraser: true),
];

class _BrushStroke {
  _BrushStroke({
    required this.points,
    required this.color,
    required this.widthFraction,
  });

  /// Normalized coordinates (0..1) relative to canvas size so resizing keeps strokes aligned.
  final List<Offset> points;
  final Color color;
  final double widthFraction;
}

class _UndoAction {
  const _UndoAction.stroke()
      : isStroke = true,
        regionId = null,
        previousColor = null;

  const _UndoAction.fill(this.regionId, this.previousColor) : isStroke = false;

  final bool isStroke;
  final String? regionId;
  final Color? previousColor;
}

class _BusArtworkState {
  final List<_BrushStroke> strokes = [];
  final Map<String, Color> fills = {};
  final List<_UndoAction> history = [];
}

/// Keeps each bus canvas saved while the app is open.
final Map<_BusId, _BusArtworkState> _busArtworks = {
  for (final bus in _kBuses) bus.id: _BusArtworkState(),
};

class BusDrawingScreen extends StatefulWidget {
  const BusDrawingScreen({
    super.key,
    required this.controller,
  });

  final AppController controller;

  @override
  State<BusDrawingScreen> createState() => _BusDrawingScreenState();
}

class _BusDrawingScreenState extends State<BusDrawingScreen> {
  int _selectedBusIndex = 0;
  _DrawTool _tool = _DrawTool.crayon;
  int _selectedSwatchIndex = 0;
  int _brushSizeIndex = 1; // 0: Kecil, 1: Sedang, 2: Besar
  bool _isTouchingCanvas = false;
  bool _showReference = false;
  bool _celebrating = false;
  String _feedback =
      'Ayo gambar dan warnai Bus Tayo dengan kuas krayon atau isi warna!';
  TarsiusMood _mood = TarsiusMood.happy;

  static const List<double> _brushWidthFractions = [0.016, 0.030, 0.050];
  static const List<String> _brushLabels = ['Kecil', 'Sedang', 'Besar'];

  _BusSpec get _bus => _kBuses[_selectedBusIndex];
  _BusArtworkState get _artwork => _busArtworks[_bus.id]!;
  _CrayonSwatch get _swatch => _kSwatches[_selectedSwatchIndex];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _speakCurrentBus();
    });
  }

  void _speakCurrentBus() {
    widget.controller.speech.playBus(_bus.audioKey, _bus.voiceText);
  }

  void _selectBus(int index) {
    if (index == _selectedBusIndex) {
      _speakCurrentBus();
      return;
    }
    setState(() {
      _selectedBusIndex = index;
      _selectedSwatchIndex = index; // Auto-pick the bus's signature color!
      _showReference = false;
      _celebrating = false;
      _mood = TarsiusMood.speaking;
      _feedback =
          'Sekarang giliran Bus ${_bus.name} (${_bus.number})! ${_bus.tagline}.';
    });
    _speakCurrentBus();
  }

  void _selectSwatch(int index) {
    setState(() {
      _selectedSwatchIndex = index;
      _mood = TarsiusMood.calm;
      final sw = _kSwatches[index];
      _feedback = sw.isEraser
          ? 'Penghapus siap! Usap atau ketuk bagian yang ingin dihapus.'
          : 'Warna ${sw.name} dipilih! Ayo warnai Bus ${_bus.name}.';
    });
  }

  void _startStroke(Offset localPos, Size size) {
    final norm = Offset(
      (localPos.dx / size.width).clamp(0.0, 1.0),
      (localPos.dy / size.height).clamp(0.0, 1.0),
    );
    setState(() {
      _isTouchingCanvas = true;
      _celebrating = false;
      _artwork.strokes.add(
        _BrushStroke(
          points: [norm],
          color: _swatch.color,
          widthFraction: _brushWidthFractions[_brushSizeIndex],
        ),
      );
      _artwork.history.add(const _UndoAction.stroke());
    });
  }

  void _appendStroke(Offset localPos, Size size) {
    if (_artwork.strokes.isEmpty) return;
    final norm = Offset(
      (localPos.dx / size.width).clamp(0.0, 1.0),
      (localPos.dy / size.height).clamp(0.0, 1.0),
    );
    final current = _artwork.strokes.last;
    if (current.points.isNotEmpty &&
        (current.points.last - norm).distance < 0.004) {
      return;
    }
    setState(() {
      current.points.add(norm);
    });
  }

  void _endStroke() {
    if (!_isTouchingCanvas) return;
    setState(() {
      _isTouchingCanvas = false;
    });
  }

  void _handleBucketTap(Offset localPos, Size size) {
    final region = _hitTestBusRegion(localPos, size);
    if (region == null) return;
    final prev = _artwork.fills[region.id];
    final next = _swatch.isEraser ? null : _swatch.color;
    if (prev == next) return;

    setState(() {
      _celebrating = false;
      if (next == null) {
        _artwork.fills.remove(region.id);
        _feedback = '${region.label} dibersihkan.';
        _mood = TarsiusMood.calm;
      } else {
        _artwork.fills[region.id] = next;
        _feedback =
            'Keren! ${region.label} Bus ${_bus.name} jadi warna ${_swatch.name.toLowerCase()}!';
        _mood = TarsiusMood.happy;
      }
      _artwork.history.add(_UndoAction.fill(region.id, prev));
    });
  }

  void _undo() {
    if (_artwork.history.isEmpty) return;
    final last = _artwork.history.removeLast();
    setState(() {
      if (last.isStroke) {
        if (_artwork.strokes.isNotEmpty) {
          _artwork.strokes.removeLast();
        }
      } else if (last.regionId != null) {
        if (last.previousColor == null) {
          _artwork.fills.remove(last.regionId);
        } else {
          _artwork.fills[last.regionId!] = last.previousColor!;
        }
      }
      _mood = TarsiusMood.calm;
      _feedback = 'Satu langkah dibatalkan.';
    });
  }

  void _clearCanvas() {
    if (_artwork.strokes.isEmpty && _artwork.fills.isEmpty) return;
    setState(() {
      _artwork.strokes.clear();
      _artwork.fills.clear();
      _artwork.history.clear();
      _celebrating = false;
      _mood = TarsiusMood.calm;
      _feedback = 'Kanvas Bus ${_bus.name} bersih lagi! Ayo mulai berkarya.';
    });
  }

  void _celebrateArtwork() {
    setState(() {
      _celebrating = true;
      _mood = TarsiusMood.happy;
      _feedback =
          'Wah hebat sekali! Gambar Bus ${_bus.name} buatanmu super keren!';
    });
    widget.controller.speech.playClip(
      'sfx_lesson_done',
      'Hore! Gambar bus buatanmu hebat sekali!',
    );
  }

  Map<String, Color> _referenceFillsFor(_BusSpec bus) => {
        'sky': const Color(0xFFDDF4FF),
        'road': const Color(0xFF94A3B8),
        'body': bus.primaryColor,
        'roof': bus.primaryColor,
        'stripe': bus.stripeColor,
        'windows': const Color(0xFFE0F7FF),
        'bumper': const Color(0xFFCBD5E1),
        'wheels': const Color(0xFF475569),
      };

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
          title: const Text('Garasi Gambar Bus'),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: StatusTag(
                label: 'Bus ${_bus.name} ${_bus.number}',
                icon: Icons.directions_bus_rounded,
                emphasized: true,
              ),
            ),
          ],
        ),
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 880;
              final pad = constraints.maxWidth >= 640 ? 24.0 : 14.0;
              return SingleChildScrollView(
                physics: _isTouchingCanvas
                    ? const NeverScrollableScrollPhysics()
                    : null,
                padding: EdgeInsets.fromLTRB(pad, 8, pad, 36),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1100),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildBusSelectorBar(palette),
                        const SizedBox(height: 16),
                        if (isWide)
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                flex: 7,
                                child: _buildCanvasCard(palette),
                              ),
                              const SizedBox(width: 18),
                              Expanded(
                                flex: 4,
                                child: _buildToolboxCard(palette),
                              ),
                            ],
                          )
                        else ...[
                          _buildCanvasCard(palette),
                          const SizedBox(height: 16),
                          _buildToolboxCard(palette),
                        ],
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

  Widget _buildBusSelectorBar(AppPalette palette) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      alignment: WrapAlignment.center,
      children: [
        for (var i = 0; i < _kBuses.length; i++)
          _BusTabChip(
            bus: _kBuses[i],
            selected: i == _selectedBusIndex,
            hasArt: _busArtworks[_kBuses[i].id]!.strokes.isNotEmpty ||
                _busArtworks[_kBuses[i].id]!.fills.isNotEmpty,
            onTap: () => _selectBus(i),
          ),
      ],
    );
  }

  Widget _buildCanvasCard(AppPalette palette) {
    final displayFills =
        _showReference ? _referenceFillsFor(_bus) : _artwork.fills;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: palette.elevatedSurface,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: _bus.primaryColor, width: 3),
        boxShadow: [
          BoxShadow(
            color: _bus.shadowColor.withValues(alpha: 0.25),
            offset: const Offset(0, 6),
            blurRadius: 0,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header strip with Bus name, number & audio button
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: _bus.primaryColor,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  '${_bus.name} • ${_bus.number}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 15,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  _showReference
                      ? 'Mode Contoh Warna (lepas untuk mewarnai)'
                      : _tool == _DrawTool.crayon
                          ? 'Usap layar untuk menggambar dengan krayon'
                          : 'Ketuk bagian bus untuk mengisi warna',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                    color: palette.inkSecondary,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              IconButton.filledTonal(
                tooltip: 'Dengar suara bus',
                onPressed: _speakCurrentBus,
                icon: const Icon(Icons.volume_up_rounded),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Drawing Canvas
          AspectRatio(
            aspectRatio: 4 / 3,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: palette.controlBorder, width: 2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: LayoutBuilder(
                  builder: (context, box) {
                    final canvasSize = Size(box.maxWidth, box.maxHeight);
                    return Listener(
                      behavior: HitTestBehavior.opaque,
                      onPointerDown: (e) {
                        if (_showReference) return;
                        if (_tool == _DrawTool.crayon) {
                          _startStroke(e.localPosition, canvasSize);
                        } else {
                          _handleBucketTap(e.localPosition, canvasSize);
                        }
                      },
                      onPointerMove: (e) {
                        if (_showReference) return;
                        if (_tool == _DrawTool.crayon) {
                          _appendStroke(e.localPosition, canvasSize);
                        }
                      },
                      onPointerUp: (_) => _endStroke(),
                      onPointerCancel: (_) => _endStroke(),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          // Layer 1: Tappable region fills
                          CustomPaint(
                            painter: _BusFillLayerPainter(
                              bus: _bus,
                              fills: displayFills,
                            ),
                          ),
                          // Layer 2: Child's freehand crayon strokes (hidden during reference preview)
                          if (!_showReference)
                            CustomPaint(
                              painter: _CrayonStrokesPainter(
                                strokes: _artwork.strokes,
                              ),
                            ),
                          // Layer 3: Crisp coloring-book outlines on top so lines never get covered
                          IgnorePointer(
                            child: CustomPaint(
                              painter: _BusOutlinePainter(bus: _bus),
                            ),
                          ),
                          if (_celebrating)
                            Positioned(
                              top: 12,
                              right: 12,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFC226),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: const Color(0xFF8D5524),
                                    width: 2,
                                  ),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.star_rounded,
                                      color: Color(0xFF5A3700),
                                    ),
                                    SizedBox(width: 6),
                                    Text(
                                      'Karya Hebat!',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w900,
                                        color: Color(0xFF5A3700),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
          ),

          const SizedBox(height: 12),

          // Quick action strip below canvas
          Wrap(
            spacing: 10,
            runSpacing: 10,
            alignment: WrapAlignment.spaceBetween,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: _artwork.history.isEmpty ? null : _undo,
                    icon: const Icon(Icons.undo_rounded, size: 20),
                    label: const Text('Batal'),
                  ),
                  OutlinedButton.icon(
                    onPressed:
                        (_artwork.strokes.isEmpty && _artwork.fills.isEmpty)
                            ? null
                            : _clearCanvas,
                    icon: const Icon(Icons.delete_outline_rounded, size: 20),
                    label: const Text('Bersihkan'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () =>
                        setState(() => _showReference = !_showReference),
                    icon: Icon(
                      _showReference
                          ? Icons.visibility_off_rounded
                          : Icons.remove_red_eye_rounded,
                      size: 20,
                    ),
                    label: Text(_showReference ? 'Tutup Contoh' : 'Contoh Warna'),
                  ),
                ],
              ),
              StoryActionButton(
                label: 'Selesai & Ambil Bintang!',
                icon: Icons.star_rounded,
                variant: StoryButtonVariant.accent,
                onPressed: _celebrateArtwork,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildToolboxCard(AppPalette palette) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: palette.elevatedSurface,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: palette.controlBorder, width: 2.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Tarsius helper bubble
          Row(
            children: [
              TarsiusMascot(
                size: 54,
                mood: _mood,
                onTap: _speakCurrentBus,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: palette.warmSurface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: palette.controlBorder),
                  ),
                  child: Text(
                    _feedback,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Tool Switcher: Kuas Krayon vs Isi Warna
          Text(
            'Alat Gambar',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: StoryActionButton(
                  label: 'Kuas Krayon',
                  icon: Icons.brush_rounded,
                  variant: _tool == _DrawTool.crayon
                      ? StoryButtonVariant.ocean
                      : StoryButtonVariant.secondary,
                  onPressed: () => setState(() {
                    _tool = _DrawTool.crayon;
                    _showReference = false;
                    _feedback =
                        'Kuas Krayon aktif! Usap layar untuk menggambar Bus ${_bus.name}.';
                  }),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: StoryActionButton(
                  label: 'Isi Warna',
                  icon: Icons.format_color_fill_rounded,
                  variant: _tool == _DrawTool.bucket
                      ? StoryButtonVariant.jungle
                      : StoryButtonVariant.secondary,
                  onPressed: () => setState(() {
                    _tool = _DrawTool.bucket;
                    _showReference = false;
                    _feedback =
                        'Isi Warna aktif! Ketuk badan bus, atap, roda, atau langit.';
                  }),
                ),
              ),
            ],
          ),

          if (_tool == _DrawTool.crayon) ...[
            const SizedBox(height: 14),
            Text(
              'Ukuran Kuas',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                for (var i = 0; i < _brushLabels.length; i++) ...[
                  if (i > 0) const SizedBox(width: 8),
                  Expanded(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () => setState(() => _brushSizeIndex = i),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: _brushSizeIndex == i
                              ? palette.oceanBlue.withValues(alpha: 0.16)
                              : palette.warmSurface,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: _brushSizeIndex == i
                                ? palette.oceanBlue
                                : palette.controlBorder,
                            width: _brushSizeIndex == i ? 2.4 : 1.5,
                          ),
                        ),
                        child: Column(
                          children: [
                            Container(
                              width: 10.0 + i * 7.0,
                              height: 10.0 + i * 7.0,
                              decoration: BoxDecoration(
                                color: _swatch.isEraser
                                    ? palette.inkSecondary
                                    : _swatch.color,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _brushLabels[i],
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],

          const SizedBox(height: 16),
          Text(
            'Pilih Warna Krayon',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (var i = 0; i < _kSwatches.length; i++)
                _ColorDotButton(
                  swatch: _kSwatches[i],
                  selected: i == _selectedSwatchIndex,
                  onTap: () => _selectSwatch(i),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BusTabChip extends StatelessWidget {
  const _BusTabChip({
    required this.bus,
    required this.selected,
    required this.hasArt,
    required this.onTap,
  });

  final _BusSpec bus;
  final bool selected;
  final bool hasArt;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: selected ? bus.primaryColor : palette.elevatedSurface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected ? bus.shadowColor : bus.primaryColor,
              width: selected ? 2.8 : 2,
            ),
            boxShadow: [
              BoxShadow(
                color: selected
                    ? bus.shadowColor
                    : bus.primaryColor.withValues(alpha: 0.2),
                offset: const Offset(0, 4),
                blurRadius: 0,
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: selected ? Colors.white : bus.primaryColor,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.directions_bus_rounded,
                  size: 18,
                  color: selected ? bus.primaryColor : Colors.white,
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    bus.name,
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 15,
                      color: selected ? Colors.white : palette.inkPrimary,
                    ),
                  ),
                  Text(
                    'No. ${bus.number}',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 11.5,
                      color: selected
                          ? Colors.white.withValues(alpha: 0.92)
                          : palette.inkSecondary,
                    ),
                  ),
                ],
              ),
              if (hasArt) ...[
                const SizedBox(width: 6),
                Icon(
                  Icons.check_circle_rounded,
                  size: 16,
                  color: selected ? Colors.white : bus.primaryColor,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ColorDotButton extends StatelessWidget {
  const _ColorDotButton({
    required this.swatch,
    required this.selected,
    required this.onTap,
  });

  final _CrayonSwatch swatch;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: swatch.name,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: swatch.color,
            shape: BoxShape.circle,
            border: Border.all(
              color: selected
                  ? const Color(0xFF1F2937)
                  : const Color(0xFFCBD5E1),
              width: selected ? 3.5 : 2,
            ),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.18),
                      blurRadius: 6,
                      offset: const Offset(0, 3),
                    ),
                  ]
                : null,
          ),
          child: swatch.isEraser
              ? const Icon(
                  Icons.auto_fix_normal_rounded,
                  size: 20,
                  color: Color(0xFF475569),
                )
              : (selected
                  ? const Icon(
                      Icons.check_rounded,
                      size: 22,
                      color: Colors.white,
                    )
                  : null),
        ),
      ),
    );
  }
}

class _BusRegionHit {
  const _BusRegionHit(this.id, this.label);
  final String id;
  final String label;
}

/// Shared geometry helpers so fill layer, outline layer, and bucket hit-testing match 100%.
class _BusGeometry {
  _BusGeometry(Size size)
      : w = size.width,
        h = size.height;

  final double w;
  final double h;

  Rect get skyRect => Rect.fromLTWH(0, 0, w, h * 0.78);
  Rect get roadRect => Rect.fromLTWH(0, h * 0.78, w, h * 0.22);

  // Roof dome / number sign box
  RRect get roofSign => RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.34, h * 0.14, w * 0.32, h * 0.10),
        Radius.circular(w * 0.03),
      );

  // Main rounded bus body
  RRect get busBody => RRect.fromRectAndCorners(
        Rect.fromLTWH(w * 0.13, h * 0.22, w * 0.74, h * 0.56),
        topLeft: Radius.circular(w * 0.11),
        topRight: Radius.circular(w * 0.08),
        bottomLeft: Radius.circular(w * 0.05),
        bottomRight: Radius.circular(w * 0.05),
      );

  // Decorative side stripe along lower body
  Rect get sideStripe => Rect.fromLTWH(w * 0.13, h * 0.56, w * 0.74, h * 0.09);

  // Front windshield (left-facing cheerful character face!)
  RRect get frontWindshield => RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.17, h * 0.28, w * 0.24, h * 0.24),
        Radius.circular(w * 0.04),
      );

  // Two side passenger windows
  RRect get midWindow => RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.45, h * 0.29, w * 0.17, h * 0.21),
        Radius.circular(w * 0.03),
      );

  RRect get rearWindow => RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.66, h * 0.29, w * 0.16, h * 0.21),
        Radius.circular(w * 0.03),
      );

  // Front & rear bumper strip
  RRect get bumper => RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.10, h * 0.70, w * 0.80, h * 0.08),
        Radius.circular(w * 0.03),
      );

  Offset get frontWheelCenter => Offset(w * 0.31, h * 0.78);
  Offset get rearWheelCenter => Offset(w * 0.70, h * 0.78);
  double get wheelRadius => w * 0.085;
}

_BusRegionHit? _hitTestBusRegion(Offset pos, Size size) {
  final g = _BusGeometry(size);

  // Check top-most elements first
  if ((pos - g.frontWheelCenter).distance <= g.wheelRadius ||
      (pos - g.rearWheelCenter).distance <= g.wheelRadius) {
    return const _BusRegionHit('wheels', 'Roda');
  }
  if (g.frontWindshield.contains(pos) ||
      g.midWindow.contains(pos) ||
      g.rearWindow.contains(pos)) {
    return const _BusRegionHit('windows', 'Kaca Jendela');
  }
  if (g.bumper.contains(pos)) {
    return const _BusRegionHit('bumper', 'Bumper');
  }
  if (g.roofSign.contains(pos)) {
    return const _BusRegionHit('roof', 'Atap & Papan Nomor');
  }
  if (g.busBody.contains(pos)) {
    if (g.sideStripe.contains(pos)) {
      return const _BusRegionHit('stripe', 'Garis Bus');
    }
    return const _BusRegionHit('body', 'Badan Bus');
  }
  if (g.roadRect.contains(pos)) {
    return const _BusRegionHit('road', 'Jalan');
  }
  if (g.skyRect.contains(pos)) {
    return const _BusRegionHit('sky', 'Langit');
  }
  return null;
}

class _BusFillLayerPainter extends CustomPainter {
  const _BusFillLayerPainter({
    required this.bus,
    required this.fills,
  });

  final _BusSpec bus;
  final Map<String, Color> fills;

  @override
  void paint(Canvas canvas, Size size) {
    final g = _BusGeometry(size);

    // Sky
    canvas.drawRect(
      g.skyRect,
      Paint()..color = fills['sky'] ?? const Color(0xFFF8FCFF),
    );
    // Road
    canvas.drawRect(
      g.roadRect,
      Paint()..color = fills['road'] ?? const Color(0xFFF1F5F9),
    );

    // Roof sign
    canvas.drawRRect(
      g.roofSign,
      Paint()..color = fills['roof'] ?? Colors.white,
    );

    // Bus body
    canvas.drawRRect(
      g.busBody,
      Paint()..color = fills['body'] ?? Colors.white,
    );

    // Side stripe (clipped inside bus body)
    canvas.save();
    canvas.clipRRect(g.busBody);
    canvas.drawRect(
      g.sideStripe,
      Paint()..color = fills['stripe'] ?? const Color(0xFFF8FAFC),
    );
    canvas.restore();

    // Windows
    final winPaint = Paint()..color = fills['windows'] ?? const Color(0xFFF0F9FF);
    canvas.drawRRect(g.frontWindshield, winPaint);
    canvas.drawRRect(g.midWindow, winPaint);
    canvas.drawRRect(g.rearWindow, winPaint);

    // Bumper
    canvas.drawRRect(
      g.bumper,
      Paint()..color = fills['bumper'] ?? const Color(0xFFF8FAFC),
    );

    // Wheels
    final wheelPaint = Paint()..color = fills['wheels'] ?? const Color(0xFFE2E8F0);
    canvas.drawCircle(g.frontWheelCenter, g.wheelRadius, wheelPaint);
    canvas.drawCircle(g.rearWheelCenter, g.wheelRadius, wheelPaint);
    final hubPaint = Paint()..color = Colors.white;
    canvas.drawCircle(g.frontWheelCenter, g.wheelRadius * 0.45, hubPaint);
    canvas.drawCircle(g.rearWheelCenter, g.wheelRadius * 0.45, hubPaint);
  }

  @override
  bool shouldRepaint(covariant _BusFillLayerPainter oldDelegate) => true;
}

class _CrayonStrokesPainter extends CustomPainter {
  const _CrayonStrokesPainter({required this.strokes});

  final List<_BrushStroke> strokes;

  @override
  void paint(Canvas canvas, Size size) {
    for (final stroke in strokes) {
      if (stroke.points.isEmpty) continue;
      final paint = Paint()
        ..color = stroke.color
        ..strokeWidth = stroke.widthFraction * size.width
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke;

      if (stroke.points.length == 1) {
        final p = Offset(
          stroke.points.first.dx * size.width,
          stroke.points.first.dy * size.height,
        );
        canvas.drawCircle(p, paint.strokeWidth / 2, Paint()..color = stroke.color);
        continue;
      }

      final path = Path();
      final first = stroke.points.first;
      path.moveTo(first.dx * size.width, first.dy * size.height);
      for (var i = 1; i < stroke.points.length; i++) {
        final p = stroke.points[i];
        path.lineTo(p.dx * size.width, p.dy * size.height);
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _CrayonStrokesPainter oldDelegate) => true;
}

class _BusOutlinePainter extends CustomPainter {
  const _BusOutlinePainter({required this.bus});

  final _BusSpec bus;

  @override
  void paint(Canvas canvas, Size size) {
    final g = _BusGeometry(size);
    final w = size.width;
    final h = size.height;

    final outline = Paint()
      ..color = const Color(0xFF2B221A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = (w * 0.008).clamp(2.4, 4.5)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final thinOutline = Paint()
      ..color = const Color(0xFF2B221A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = (w * 0.005).clamp(1.6, 3.0)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Subtle background clouds & sun outlines
    _drawCloudOutline(canvas, Offset(w * 0.16, h * 0.11), w * 0.05, thinOutline);
    _drawCloudOutline(canvas, Offset(w * 0.80, h * 0.12), w * 0.055, thinOutline);

    // Horizon road line & dashed lane markings
    canvas.drawLine(Offset(0, h * 0.78), Offset(w, h * 0.78), outline);
    for (double x = w * 0.04; x < w; x += w * 0.14) {
      canvas.drawLine(
        Offset(x, h * 0.89),
        Offset(x + w * 0.07, h * 0.89),
        thinOutline,
      );
    }

    // Roof number sign box & bus number text
    canvas.drawRRect(g.roofSign, outline);
    final numPainter = TextPainter(
      text: TextSpan(
        text: bus.number,
        style: TextStyle(
          color: const Color(0xFF2B221A),
          fontSize: (w * 0.048).clamp(14.0, 28.0),
          fontWeight: FontWeight.w900,
          letterSpacing: 1.2,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    numPainter.paint(
      canvas,
      Offset(
        g.roofSign.center.dx - numPainter.width / 2,
        g.roofSign.center.dy - numPainter.height / 2,
      ),
    );

    // Main bus body outline
    canvas.drawRRect(g.busBody, outline);

    // Side stripe separator lines (clipped inside bus body)
    canvas.save();
    canvas.clipRRect(g.busBody);
    canvas.drawLine(
      Offset(w * 0.13, h * 0.56),
      Offset(w * 0.87, h * 0.56),
      thinOutline,
    );
    canvas.drawLine(
      Offset(w * 0.13, h * 0.65),
      Offset(w * 0.87, h * 0.65),
      thinOutline,
    );
    canvas.restore();

    // Side windows & front windshield
    canvas.drawRRect(g.frontWindshield, outline);
    canvas.drawRRect(g.midWindow, outline);
    canvas.drawRRect(g.rearWindow, outline);

    // Cute side-view mirror sticking out on front-left
    final mirrorRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.085, h * 0.34, w * 0.032, h * 0.10),
      Radius.circular(w * 0.014),
    );
    canvas.drawRRect(mirrorRect, Paint()..color = Colors.white);
    canvas.drawRRect(mirrorRect, thinOutline);
    canvas.drawLine(
      Offset(w * 0.117, h * 0.39),
      Offset(w * 0.14, h * 0.39),
      thinOutline,
    );

    // Friendly cartoon eyes inside the front windshield!
    final leftEye = Offset(w * 0.24, h * 0.40);
    final rightEye = Offset(w * 0.34, h * 0.40);
    final eyeR = w * 0.034;

    for (final eye in [leftEye, rightEye]) {
      canvas.drawCircle(eye, eyeR, Paint()..color = Colors.white);
      canvas.drawCircle(eye, eyeR, thinOutline);
      canvas.drawCircle(
        Offset(eye.dx - eyeR * 0.18, eye.dy + eyeR * 0.05),
        eyeR * 0.55,
        Paint()..color = const Color(0xFF2B221A),
      );
      canvas.drawCircle(
        Offset(eye.dx - eyeR * 0.32, eye.dy - eyeR * 0.18),
        eyeR * 0.20,
        Paint()..color = Colors.white,
      );
    }

    // Lani's cute eyelashes
    if (bus.hasEyelashes) {
      for (final eye in [leftEye, rightEye]) {
        canvas.drawLine(
          Offset(eye.dx - eyeR * 0.7, eye.dy - eyeR * 0.85),
          Offset(eye.dx - eyeR * 1.1, eye.dy - eyeR * 1.2),
          thinOutline,
        );
        canvas.drawLine(
          Offset(eye.dx + eyeR * 0.65, eye.dy - eyeR * 0.85),
          Offset(eye.dx + eyeR * 1.05, eye.dy - eyeR * 1.2),
          thinOutline,
        );
      }
    }

    // Rogi's energetic sporty eyebrows
    if (bus.hasSportyBrows) {
      canvas.drawLine(
        Offset(leftEye.dx - eyeR, leftEye.dy - eyeR * 1.3),
        Offset(leftEye.dx + eyeR * 0.6, leftEye.dy - eyeR * 1.05),
        outline,
      );
      canvas.drawLine(
        Offset(rightEye.dx - eyeR * 0.6, rightEye.dy - eyeR * 1.05),
        Offset(rightEye.dx + eyeR, rightEye.dy - eyeR * 1.3),
        outline,
      );
    }

    // Cheerful smiling mouth on the front nose below windshield
    final smilePath = Path()
      ..moveTo(w * 0.21, h * 0.60)
      ..quadraticBezierTo(w * 0.28, h * 0.665, w * 0.35, h * 0.60);
    canvas.drawPath(smilePath, outline);

    // Bright round headlights
    final headLight1 = Offset(w * 0.175, h * 0.635);
    final headLight2 = Offset(w * 0.39, h * 0.635);
    for (final hl in [headLight1, headLight2]) {
      canvas.drawCircle(hl, w * 0.024, Paint()..color = const Color(0xFFFFF3B0));
      canvas.drawCircle(hl, w * 0.024, thinOutline);
    }

    // Bumper outline
    canvas.drawRRect(g.bumper, outline);

    // Wheels & hubcap outlines
    for (final c in [g.frontWheelCenter, g.rearWheelCenter]) {
      canvas.drawCircle(c, g.wheelRadius, outline);
      canvas.drawCircle(c, g.wheelRadius * 0.45, thinOutline);
      canvas.drawCircle(
        c,
        g.wheelRadius * 0.14,
        Paint()..color = const Color(0xFF2B221A),
      );
    }

    // Subtle character name label on the rear side of the bus
    final namePainter = TextPainter(
      text: TextSpan(
        text: bus.name.toUpperCase(),
        style: TextStyle(
          color: const Color(0xFF2B221A).withValues(alpha: 0.72),
          fontSize: (w * 0.032).clamp(11.0, 20.0),
          fontWeight: FontWeight.w900,
          letterSpacing: 1.5,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    namePainter.paint(
      canvas,
      Offset(w * 0.56 - namePainter.width / 2, h * 0.582),
    );
  }

  void _drawCloudOutline(
    Canvas canvas,
    Offset center,
    double r,
    Paint strokePaint,
  ) {
    final path = Path()
      ..moveTo(center.dx - r * 1.1, center.dy + r * 0.35)
      ..quadraticBezierTo(
        center.dx - r * 1.4,
        center.dy - r * 0.1,
        center.dx - r * 0.65,
        center.dy - r * 0.3,
      )
      ..quadraticBezierTo(
        center.dx - r * 0.2,
        center.dy - r * 0.95,
        center.dx + r * 0.35,
        center.dy - r * 0.4,
      )
      ..quadraticBezierTo(
        center.dx + r * 1.25,
        center.dy - r * 0.3,
        center.dx + r * 1.1,
        center.dy + r * 0.35,
      )
      ..close();
    canvas.drawPath(path, Paint()..color = Colors.white);
    canvas.drawPath(path, strokePaint);
  }

  @override
  bool shouldRepaint(covariant _BusOutlinePainter oldDelegate) =>
      oldDelegate.bus.id != bus.id;
}
