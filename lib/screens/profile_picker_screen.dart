import 'package:flutter/material.dart';

import '../models/child_profile.dart';
import '../models/phonics_curriculum.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/story_controls.dart';
import '../widgets/tarsius_mascot.dart';

class ProfilePickerScreen extends StatefulWidget {
  const ProfilePickerScreen({
    super.key,
    required this.controller,
  });

  final AppController controller;

  @override
  State<ProfilePickerScreen> createState() => _ProfilePickerScreenState();
}

class _ProfilePickerScreenState extends State<ProfilePickerScreen> {
  final TextEditingController _nameController = TextEditingController();
  final FocusNode _nameFocus = FocusNode();
  String _selectedAgeBand = '4-5 tahun';
  String? _validationError;
  bool _showCreateForm = false;

  static const List<String> _ageBands = [
    '3-4 tahun',
    '4-5 tahun',
    '6-7 tahun',
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _nameFocus.dispose();
    super.dispose();
  }

  Future<void> _submitNewProfile() async {
    final trimmed = _nameController.text.trim();
    if (trimmed.length < 2) {
      setState(() {
        _validationError = 'Tuliskan nama panggilan anak minimal 2 huruf.';
      });
      _nameFocus.requestFocus();
      return;
    }

    setState(() {
      _validationError = null;
    });

    await widget.controller.createProfile(
      name: trimmed,
      ageBand: _selectedAgeBand,
    );
    _nameController.clear();
    if (mounted) {
      setState(() {
        _showCreateForm = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final profiles = widget.controller.profiles;
    final isCreating = profiles.isEmpty || _showCreateForm;

    return TropicalWorldBackdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Row(
            children: [
              const TarsiusMascot(size: 46, mood: TarsiusMood.happy),
              const SizedBox(width: 10),
              Flexible(
                child: Text(
                  'PustakaCilik',
                  style: Theme.of(context).textTheme.headlineMedium,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: StoryActionButton(
                label:
                    widget.controller.isDarkMode ? 'Mode Siang' : 'Mode Malam',
                icon: widget.controller.isDarkMode
                    ? Icons.wb_sunny_rounded
                    : Icons.nights_stay_rounded,
                onPressed: widget.controller.toggleThemeMode,
                semanticLabel: widget.controller.isDarkMode
                    ? 'Ganti ke Mode Siang'
                    : 'Ganti ke Mode Malam',
              ),
            ),
          ],
        ),
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 780;
              final horizontalPad = constraints.maxWidth >= 640 ? 32.0 : 18.0;

              return SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  horizontalPad,
                  14,
                  horizontalPad,
                  32 + MediaQuery.viewInsetsOf(context).bottom,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 980),
                    child: isWide
                        ? Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                flex: 5,
                                child: _buildWelcomeHero(context, palette),
                              ),
                              const SizedBox(width: 28),
                              Expanded(
                                flex: 6,
                                child: _buildProfilePanel(
                                  context,
                                  palette,
                                  profiles,
                                  isCreating,
                                ),
                              ),
                            ],
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _buildWelcomeHero(context, palette),
                              const SizedBox(height: 22),
                              _buildProfilePanel(
                                context,
                                palette,
                                profiles,
                                isCreating,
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

  Widget _buildWelcomeHero(BuildContext context, AppPalette palette) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            palette.junglePrimary,
            Color.alphaBlend(
              palette.oceanBlue.withValues(alpha: 0.28),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.22),
              shape: BoxShape.circle,
            ),
            child: TarsiusMascot(
              size: 112,
              mood: TarsiusMood.happy,
              semanticLabel: 'Tarsius Kecil menyambut anak di PustakaCilik',
              onTap: () {
                widget.controller.speech.playClip(
                  'sfx_welcome',
                  'Halo teman kecil! Aku Tarsius. Ayo bermain membaca bersama!',
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: palette.elevatedSurface,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Text(
              'Halo! Aku Tarsius Kecil. Yuk jelajahi Pulau Bunyi, Suku Kata, dan Kata tanpa iklan dan tanpa kalah!',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: palette.inkPrimary,
                  ),
            ),
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              _MiniFeaturePill(
                icon: Icons.volume_up_rounded,
                label: 'Suara Indonesia',
              ),
              _MiniFeaturePill(
                icon: Icons.wifi_off_rounded,
                label: 'Bisa Offline',
              ),
              _MiniFeaturePill(
                icon: Icons.favorite_rounded,
                label: 'Tanpa Timer',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProfilePanel(
    BuildContext context,
    AppPalette palette,
    List<ChildProfile> profiles,
    bool isCreating,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (profiles.isEmpty) ...[
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: palette.elevatedSurface,
              borderRadius: BorderRadius.circular(AppTheme.cardRadius),
              border: Border.all(color: palette.controlBorder, width: 2),
            ),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: palette.mangoAccent.withValues(alpha: 0.24),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    Icons.child_care_rounded,
                    color: palette.mangoShadow,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Belum ada profil anak di perangkat ini',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Tulis nama panggilan anak di bawah supaya progres tiap anak tersimpan rapi.',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ] else ...[
          Text(
            'Siapa yang Mau Bermain?',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 6),
          Text(
            'Pilih nama anak untuk langsung masuk ke peta petualangan pulau.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 14),
          for (var i = 0; i < profiles.length; i++) ...[
            _ProfileCard(
              profile: profiles[i],
              colorIndex: i,
              onSelect: () => widget.controller.selectProfile(profiles[i].id),
            ),
            const SizedBox(height: 14),
          ],
          if (!_showCreateForm)
            StoryActionButton(
              label: 'Tambah Profil Adik atau Kakak',
              icon: Icons.add_circle_rounded,
              variant: StoryButtonVariant.ocean,
              onPressed: () {
                setState(() {
                  _showCreateForm = true;
                });
              },
            ),
        ],
        if (isCreating) _buildCreateForm(context, palette, profiles.isNotEmpty),
      ],
    );
  }

  Widget _buildCreateForm(
    BuildContext context,
    AppPalette palette,
    bool canCancel,
  ) {
    return Container(
      margin: EdgeInsets.only(top: canCancel ? 14 : 0),
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: palette.elevatedSurface,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        border: Border.all(color: palette.controlBorder, width: 2.2),
        boxShadow: [
          BoxShadow(
            color: palette.controlBorder,
            offset: const Offset(0, 5),
            blurRadius: 0,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Buat Profil Belajar Anak',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 14),
          Text(
            'Nama panggilan anak',
            style: Theme.of(context).textTheme.labelLarge,
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _nameController,
            focusNode: _nameFocus,
            maxLength: 32,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _submitNewProfile(),
            decoration: const InputDecoration(
              hintText: 'Contoh: Rani',
              counterText: '',
              prefixIcon: Icon(Icons.face_rounded),
            ),
          ),
          if (_validationError != null) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(
                  Icons.error_rounded,
                  size: 20,
                  color: Theme.of(context).colorScheme.error,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _validationError!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 18),
          Text(
            'Usia anak saat ini',
            style: Theme.of(context).textTheme.labelLarge,
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final band in _ageBands)
                StoryActionButton(
                  label: band,
                  icon: _selectedAgeBand == band
                      ? Icons.star_rounded
                      : Icons.star_border_rounded,
                  variant: _selectedAgeBand == band
                      ? StoryButtonVariant.ocean
                      : StoryButtonVariant.secondary,
                  onPressed: () {
                    setState(() {
                      _selectedAgeBand = band;
                    });
                  },
                  semanticLabel:
                      'Rentang usia $band${_selectedAgeBand == band ? ", terpilih" : ""}',
                ),
            ],
          ),
          const SizedBox(height: 22),
          StoryActionButton(
            label: 'Simpan Profil dan Buka Peta Pulau',
            icon: Icons.rocket_launch_rounded,
            variant: StoryButtonVariant.accent,
            fullWidth: true,
            onPressed: _submitNewProfile,
          ),
          if (canCancel) ...[
            const SizedBox(height: 12),
            StoryActionButton(
              label: 'Batal Tambah Profil',
              fullWidth: true,
              onPressed: () {
                setState(() {
                  _showCreateForm = false;
                  _validationError = null;
                });
              },
            ),
          ],
        ],
      ),
    );
  }
}

class _MiniFeaturePill extends StatelessWidget {
  const _MiniFeaturePill({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.20),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: Colors.white),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({
    required this.profile,
    required this.colorIndex,
    required this.onSelect,
  });

  final ChildProfile profile;
  final int colorIndex;
  final VoidCallback onSelect;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final avatarColors = [
      palette.coralRed,
      palette.oceanBlue,
      palette.berryPurple,
      palette.junglePrimary,
    ];
    final avatarColor = avatarColors[colorIndex % avatarColors.length];
    final completedCount = profile.completedLessonIds.length;
    final totalCount = NusantaraCurriculum.totalLessonsCount;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: palette.elevatedSurface,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        border: Border.all(color: palette.controlBorder, width: 2.2),
        boxShadow: [
          BoxShadow(
            color: palette.controlBorder,
            offset: const Offset(0, 5),
            blurRadius: 0,
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 58,
            height: 58,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: avatarColor,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Text(
              profile.badgeInitial,
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w900,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  profile.name,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 4),
                Text(
                  '${profile.ageBand} • $completedCount dari $totalCount pos selesai',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          StoryActionButton(
            label: 'Main!',
            icon: Icons.play_arrow_rounded,
            variant: StoryButtonVariant.accent,
            onPressed: onSelect,
            semanticLabel: 'Buka peta belajar untuk ${profile.name}',
          ),
        ],
      ),
    );
  }
}
