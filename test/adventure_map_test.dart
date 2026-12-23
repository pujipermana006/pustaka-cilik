import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pustaka_cilik/screens/island_map_screen.dart';
import 'package:pustaka_cilik/services/speech_service.dart';
import 'package:pustaka_cilik/state/app_controller.dart';
import 'package:pustaka_cilik/theme/app_theme.dart';

void main() {
  final actor = find.byKey(const ValueKey('map-walker'));
  Future<void> open(WidgetTester t, {bool reduce = false}) async {
    t.view.physicalSize = const Size(390, 1090);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    final c = AppController(speech: SilentSpeechService())
      ..continueInMemorySession();
    final profile = await c.createProfile(name: 'Bima', ageBand: '4-5 tahun');
    await t.pumpWidget(
      MaterialApp(
        theme: AppTheme.buildLight(),
        home: MediaQuery(
          data: MediaQueryData.fromView(
            t.view,
          ).copyWith(disableAnimations: reduce),
          child: IslandMapScreen(controller: c, profile: profile),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  testWidgets('Walker follows the branch before opening a single destination', (
    t,
  ) async {
    await open(t);
    final start = t.getCenter(actor);
    await t.tap(find.text('Pondok Cerita Kata'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 400));
    expect(t.getCenter(actor).dy, greaterThan(start.dy + 20));
    expect(find.text('Buka Pos 3.1'), findsNothing);
    await t.tap(find.text('Menulis Huruf'));
    await t.pumpAndSettle();
    expect(find.text('Buka Pos 3.1'), findsOneWidget);
    Navigator.of(t.element(find.text('Buka Pos 3.1'))).pop();
    await t.pumpAndSettle();
    expect(t.getCenter(actor).dx, lessThan(start.dx));
    expect(t.getCenter(actor).dy, greaterThan(start.dy + 180));
    expect(t.binding.hasScheduledFrame, isFalse);
  });
  testWidgets(
    'Leaving the app cancels travel without opening a stale destination',
    (t) async {
      await open(t);
      await t.tap(find.text('Menara Suku Kata'));
      await t.pump();
      final lifecycle = t.binding.handleAppLifecycleStateChanged;
      lifecycle(AppLifecycleState.inactive);
      lifecycle(AppLifecycleState.resumed);
      await t.pumpAndSettle();
      expect(find.text('Buka Pos 2.1'), findsNothing);
      expect(actor, findsOneWidget);
    },
  );
  testWidgets('Reduced motion opens the destination immediately', (t) async {
    await open(t, reduce: true);
    await t.tap(find.text('Pondok Cerita Kata'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 350));
    expect(find.text('Buka Pos 3.1'), findsOneWidget);
  });
}
