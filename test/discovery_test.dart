import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pustaka_cilik/screens/discovery_screen.dart';
import 'package:pustaka_cilik/screens/island_map_screen.dart';
import 'package:pustaka_cilik/services/speech_service.dart';
import 'package:pustaka_cilik/state/app_controller.dart';
import 'package:pustaka_cilik/theme/app_theme.dart';
import 'package:pustaka_cilik/widgets/play_session.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  Future<AppController> setup(WidgetTester t) async {
    t.view.physicalSize = const Size(360, 760);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    final c = AppController(speech: SilentSpeechService())
      ..continueInMemorySession();
    await c.createProfile(name: 'Ayu', ageBand: '4-5 tahun');
    return c;
  }

  Future<void> tap(WidgetTester t, Finder f) async {
    await t.ensureVisible(f);
    await t.tap(f);
    await t.pumpAndSettle();
  }

  for (final game in Discovery.values) {
    testWidgets('${game.title} gives exactly one reward', (t) async {
      final c = await setup(t);
      await t.pumpWidget(
        MaterialApp(
          theme: AppTheme.buildLight(),
          home: DiscoveryScreen(controller: c, game: game),
        ),
      );
      await t.pumpAndSettle();
      final choices = switch (game) {
        Discovery.market => ['Rp2.000'],
        Discovery.train => ['bu', 'ku'],
        Discovery.fish => ['a'],
        Discovery.zoo => ['kucing'],
        Discovery.traffic => ['Berhenti'],
        Discovery.garden => [
          '🌱 Tanam biji',
          '💧 Siram',
          '☀️ Beri cahaya',
          '🌷 Petik bunga',
        ],
        Discovery.routine => [
          '🧼 Sabuni tangan',
          '🫧 Gosok tangan',
          '💧 Bilas',
          '🧺 Keringkan',
        ],
        Discovery.tale => ['Ke kebun', 'Induk ayam', 'Anak ayam'],
        _ => <String>[],
      };
      for (final label in choices) {
        await tap(t, find.text(label).last);
      }
      if (game == Discovery.music || game == Discovery.secret) {
        final pattern = t
            .widgetList<Text>(
              find.byWidgetPredicate(
                (w) => w is Text && w.style?.fontSize == 32,
              ),
            )
            .map((e) => e.data!)
            .toList();
        if (game == Discovery.secret) await tap(t, find.text('Aku ingat!'));
        for (final char in pattern) {
          await tap(t, find.text(char).last);
        }
      }
      if (game == Discovery.puzzle) {
        for (final n in [1, 3]) {
          await tap(t, find.bySemanticsLabel('Potongan $n'));
        }
      }
      expect(find.text('Hebat! +1 koin'), findsOneWidget);
      expect(c.book.coins, 1);
      expect(c.book.todayWins, 1);
      expect(t.takeException(), isNull);
    });
  }
  test(
    'per-profile rewards, daily chest and purchases survive restart',
    () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final c = AppController(
        speech: SilentSpeechService(),
        injectedPrefs: prefs,
      );
      await c.loadFromDevice();
      final a = await c.createProfile(name: 'Ani', ageBand: '4-5 tahun');
      for (int i = 0; i < 3; i++) {
        await c.reward('market', skill: 'hitung');
      }
      await c.book.chest();
      await c.book.chest();
      expect(c.book.coins, 6);
      await c.book.toggle('Tas', 2);
      await c.book.toggle('Tas', 2);
      await c.book.toggle('Tas', 2);
      await c.createProfile(name: 'Budi', ageBand: '6-7 tahun');
      expect(c.book.coins, 0);
      final restored = AppController(
        speech: SilentSpeechService(),
        injectedPrefs: prefs,
      );
      await restored.loadFromDevice();
      await restored.selectProfile(a.id);
      expect(restored.book.coins, 4);
      expect(restored.book.equipped('Tas'), true);
      expect(restored.book.stickers, 1);
      expect(restored.book.value('skill.hitung'), 3);
    },
  );
  testWidgets('Time limit only counts play time and blocks re-entry', (
    t,
  ) async {
    final c = await setup(t);
    await c.book.setValue('limit', 15);
    await c.book.logTime(899);
    Widget activity() => MaterialApp(
      theme: AppTheme.buildLight(),
      home: PlaySession(
        controller: c,
        icon: Icons.star,
        guide: 'Coba',
        color: Colors.blue,
        child: const Scaffold(body: Text('Bermain')),
      ),
    );
    await t.pumpWidget(activity());
    expect(find.text('Bermain'), findsOneWidget);
    await t.pump(const Duration(seconds: 1));
    expect(find.text('Waktu bermain hari ini selesai'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
    await t.pumpWidget(activity());
    expect(find.text('Bermain'), findsNothing);
  });
  testWidgets('House, costume, companion, hidden island, map zoom', (t) async {
    final c = await setup(t);
    for (int i = 0; i < 5; i++) {
      await c.reward('cook');
    }
    await t.pumpWidget(
      MaterialApp(
        theme: AppTheme.buildLight(),
        home: IslandMapScreen(controller: c, profile: c.activeProfile!),
      ),
    );
    await t.pumpAndSettle();
    await tap(t, find.text('Buka peti'));
    await tap(t, find.text('Buka peti hadiah'));
    await tap(t, find.text('Kelinci'));
    await tap(t, find.textContaining('Topi'));
    expect(c.book.equipped('Topi'), true);
    expect(c.book.companion, 2);
    await tap(t, find.text('Ke Pulau Misteri'));
    expect(find.text('Aku ingat!'), findsOneWidget);
    await t.pageBack();
    await t.pumpAndSettle();
    await tap(t, find.byTooltip('Perbesar peta'));
    expect(find.text('125%'), findsOneWidget);
    await tap(t, find.text('Pilih tujuan'));
    await tap(t, find.widgetWithText(ListTile, 'Menulis Huruf'));
    expect(find.byTooltip('Kembali ke Peta Pulau'), findsOneWidget);
  });
}
