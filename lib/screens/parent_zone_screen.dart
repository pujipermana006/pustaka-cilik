import 'dart:math';

import 'package:flutter/material.dart';

import '../models/child_profile.dart';
import '../models/phonics_curriculum.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/story_controls.dart';
import '../widgets/tarsius_mascot.dart';

Future<bool> showParentalGateDialog(BuildContext context) async {
  final result = await showDialog<bool>(
    context: context,
    barrierDismissible: true,
    builder: (ctx) => const _ParentalGateDialog(),
  );
  return result ?? false;
}

class _ParentalGateDialog extends StatefulWidget {
  const _ParentalGateDialog();

  @override
  State<_ParentalGateDialog> createState() => _ParentalGateDialogState();
}

class _ParentalGateDialogState extends State<_ParentalGateDialog> {
  final TextEditingController _answerController = TextEditingController();
  late final int _left;
  late final int _right;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    final rng = Random();
    _left = 11 + rng.nextInt(9);
    _right = 6 + rng.nextInt(7);
  }

  @override
  void dispose() {
    _answerController.dispose();
    super.dispose();
  }

  void _verify() {
    final parsed = int.tryParse(_answerController.text.trim());
    if (parsed == _left + _right) {
      Navigator.of(context).pop(true);
    } else {
      setState(() {
        _errorText = 'Jawaban belum tepat. Hasil $_left + $_right adalah bilangan dua digit.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AlertDialog(
      title: Row(
        children: [
          ExcludeSemantics(
            child: Icon(Icons.lock_outline, color: palette.junglePrimary),
          ),
          const SizedBox(width: 10),
          const Expanded(child: Text('Gerbang Orang Tua')),
        ],
      ),
      content: SingleChildScrollView(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Halaman pengaturan dan laporan progres dikhususkan bagi orang tua atau pendamping dewasa.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 16),
              Text(
                'Berapa hasil $_left + $_right?',
                style: Theme.of(context).textTheme.labelLarge,
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _answerController,
                keyboardType: TextInputType.number,
                maxLength: 6,
                autofocus: true,
                onSubmitted: (_) => _verify(),
                decoration: const InputDecoration(
                  hintText: 'Ketik angka hasil penjumlahan',
                  counterText: '',
                ),
              ),
              if (_errorText != null) ...[
                const SizedBox(height: 10),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.error_outline,
                      size: 18,
                      color: Theme.of(context).colorScheme.error,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _errorText!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        StoryActionButton(
          label: 'Batal',
          onPressed: () => Navigator.of(context).pop(false),
        ),
        StoryActionButton(
          label: 'Buka Pojok Orang Tua',
          variant: StoryButtonVariant.accent,
          onPressed: _verify,
        ),
      ],
    );
  }
}

class ParentZoneScreen extends StatelessWidget {
  const ParentZoneScreen({
    super.key,
    required this.controller,
    required this.onStartFirstLesson,
  });

  final AppController controller;
  final VoidCallback onStartFirstLesson;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final profile = controller.activeProfile;
        if (profile == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Pojok Orang Tua')),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Tidak ada profil aktif yang dipilih.'),
                    const SizedBox(height: 16),
                    StoryActionButton(
                      label: 'Kembali ke Pilih Profil',
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        final palette = context.palette;
        final nextLesson = controller.buildNextRecommendedLesson(profile);
        final reviewItems = controller.getReviewItems(profile);
        final masteredItems = profile.masteredStreaks.entries
            .where((e) => e.value >= 1 && !profile.reviewItemIds.contains(e.key))
            .map((e) => NusantaraCurriculum.findItemById(e.key))
            .whereType<PhonicsItem>()
            .toList();

        return Scaffold(
          appBar: AppBar(
            leading: Padding(
              padding: const EdgeInsets.all(6),
              child: IconButton(
                tooltip: 'Kembali ke Peta Pulau',
                icon: const Icon(Icons.arrow_back),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
            title: Text('Pojok Orang Tua: ${profile.name}'),
          ),
          body: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth >= 820;
                final horizontalPad = constraints.maxWidth >= 640 ? 32.0 : 18.0;

                final progressSection = _buildProgressSection(
                  context,
                  palette,
                  profile,
                  reviewItems,
                  masteredItems,
                );
                final guidanceSection = _buildGuidanceAndSettings(
                  context,
                  palette,
                  profile,
                  nextLesson,
                );

                return SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                    horizontalPad,
                    16,
                    horizontalPad,
                    32,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1040),
                      child: isWide
                          ? Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(flex: 6, child: progressSection),
                                const SizedBox(width: 24),
                                Expanded(flex: 5, child: guidanceSection),
                              ],
                            )
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                progressSection,
                                const SizedBox(height: 24),
                                guidanceSection,
                              ],
                            ),
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildProgressSection(
    BuildContext context,
    AppPalette palette,
    ChildProfile profile,
    List<PhonicsItem> reviewItems,
    List<PhonicsItem> masteredItems,
  ) {
    final hasHistory =
        profile.completedLessonIds.isNotEmpty || profile.recentSessions.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const LeafTrailDivider(label: 'Catatan Belajar Nyata'),
        const SizedBox(height: 14),
        if (!hasHistory)
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: palette.elevatedSurface,
              borderRadius: BorderRadius.circular(AppTheme.cardRadius),
              border: Border.all(color: palette.controlBorder, width: 1.8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Belum ada sesi belajar yang tercatat untuk ${profile.name}',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  'Setelah anak menyelesaikan satu pos di peta pulau, bagian ini menampilkan daftar bunyi yang sudah lancar serta bunyi yang masih perlu diulang.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 16),
                StoryActionButton(
                  label: 'Mulai Pos Pertama Bersama Anak',
                  icon: Icons.play_circle_outline,
                  variant: StoryButtonVariant.accent,
                  onPressed: () {
                    Navigator.of(context).pop();
                    onStartFirstLesson();
                  },
                ),
              ],
            ),
          )
        else ...[
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: palette.elevatedSurface,
              borderRadius: BorderRadius.circular(AppTheme.cardRadius),
              border: Border.all(color: palette.controlBorder, width: 1.8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Progres per Pulau',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 14),
                for (final island in NusantaraCurriculum.islands) ...[
                  _buildIslandProgressRow(context, palette, island, profile),
                  const SizedBox(height: 12),
                ],
              ],
            ),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: palette.elevatedSurface,
              borderRadius: BorderRadius.circular(AppTheme.cardRadius),
              border: Border.all(color: palette.controlBorder, width: 1.8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Butir yang Perlu Diulang (${reviewItems.length})',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                if (reviewItems.isEmpty)
                  Text(
                    'Saat ini tidak ada huruf atau suku kata yang tertunda di antrean latihan ulang.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  )
                else
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final item in reviewItems)
                        StatusTag(
                          label: '${item.display} (${item.phoneticHint})',
                          icon: Icons.replay_outlined,
                        ),
                    ],
                  ),
                const SizedBox(height: 18),
                Text(
                  'Butir yang Sudah Lancar (${masteredItems.length})',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                if (masteredItems.isEmpty)
                  Text(
                    'Butir yang dijawab tepat pada percobaan pertama akan tercatat di sini.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  )
                else
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final item in masteredItems)
                        StatusTag(
                          label: item.display,
                          icon: Icons.check_circle_outline,
                          emphasized: true,
                        ),
                    ],
                  ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: palette.warmSurface,
              borderRadius: BorderRadius.circular(AppTheme.cardRadius),
              border: Border.all(color: palette.controlBorder, width: 1.6),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Riwayat Sesi Terakhir',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 10),
                for (final session in profile.recentSessions)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        ExcludeSemantics(
                          child: Icon(
                            Icons.history_edu_outlined,
                            size: 18,
                            color: palette.junglePrimary,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '${session.lessonTitle}: tepat langsung ${session.firstTryCount} dari ${session.totalItems} butir',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: palette.inkPrimary,
                                ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildIslandProgressRow(
    BuildContext context,
    AppPalette palette,
    PhonicsIsland island,
    ChildProfile profile,
  ) {
    final doneCount = island.lessons
        .where((lesson) => profile.completedLessonIds.contains(lesson.id))
        .length;
    final total = island.lessons.length;

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${island.numberLabel}: ${island.name}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 4),
              Text(
                '$doneCount dari $total pos selesai',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
        StatusTag(
          label: '$doneCount/$total',
          icon: doneCount == total ? Icons.verified_outlined : Icons.flag_outlined,
          emphasized: doneCount == total,
        ),
      ],
    );
  }

  Widget _buildGuidanceAndSettings(
    BuildContext context,
    AppPalette palette,
    ChildProfile profile,
    PhonicsLesson nextLesson,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const LeafTrailDivider(label: 'Ide Main Tanpa Layar'),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: palette.warmSurface,
            borderRadius: BorderRadius.circular(AppTheme.cardRadius),
            border: Border.all(color: palette.controlBorder, width: 1.8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Pendampingan 3 Menit untuk ${nextLesson.title}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Text(
                nextLesson.offScreenTip,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        const LeafTrailDivider(label: 'Pengaturan Perangkat & Profil'),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: palette.elevatedSurface,
            borderRadius: BorderRadius.circular(AppTheme.cardRadius),
            border: Border.all(color: palette.controlBorder, width: 1.8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              StoryActionButton(
                label: controller.isDarkMode
                    ? 'Tema Aktif: Malam Hutan Teduh (Ketuk ke Siang)'
                    : 'Tema Aktif: Siang Cerita (Ketuk ke Malam)',
                icon: controller.isDarkMode
                    ? Icons.light_mode_outlined
                    : Icons.dark_mode_outlined,
                fullWidth: true,
                onPressed: controller.toggleThemeMode,
              ),
              const SizedBox(height: 12),
              StoryActionButton(
                label: controller.soundEnabled
                    ? 'Panduan Suara Aktif (Ketuk untuk Senyap)'
                    : 'Panduan Suara Senyap (Ketuk untuk Aktifkan)',
                icon: controller.soundEnabled
                    ? Icons.volume_up_outlined
                    : Icons.volume_off_outlined,
                fullWidth: true,
                onPressed: controller.toggleSound,
              ),
              const SizedBox(height: 12),
              StoryActionButton(
                label: 'Uji Suara Bahasa Indonesia',
                icon: Icons.record_voice_over_outlined,
                fullWidth: true,
                onPressed: () {
                  controller.speech.playClip(
                    'sfx_test_voice',
                    'Halo Ayah dan Bunda! Ini suara panduan Bahasa Indonesia Pustaka Cilik.',
                  );
                },
              ),
              const SizedBox(height: 12),
              StoryActionButton(
                label: 'Ganti Profil Anak Lain',
                icon: Icons.switch_account_outlined,
                fullWidth: true,
                onPressed: () async {
                  final navigator = Navigator.of(context);
                  await controller.selectProfile(null);
                  navigator.pop();
                },
              ),
              const SizedBox(height: 18),
              StoryActionButton(
                label: 'Atur Ulang Progres ${profile.name}',
                icon: Icons.restart_alt_outlined,
                fullWidth: true,
                onPressed: () => _confirmReset(context, profile),
              ),
              const SizedBox(height: 12),
              StoryActionButton(
                label: 'Hapus Profil ${profile.name}',
                icon: Icons.delete_outline,
                variant: StoryButtonVariant.danger,
                fullWidth: true,
                onPressed: () => _confirmDelete(context, profile),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _confirmReset(BuildContext context, ChildProfile profile) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Atur ulang progres ${profile.name}?'),
        content: const Text(
          'Seluruh tanda selesai di peta pulau dan catatan sesi akan dikosongkan kembali.',
        ),
        actions: [
          StoryActionButton(
            label: 'Batal',
            onPressed: () => Navigator.of(ctx).pop(false),
          ),
          StoryActionButton(
            label: 'Ya, Kosongkan Progres',
            variant: StoryButtonVariant.danger,
            onPressed: () => Navigator.of(ctx).pop(true),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await controller.resetProfileProgress(profile.id);
    }
  }

  Future<void> _confirmDelete(BuildContext context, ChildProfile profile) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Hapus profil ${profile.name}?'),
        content: const Text(
          'Profil ini beserta catatan progresnya akan dihapus dari perangkat.',
        ),
        actions: [
          StoryActionButton(
            label: 'Batal',
            onPressed: () => Navigator.of(ctx).pop(false),
          ),
          StoryActionButton(
            label: 'Ya, Hapus Profil',
            variant: StoryButtonVariant.danger,
            onPressed: () => Navigator.of(ctx).pop(true),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      final navigator = Navigator.of(context);
      await controller.deleteProfile(profile.id);
      navigator.pop();
    }
  }
}
