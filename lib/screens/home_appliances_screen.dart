import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/story_controls.dart';
import '../widgets/tarsius_mascot.dart';

enum _HomeMode { explore, quiz }

enum _ApplianceId { lamp, tv, fan, ac, faucet, flashlight }

class _ToolOption {
  const _ToolOption({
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

class _ApplianceSpec {
  const _ApplianceSpec({
    required this.id,
    required this.name,
    required this.controllerToolId,
    required this.controllerLabel,
    required this.howToTurnOn,
    required this.onFeedback,
    required this.offFeedback,
    required this.safetyTip,
    required this.accentColor,
    required this.icon,
    required this.quizOptionIds,
  });

  final _ApplianceId id;
  final String name;
  final String controllerToolId;
  final String controllerLabel;
  final String howToTurnOn;
  final String onFeedback;
  final String offFeedback;
  final String safetyTip;
  final Color accentColor;
  final IconData icon;
  final List<String> quizOptionIds;
}

const Map<String, _ToolOption> _kTools = {
  'saklar': _ToolOption(
    id: 'saklar',
    label: 'Saklar Dinding',
    icon: Icons.toggle_on_rounded,
    color: Color(0xFFFFC226),
  ),
  'remot_tv': _ToolOption(
    id: 'remot_tv',
    label: 'Remot TV',
    icon: Icons.settings_remote_rounded,
    color: Color(0xFF2EA3F2),
  ),
  'tombol_kipas': _ToolOption(
    id: 'tombol_kipas',
    label: 'Tombol Kipas',
    icon: Icons.radio_button_checked_rounded,
    color: Color(0xFF24B47E),
  ),
  'remot_ac': _ToolOption(
    id: 'remot_ac',
    label: 'Remot AC',
    icon: Icons.ac_unit_rounded,
    color: Color(0xFF0EA5E9),
  ),
  'tuas_keran': _ToolOption(
    id: 'tuas_keran',
    label: 'Tuas Keran',
    icon: Icons.water_drop_rounded,
    color: Color(0xFF38BDF8),
  ),
  'tombol_senter': _ToolOption(
    id: 'tombol_senter',
    label: 'Tombol Senter',
    icon: Icons.flashlight_on_rounded,
    color: Color(0xFFFF8A4C),
  ),
  'kunci_pintu': _ToolOption(
    id: 'kunci_pintu',
    label: 'Kunci Pintu',
    icon: Icons.vpn_key_rounded,
    color: Color(0xFF8B6CF6),
  ),
  'sendok': _ToolOption(
    id: 'sendok',
    label: 'Sendok Makan',
    icon: Icons.restaurant_rounded,
    color: Color(0xFFFF5A5F),
  ),
};

const List<_ApplianceSpec> _kAppliances = [
  _ApplianceSpec(
    id: _ApplianceId.lamp,
    name: 'Lampu',
    controllerToolId: 'saklar',
    controllerLabel: 'Tekan Saklar Dinding',
    howToTurnOn: 'Supaya lampu menyala, kita tekan saklar di dinding!',
    onFeedback: 'Wah terang! Lampu menyala karena saklar ditekan ke ON.',
    offFeedback: 'Lampu dimatikan. Bagus, hemat listrik saat siang hari!',
    safetyTip: 'Jangan tekan saklar kalau tangan sedang basah ya!',
    accentColor: Color(0xFFFFC226),
    icon: Icons.lightbulb_rounded,
    quizOptionIds: ['saklar', 'remot_tv', 'sendok'],
  ),
  _ApplianceSpec(
    id: _ApplianceId.tv,
    name: 'Televisi (TV)',
    controllerToolId: 'remot_tv',
    controllerLabel: 'Tekan Remot TV',
    howToTurnOn: 'Supaya TV menyala, kita tekan tombol merah di remot TV!',
    onFeedback: 'Hore! TV menyala dan acaranya muncul di layar!',
    offFeedback: 'TV dimatikan. Saatnya bermain atau istirahat!',
    safetyTip: 'Nonton TV jangan terlalu dekat dengan layar ya.',
    accentColor: Color(0xFF2EA3F2),
    icon: Icons.tv_rounded,
    quizOptionIds: ['tuas_keran', 'remot_tv', 'kunci_pintu'],
  ),
  _ApplianceSpec(
    id: _ApplianceId.fan,
    name: 'Kipas Angin',
    controllerToolId: 'tombol_kipas',
    controllerLabel: 'Tekan Tombol Kipas',
    howToTurnOn: 'Supaya kipas angin berputar, kita tekan tombol angka pada kipas!',
    onFeedback: 'Wuuush! Kipas angin berputar, udaranya jadi sejuk!',
    offFeedback: 'Kipas angin berhenti berputar dan mati.',
    safetyTip: 'Jangan pernah memasukkan jari ke baling-baling kipas ya!',
    accentColor: Color(0xFF24B47E),
    icon: Icons.wind_power_rounded,
    quizOptionIds: ['tombol_kipas', 'sendok', 'kunci_pintu'],
  ),
  _ApplianceSpec(
    id: _ApplianceId.ac,
    name: 'AC Ruangan',
    controllerToolId: 'remot_ac',
    controllerLabel: 'Tekan Remot AC',
    howToTurnOn: 'Supaya AC menyala dan dingin, kita tekan remot AC!',
    onFeedback: 'Brrr, sejuk sekali! AC menyala mengeluarkan udara dingin.',
    offFeedback: 'AC dimatikan. Jangan lupa tutup pintu saat AC menyala!',
    safetyTip: 'Minta bantuan Mama atau Papa untuk mengatur suhu AC.',
    accentColor: Color(0xFF0EA5E9),
    icon: Icons.ac_unit_rounded,
    quizOptionIds: ['saklar', 'remot_ac', 'tombol_senter'],
  ),
  _ApplianceSpec(
    id: _ApplianceId.faucet,
    name: 'Keran Air',
    controllerToolId: 'tuas_keran',
    controllerLabel: 'Putar Tuas Keran',
    howToTurnOn: 'Supaya air mengalir untuk cuci tangan, kita putar tuas keran!',
    onFeedback: 'Krucuk-krucuk! Air bersih mengalir, ayo cuci tangan!',
    offFeedback: 'Keran air ditutup rapat agar air tidak terbuang.',
    safetyTip: 'Selalu tutup keran rapat setelah selesai mencuci tangan.',
    accentColor: Color(0xFF38BDF8),
    icon: Icons.water_drop_rounded,
    quizOptionIds: ['remot_tv', 'tuas_keran', 'saklar'],
  ),
  _ApplianceSpec(
    id: _ApplianceId.flashlight,
    name: 'Senter',
    controllerToolId: 'tombol_senter',
    controllerLabel: 'Geser Tombol Senter',
    howToTurnOn: 'Supaya senter menyala saat gelap, kita geser tombol senter!',
    onFeedback: 'Cring! Senter menyala terang membantu melihat di tempat gelap!',
    offFeedback: 'Senter dimatikan agar baterainya tetap awet.',
    safetyTip: 'Jangan menyorot cahaya senter langsung ke mata teman ya!',
    accentColor: Color(0xFFFF8A4C),
    icon: Icons.flashlight_on_rounded,
    quizOptionIds: ['tombol_senter', 'kunci_pintu', 'sendok'],
  ),
];

class HomeAppliancesScreen extends StatefulWidget {
  const HomeAppliancesScreen({
    super.key,
    required this.controller,
  });

  final AppController controller;

  @override
  State<HomeAppliancesScreen> createState() => _HomeAppliancesScreenState();
}

class _HomeAppliancesScreenState extends State<HomeAppliancesScreen> {
  _HomeMode _mode = _HomeMode.explore;
  int _selectedIndex = 0;
  final Map<_ApplianceId, bool> _isOnMap = {
    for (final a in _kAppliances) a.id: false,
  };

  int _quizIndex = 0;
  bool _quizSolved = false;
  int _quizScore = 0;
  String? _wrongToolId;
  TarsiusMood _mood = TarsiusMood.happy;
  String _feedback =
      'Ketuk alat pengendalinya untuk melihat cara menyalakan benda di rumah!';

  _ApplianceSpec get _currentAppliance => _mode == _HomeMode.explore
      ? _kAppliances[_selectedIndex]
      : _kAppliances[_quizIndex];

  bool get _isCurrentOn => _mode == _HomeMode.explore
      ? (_isOnMap[_currentAppliance.id] ?? false)
      : _quizSolved;

  String _prefixFor(_ApplianceId id) => switch (id) {
        _ApplianceId.lamp => 'home_lamp',
        _ApplianceId.tv => 'home_tv',
        _ApplianceId.fan => 'home_fan',
        _ApplianceId.ac => 'home_ac',
        _ApplianceId.faucet => 'home_faucet',
        _ApplianceId.flashlight => 'home_flash',
      };

  void _selectMode(_HomeMode mode) {
    if (mode == _mode) return;
    setState(() {
      _mode = mode;
      _wrongToolId = null;
      _quizSolved = false;
      _mood = TarsiusMood.speaking;
      if (mode == _HomeMode.explore) {
        _feedback = _currentAppliance.howToTurnOn;
      } else {
        _feedback =
            'Bagaimana cara menyalakan ${_currentAppliance.name}? Pilih alat yang tepat!';
      }
    });
    widget.controller.speech.playGameAudio(
      '${_prefixFor(_currentAppliance.id)}_how',
      _feedback,
    );
  }

  void _selectExploreAppliance(int index) {
    final app = _kAppliances[index];
    setState(() {
      _selectedIndex = index;
      _mood = TarsiusMood.speaking;
      _feedback = app.howToTurnOn;
    });
    widget.controller.speech.playGameAudio(
      '${_prefixFor(app.id)}_how',
      app.howToTurnOn,
    );
  }

  void _toggleExplorePower() {
    final app = _currentAppliance;
    final nextOn = !(_isOnMap[app.id] ?? false);
    setState(() {
      _isOnMap[app.id] = nextOn;
      _mood = nextOn ? TarsiusMood.happy : TarsiusMood.calm;
      _feedback = nextOn ? app.onFeedback : app.offFeedback;
    });
    widget.controller.speech.playGameAudio(
      '${_prefixFor(app.id)}_${nextOn ? 'on' : 'off'}',
      nextOn ? app.onFeedback : app.offFeedback,
    );
  }

  void _answerQuiz(String toolId) {
    if (_quizSolved) return;
    final app = _currentAppliance;
    if (toolId == app.controllerToolId) {
      setState(() {
        _quizSolved = true;
        _wrongToolId = null;
        _quizScore++;
        _mood = TarsiusMood.happy;
        final toolName = _kTools[toolId]!.label;
        _feedback = 'Benar sekali! ${app.name} dinyalakan dengan $toolName!';
      });
      widget.controller.speech.playGameAudio(
        '${_prefixFor(app.id)}_on',
        'Benar! ${app.name} menyala!',
      );
    } else {
      final pickedName = _kTools[toolId]!.label;
      setState(() {
        _wrongToolId = toolId;
        _mood = TarsiusMood.calm;
        _feedback =
            'Bukan $pickedName ya. Coba ingat, untuk menyalakan ${app.name} pakai apa?';
      });
      widget.controller.speech.playGameAudio('home_quiz_wrong', _feedback);
    }
  }

  void _nextQuiz() {
    final nextIdx = (_quizIndex + 1) % _kAppliances.length;
    setState(() {
      _quizIndex = nextIdx;
      _quizSolved = false;
      _wrongToolId = null;
      _mood = TarsiusMood.speaking;
      _feedback =
          'Bagaimana cara menyalakan ${_kAppliances[nextIdx].name}? Pilih alat yang tepat!';
    });
    widget.controller.speech.playGameAudio(
      '${_prefixFor(_kAppliances[nextIdx].id)}_how',
      _feedback,
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final app = _currentAppliance;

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
          title: const Text('Rumah Pintar'),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: StatusTag(
                label: _mode == _HomeMode.explore
                    ? (_isCurrentOn ? 'Status: NYALA' : 'Status: MATI')
                    : '$_quizScore Bintang',
                icon: _mode == _HomeMode.explore
                    ? (_isCurrentOn
                        ? Icons.bolt_rounded
                        : Icons.power_settings_new_rounded)
                    : Icons.star_rounded,
                emphasized: _isCurrentOn || _quizScore > 0,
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
                        // Mode Switcher
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          alignment: WrapAlignment.center,
                          children: [
                            StoryActionButton(
                              label: 'Coba Sendiri',
                              icon: Icons.touch_app_rounded,
                              variant: _mode == _HomeMode.explore
                                  ? StoryButtonVariant.jungle
                                  : StoryButtonVariant.secondary,
                              onPressed: () => _selectMode(_HomeMode.explore),
                            ),
                            StoryActionButton(
                              label: 'Tebak Alatnya!',
                              icon: Icons.quiz_rounded,
                              variant: _mode == _HomeMode.quiz
                                  ? StoryButtonVariant.ocean
                                  : StoryButtonVariant.secondary,
                              onPressed: () => _selectMode(_HomeMode.quiz),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),

                        // Appliance picker (Explore mode)
                        if (_mode == _HomeMode.explore) ...[
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            alignment: WrapAlignment.center,
                            children: [
                              for (var i = 0; i < _kAppliances.length; i++)
                                ChoiceChip(
                                  avatar: Icon(
                                    _kAppliances[i].icon,
                                    size: 18,
                                    color: i == _selectedIndex
                                        ? Colors.white
                                        : _kAppliances[i].accentColor,
                                  ),
                                  label: Text(
                                    _kAppliances[i].name,
                                    style: TextStyle(
                                      fontWeight: FontWeight.w800,
                                      color: i == _selectedIndex
                                          ? Colors.white
                                          : null,
                                    ),
                                  ),
                                  selected: i == _selectedIndex,
                                  selectedColor: _kAppliances[i].accentColor,
                                  onSelected: (_) =>
                                      _selectExploreAppliance(i),
                                ),
                            ],
                          ),
                          const SizedBox(height: 14),
                        ],

                        // Main Interactive Stage Card
                        Container(
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: palette.elevatedSurface,
                            borderRadius:
                                BorderRadius.circular(AppTheme.cardRadius),
                            border: Border.all(
                              color: app.accentColor.withValues(alpha: 0.75),
                              width: 2.4,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // Tarsius guide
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
                                          app.name,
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

                              if (isWide)
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      flex: 6,
                                      child: _buildApplianceStage(palette, app),
                                    ),
                                    const SizedBox(width: 18),
                                    Expanded(
                                      flex: 5,
                                      child: _buildControlPanel(palette, app),
                                    ),
                                  ],
                                )
                              else ...[
                                _buildApplianceStage(palette, app),
                                const SizedBox(height: 16),
                                _buildControlPanel(palette, app),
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

  Widget _buildApplianceStage(AppPalette palette, _ApplianceSpec app) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: palette.controlBorder, width: 2.2),
      ),
      clipBehavior: Clip.antiAlias,
      child: AspectRatio(
        aspectRatio: 4 / 3,
        child: RepaintBoundary(
          child: CustomPaint(
            key: const ValueKey('appliance-stage-canvas'),
            isComplex: true,
            painter: _ApplianceScenePainter(
              id: app.id,
              isOn: _isCurrentOn,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildControlPanel(AppPalette palette, _ApplianceSpec app) {
    if (_mode == _HomeMode.explore) {
      final tool = _kTools[app.controllerToolId]!;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: palette.warmSurface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: palette.controlBorder, width: 1.8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Alat Pengendali: ${tool.label}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 10),
                StoryActionButton(
                  label: _isCurrentOn
                      ? 'Matikan ${app.name}'
                      : app.controllerLabel,
                  icon: tool.icon,
                  variant: _isCurrentOn
                      ? StoryButtonVariant.coral
                      : StoryButtonVariant.jungle,
                  fullWidth: true,
                  onPressed: _toggleExplorePower,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          // Kid-friendly Safety Tip card
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF8E1),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFFFC226), width: 2),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.shield_rounded,
                  color: Color(0xFFD97706),
                  size: 24,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Tips Aman di Rumah',
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 13.5,
                          color: Color(0xFF92400E),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        app.safetyTip,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                          color: Color(0xFF78350F),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    }

    // Quiz mode controls
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Untuk menyalakan ${app.name}, pakai apa ya?',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        for (final toolId in app.quizOptionIds) ...[
          _buildQuizOptionTile(palette, _kTools[toolId]!, app),
          const SizedBox(height: 10),
        ],
        if (_quizSolved)
          StoryActionButton(
            label: 'Soal Berikutnya',
            icon: Icons.arrow_forward_rounded,
            variant: StoryButtonVariant.accent,
            fullWidth: true,
            onPressed: _nextQuiz,
          ),
      ],
    );
  }

  Widget _buildQuizOptionTile(
    AppPalette palette,
    _ToolOption tool,
    _ApplianceSpec app,
  ) {
    final isCorrect = _quizSolved && tool.id == app.controllerToolId;
    final isWrong = _wrongToolId == tool.id;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: _quizSolved ? null : () => _answerQuiz(tool.id),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: isCorrect
                ? const Color(0xFFD1FAE5)
                : (isWrong ? const Color(0xFFFEE2E2) : palette.warmSurface),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isCorrect
                  ? const Color(0xFF24B47E)
                  : (isWrong ? const Color(0xFFFF5A5F) : palette.controlBorder),
              width: (isCorrect || isWrong) ? 2.8 : 1.8,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: tool.color,
                  shape: BoxShape.circle,
                ),
                child: Icon(tool.icon, color: Colors.white, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  tool.label,
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 15.5,
                  ),
                ),
              ),
              if (isCorrect)
                const Icon(
                  Icons.check_circle_rounded,
                  color: Color(0xFF24B47E),
                  size: 28,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ApplianceScenePainter extends CustomPainter {
  const _ApplianceScenePainter({
    required this.id,
    required this.isOn,
  });

  final _ApplianceId id;
  final bool isOn;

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

    switch (id) {
      case _ApplianceId.lamp:
        _paintLamp(canvas, w, h);
      case _ApplianceId.tv:
        _paintTv(canvas, w, h);
      case _ApplianceId.fan:
        _paintFan(canvas, w, h);
      case _ApplianceId.ac:
        _paintAc(canvas, w, h);
      case _ApplianceId.faucet:
        _paintFaucet(canvas, w, h);
      case _ApplianceId.flashlight:
        _paintFlashlight(canvas, w, h);
    }
  }

  void _paintLamp(Canvas canvas, double w, double h) {
    // Dark room when OFF, bright cozy cream room when ON!
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()
        ..color = isOn ? const Color(0xFFFFF8DC) : const Color(0xFF1E293B),
    );

    final center = Offset(w * 0.50, h * 0.44);
    if (isOn) {
      // Warm glowing light halo + rays
      canvas.drawCircle(
        center,
        w * 0.34,
        Paint()..color = const Color(0xFFFFE066).withValues(alpha: 0.35),
      );
      canvas.drawCircle(
        center,
        w * 0.22,
        Paint()..color = const Color(0xFFFFD43B).withValues(alpha: 0.48),
      );
      final rayPaint = Paint()
        ..color = const Color(0xFFFFB703)
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round;
      for (var i = 0; i < 8; i++) {
        final a = i * math.pi / 4;
        canvas.drawLine(
          Offset(center.dx + math.cos(a) * w * 0.16, center.dy + math.sin(a) * w * 0.16),
          Offset(center.dx + math.cos(a) * w * 0.24, center.dy + math.sin(a) * w * 0.24),
          rayPaint,
        );
      }
    }

    // Hanging cord
    canvas.drawLine(Offset(w * 0.50, 0), Offset(w * 0.50, h * 0.24), _stroke(4));
    // Socket cap
    final cap = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(w * 0.50, h * 0.26), width: w * 0.14, height: h * 0.10),
      const Radius.circular(6),
    );
    canvas.drawRRect(cap, Paint()..color = const Color(0xFF94A3B8));
    canvas.drawRRect(cap, _stroke(2.6));

    // Lightbulb glass
    canvas.drawCircle(
      center,
      w * 0.12,
      Paint()..color = isOn ? const Color(0xFFFFE066) : const Color(0xFF64748B),
    );
    canvas.drawCircle(center, w * 0.12, _stroke(3.0));

    // Wall switch illustration on right side
    final swBox = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.78, h * 0.58, w * 0.13, h * 0.24),
      const Radius.circular(8),
    );
    canvas.drawRRect(swBox, Paint()..color = Colors.white);
    canvas.drawRRect(swBox, _stroke(2.2));
    final rocker = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        w * 0.81,
        isOn ? h * 0.62 : h * 0.70,
        w * 0.07,
        h * 0.09,
      ),
      const Radius.circular(4),
    );
    canvas.drawRRect(
      rocker,
      Paint()..color = isOn ? const Color(0xFF24B47E) : const Color(0xFFCBD5E1),
    );
    canvas.drawRRect(rocker, _stroke(1.8));
  }

  void _paintTv(Canvas canvas, double w, double h) {
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()..color = const Color(0xFFEFF6FF),
    );
    // TV stand table
    canvas.drawRect(
      Rect.fromLTWH(0, h * 0.76, w, h * 0.24),
      Paint()..color = const Color(0xFFD6A87C),
    );
    canvas.drawLine(Offset(0, h * 0.76), Offset(w, h * 0.76), _stroke(2.6));

    // TV outer frame
    final frame = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.16, h * 0.16, w * 0.68, h * 0.54),
      const Radius.circular(18),
    );
    canvas.drawRRect(frame, Paint()..color = const Color(0xFF334155));
    canvas.drawRRect(frame, _stroke(3.0));

    // TV legs
    canvas.drawLine(Offset(w * 0.34, h * 0.70), Offset(w * 0.28, h * 0.78), _stroke(5));
    canvas.drawLine(Offset(w * 0.66, h * 0.70), Offset(w * 0.72, h * 0.78), _stroke(5));

    // TV Screen
    final screen = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.21, h * 0.22, w * 0.58, h * 0.42),
      const Radius.circular(10),
    );
    if (isOn) {
      canvas.drawRRect(screen, Paint()..color = const Color(0xFF7DD3FC));
      canvas.save();
      canvas.clipRRect(screen);
      // Cheerful sunny rainbow scene on TV!
      canvas.drawCircle(
        Offset(w * 0.68, h * 0.32),
        w * 0.06,
        Paint()..color = const Color(0xFFFFD43B),
      );
      canvas.drawCircle(
        Offset(w * 0.50, h * 0.66),
        w * 0.20,
        Paint()
          ..color = const Color(0xFFFF5A5F)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 10,
      );
      canvas.drawCircle(
        Offset(w * 0.50, h * 0.66),
        w * 0.15,
        Paint()
          ..color = const Color(0xFFFFC226)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 10,
      );
      canvas.drawCircle(
        Offset(w * 0.50, h * 0.66),
        w * 0.10,
        Paint()
          ..color = const Color(0xFF24B47E)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 10,
      );
      canvas.restore();
    } else {
      canvas.drawRRect(screen, Paint()..color = const Color(0xFF0F172A));
    }
    canvas.drawRRect(screen, _stroke(2.4));

    // Power LED dot
    canvas.drawCircle(
      Offset(w * 0.77, h * 0.67),
      5,
      Paint()..color = isOn ? const Color(0xFF24B47E) : const Color(0xFFFF5A5F),
    );
  }

  void _paintFan(Canvas canvas, double w, double h) {
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()..color = isOn ? const Color(0xFFE0F7FA) : const Color(0xFFF8FAFC),
    );

    final headCenter = Offset(w * 0.44, h * 0.42);
    final r = math.min(w, h) * 0.26;

    // Stand pole & base
    canvas.drawLine(
      Offset(headCenter.dx, headCenter.dy + r),
      Offset(headCenter.dx, h * 0.80),
      _stroke(8)..color = const Color(0xFF475569),
    );
    final base = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(headCenter.dx, h * 0.82), width: w * 0.32, height: h * 0.10),
      const Radius.circular(12),
    );
    canvas.drawRRect(base, Paint()..color = const Color(0xFF24B47E));
    canvas.drawRRect(base, _stroke(2.6));

    // Fan cage
    canvas.drawCircle(headCenter, r, Paint()..color = Colors.white);

    // 3 fan blades
    final bladeOffset = isOn ? 0.5 : 0.0;
    for (var i = 0; i < 3; i++) {
      final a = bladeOffset + i * (2 * math.pi / 3);
      final bladeCenter = Offset(
        headCenter.dx + math.cos(a) * r * 0.48,
        headCenter.dy + math.sin(a) * r * 0.48,
      );
      canvas.drawCircle(
        bladeCenter,
        r * 0.34,
        Paint()..color = isOn ? const Color(0xFF38BDF8) : const Color(0xFF94A3B8),
      );
    }
    canvas.drawCircle(headCenter, r * 0.18, Paint()..color = const Color(0xFF24B47E));
    canvas.drawCircle(headCenter, r, _stroke(3.0));

    // Cool breeze lines when ON!
    if (isOn) {
      final windPaint = Paint()
        ..color = const Color(0xFF0EA5E9)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5
        ..strokeCap = StrokeCap.round;
      for (var i = 0; i < 3; i++) {
        final y = h * (0.28 + i * 0.14);
        final path = Path()
          ..moveTo(w * 0.68, y)
          ..quadraticBezierTo(w * 0.78, y - 10, w * 0.88, y);
        canvas.drawPath(path, windPaint);
      }
    }
  }

  void _paintAc(Canvas canvas, double w, double h) {
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()..color = isOn ? const Color(0xFFE0F2FE) : const Color(0xFFF1F5F9),
    );

    // AC indoor unit
    final body = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.16, h * 0.18, w * 0.68, h * 0.28),
      const Radius.circular(16),
    );
    canvas.drawRRect(body, Paint()..color = Colors.white);
    canvas.drawRRect(body, _stroke(3.0));

    // AC vent flap
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.22, h * 0.36, w * 0.56, isOn ? h * 0.08 : h * 0.04),
        const Radius.circular(6),
      ),
      Paint()..color = isOn ? const Color(0xFF38BDF8) : const Color(0xFFCBD5E1),
    );
    canvas.drawCircle(
      Offset(w * 0.76, h * 0.26),
      5,
      Paint()..color = isOn ? const Color(0xFF24B47E) : const Color(0xFF94A3B8),
    );

    // Cool air waves when ON
    if (isOn) {
      final coldPaint = Paint()
        ..color = const Color(0xFF0EA5E9)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5
        ..strokeCap = StrokeCap.round;
      for (var i = 0; i < 4; i++) {
        final x = w * (0.28 + i * 0.15);
        final path = Path()
          ..moveTo(x, h * 0.50)
          ..quadraticBezierTo(x - 10, h * 0.64, x, h * 0.78);
        canvas.drawPath(path, coldPaint);
      }
    }
  }

  void _paintFaucet(Canvas canvas, double w, double h) {
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()..color = const Color(0xFFF0F9FF),
    );

    // Sink basin
    final sink = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.16, h * 0.68, w * 0.68, h * 0.18),
      const Radius.circular(18),
    );
    canvas.drawRRect(sink, Paint()..color = Colors.white);
    canvas.drawRRect(sink, _stroke(3.0));

    // Faucet pipe
    final pipe = Path()
      ..moveTo(w * 0.22, h * 0.34)
      ..lineTo(w * 0.54, h * 0.34)
      ..lineTo(w * 0.54, h * 0.46);
    canvas.drawPath(pipe, _stroke(14)..color = const Color(0xFF94A3B8));

    // Handle lever
    canvas.drawLine(
      Offset(w * 0.34, h * 0.30),
      Offset(isOn ? w * 0.44 : w * 0.24, h * 0.20),
      _stroke(8)..color = const Color(0xFF2EA3F2),
    );

    // Flowing water stream when ON
    if (isOn) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.505, h * 0.48, w * 0.07, h * 0.26),
          const Radius.circular(8),
        ),
        Paint()..color = const Color(0xFF38BDF8),
      );
      canvas.drawOval(
        Rect.fromCenter(center: Offset(w * 0.54, h * 0.74), width: w * 0.34, height: h * 0.08),
        Paint()..color = const Color(0xFF7DD3FC),
      );
    }
  }

  void _paintFlashlight(Canvas canvas, double w, double h) {
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()..color = isOn ? const Color(0xFF1E293B) : const Color(0xFF0F172A),
    );

    // Light beam cone when ON!
    if (isOn) {
      final beam = Path()
        ..moveTo(w * 0.52, h * 0.38)
        ..lineTo(w * 0.98, h * 0.10)
        ..lineTo(w * 0.98, h * 0.90)
        ..lineTo(w * 0.52, h * 0.62)
        ..close();
      canvas.drawPath(
        beam,
        Paint()..color = const Color(0xFFFFE066).withValues(alpha: 0.55),
      );
    }

    // Flashlight body
    final handle = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.14, h * 0.40, w * 0.34, h * 0.20),
      const Radius.circular(10),
    );
    canvas.drawRRect(handle, Paint()..color = const Color(0xFFFF8A4C));
    canvas.drawRRect(handle, _stroke(2.8));

    // Flashlight head
    final head = Path()
      ..moveTo(w * 0.46, h * 0.40)
      ..lineTo(w * 0.56, h * 0.32)
      ..lineTo(w * 0.56, h * 0.68)
      ..lineTo(w * 0.46, h * 0.60)
      ..close();
    canvas.drawPath(head, Paint()..color = const Color(0xFFFFC226));
    canvas.drawPath(head, _stroke(2.8));

    // Slide switch button on handle
    final sw = RRect.fromRectAndRadius(
      Rect.fromLTWH(isOn ? w * 0.34 : w * 0.26, h * 0.36, w * 0.08, h * 0.06),
      const Radius.circular(4),
    );
    canvas.drawRRect(
      sw,
      Paint()..color = isOn ? const Color(0xFF24B47E) : const Color(0xFFCBD5E1),
    );
    canvas.drawRRect(sw, _stroke(1.8));
  }

  @override
  bool shouldRepaint(covariant _ApplianceScenePainter oldDelegate) =>
      oldDelegate.id != id || oldDelegate.isOn != isOn;
}
