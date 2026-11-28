import 'package:flutter/material.dart';

import 'screens/island_map_screen.dart';
import 'screens/profile_picker_screen.dart';
import 'services/speech_service.dart';
import 'state/app_controller.dart';
import 'theme/app_theme.dart';
import 'widgets/story_controls.dart';
import 'widgets/tarsius_mascot.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final controller = AppController(speech: DeviceSpeechService());
  controller.loadFromDevice();
  runApp(PustakaCilikApp(controller: controller));
}

class PustakaCilikApp extends StatelessWidget {
  const PustakaCilikApp({
    super.key,
    required this.controller,
  });

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        return MaterialApp(
          title: 'PustakaCilik: Belajar Fonik & Membaca Anak',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.buildLight(),
          darkTheme: AppTheme.buildDark(),
          themeMode: controller.themeMode,
          home: _RootShell(controller: controller),
        );
      },
    );
  }
}

class _RootShell extends StatelessWidget {
  const _RootShell({required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    switch (controller.status) {
      case StorageStatus.loading:
        return _LoadingStateScreen();
      case StorageStatus.error:
        return _ErrorStateScreen(controller: controller);
      case StorageStatus.ready:
        final active = controller.activeProfile;
        if (active == null) {
          return ProfilePickerScreen(controller: controller);
        }
        return IslandMapScreen(
          controller: controller,
          profile: active,
        );
    }
  }
}

class _LoadingStateScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const TarsiusMascot(
                  size: 84,
                  semanticLabel: 'Tarsius Kecil sedang menyiapkan buku belajar',
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: 32,
                  height: 32,
                  child: CircularProgressIndicator(
                    strokeWidth: 3,
                    color: palette.junglePrimary,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Memuat buku belajar PustakaCilik dari perangkat...',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ErrorStateScreen extends StatelessWidget {
  const _ErrorStateScreen({required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: palette.elevatedSurface,
                  borderRadius: BorderRadius.circular(AppTheme.cardRadius),
                  border: Border.all(color: palette.controlBorder, width: 2),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.error_outline,
                          color: Theme.of(context).colorScheme.error,
                          size: 28,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Penyimpanan Perangkat Belum Siap',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      controller.errorMessage ??
                          'Terjadi kendala saat membaca catatan profil dari penyimpanan lokal.',
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 20),
                    StoryActionButton(
                      label: 'Coba Muat Ulang Data',
                      icon: Icons.refresh_outlined,
                      variant: StoryButtonVariant.accent,
                      fullWidth: true,
                      onPressed: controller.loadFromDevice,
                    ),
                    const SizedBox(height: 12),
                    StoryActionButton(
                      label: 'Lanjut Belajar di Sesi Sementara',
                      icon: Icons.play_arrow_outlined,
                      fullWidth: true,
                      onPressed: controller.continueInMemorySession,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
