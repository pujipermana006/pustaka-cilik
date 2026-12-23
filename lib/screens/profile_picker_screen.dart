import 'package:flutter/material.dart';

import '../models/child_profile.dart';
import '../models/phonics_curriculum.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/story_controls.dart';
import '../widgets/tarsius_mascot.dart';

class ProfilePickerScreen extends StatefulWidget {
  const ProfilePickerScreen({super.key, required this.controller});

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

  static const List<String> _ageBands = ['3-4 tahun', '4-5 tahun', '6-7 tahun'];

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
          toolbarHeight: 72,
          title: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              children: [
                Icon(
                  Icons.auto_stories_rounded,
                  color: palette.junglePrimary,
                  size: 32,
                ),
                const SizedBox(width: 9),
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: 'Pustaka',
                        style: TextStyle(color: palette.junglePrimary),
                      ),
                      TextSpan(
                        text: 'Cilik',
                        style: TextStyle(color: palette.terracottaSecondary),
                      ),
                    ],
                  ),
                  style: Theme.of(context).textTheme.headlineLarge,
                ),
              ],
            ),
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: TextButton.icon(
                style: TextButton.styleFrom(
                  minimumSize: const Size(48, 48),
                  foregroundColor: palette.inkPrimary,
                ),
                label: Text(
                  widget.controller.isDarkMode ? 'Mode Siang' : 'Mode Malam',
                ),
                icon: Icon(
                  widget.controller.isDarkMode
                      ? Icons.wb_sunny_rounded
                      : Icons.nights_stay_rounded,
                ),
                onPressed: widget.controller.toggleThemeMode,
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
                  32,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: isWide ? 1080 : 490,
                      minHeight: (constraints.maxHeight - 46).clamp(
                        0.0,
                        double.infinity,
                      ),
                    ),
                    child: isWide
                        ? Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(
                                flex: 7,
                                child: _buildWelcomeHero(isWide),
                              ),
                              const SizedBox(width: 48),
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
                              _buildWelcomeHero(isWide),
                              const SizedBox(height: 16),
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

  Widget _buildWelcomeHero(bool wide) {
    void greet() => widget.controller.speech.playClip(
      'sfx_welcome',
      'Halo teman kecil! Aku Tarsius. Ayo bermain membaca bersama!',
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          label: 'Dengarkan sapaan Tarsius',
          button: true,
          child: InkWell(
            borderRadius: BorderRadius.circular(48),
            onTap: greet,
            child: Image.asset(
              'assets/images/story/welcome.webp',
              height: wide
                  ? null
                  : (MediaQuery.sizeOf(context).height * .23).clamp(120, 210),
              fit: BoxFit.contain,
            ),
          ),
        ),
        if (wide) ...[
          const SizedBox(height: 16),
          Text(
            'Halo, aku Tarsius!',
            style: Theme.of(context).textTheme.headlineLarge,
            textAlign: TextAlign.center,
          ),
          TextButton.icon(
            onPressed: greet,
            icon: const Icon(Icons.volume_up_rounded),
            label: const Text('Dengar sapaanku'),
          ),
        ],
      ],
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
        if (profiles.isNotEmpty) ...[
          Text(
            'Siapa yang mau main?',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 6),
          Text(
            'Pilih namamu untuk kembali ke pulau.',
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
              label: 'Tambah pemain',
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
      padding: EdgeInsets.all(MediaQuery.sizeOf(context).width < 520 ? 20 : 32),
      decoration: AppTheme.paper(palette),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Siapa namamu?',
            style: Theme.of(context).textTheme.headlineLarge,
          ),
          const SizedBox(height: 6),
          Text(
            'Pakai nama panggilanmu, ya.',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _nameController,
            focusNode: _nameFocus,
            maxLength: 32,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _submitNewProfile(),
            decoration: const InputDecoration(
              hintText: 'Nama panggilan',
              counterText: '',
              prefixIcon: Icon(Icons.edit_rounded),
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
          Text('Berapa usiamu?', style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final band in _ageBands) ...[
                if (band != _ageBands.first) const SizedBox(width: 8),
                Expanded(child: _ageChoice(band, palette)),
              ],
            ],
          ),
          const SizedBox(height: 24),
          StoryActionButton(
            label: 'Mulai bermain',
            icon: Icons.play_arrow_rounded,
            variant: StoryButtonVariant.accent,
            fullWidth: true,
            onPressed: _submitNewProfile,
          ),
          const SizedBox(height: 16),
          Text(
            'Progres tersimpan di perangkat ini.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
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

  Widget _ageChoice(String band, AppPalette palette) {
    final selected = _selectedAgeBand == band;
    return Semantics(
      selected: selected,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 58),
          backgroundColor: selected
              ? palette.junglePrimary
              : palette.elevatedSurface,
          foregroundColor: selected
              ? palette.onJunglePrimary
              : palette.inkPrimary,
          padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 10),
          side: BorderSide(
            color: selected ? palette.junglePrimary : palette.controlBorder,
            width: 1.6,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
        onPressed: () => setState(() => _selectedAgeBand = band),
        child: Text(band, textAlign: TextAlign.center),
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
      decoration: AppTheme.paper(palette),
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
            variant: StoryButtonVariant.accent,
            onPressed: onSelect,
            semanticLabel: 'Buka peta belajar untuk ${profile.name}',
          ),
        ],
      ),
    );
  }
}
