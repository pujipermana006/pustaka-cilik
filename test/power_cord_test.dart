import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pustaka_cilik/screens/home_appliances_screen.dart';
import 'package:pustaka_cilik/services/speech_service.dart';
import 'package:pustaka_cilik/state/app_controller.dart';
import 'package:pustaka_cilik/theme/app_theme.dart';

void main() {
  final plug = find.byKey(const ValueKey('power-plug'));
  final socket = find.byKey(const ValueKey('power-outlet'));
  final power = find.byKey(const ValueKey('scene-power'));
  final rotor = find.byKey(const ValueKey('fan-rotation'));

  Future<void> openFan(WidgetTester t, {bool reduce = false}) async {
    t.view.physicalSize = const Size(375, 812);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    await t.pumpWidget(
      MaterialApp(
        theme: AppTheme.buildLight(),
        home: MediaQuery(
          data: MediaQueryData.fromView(
            t.view,
          ).copyWith(disableAnimations: reduce),
          child: HomeAppliancesScreen(
            controller: AppController(speech: SilentSpeechService()),
          ),
        ),
      ),
    );
    await t.tap(find.text('Kipas Angin'));
    await t.pumpAndSettle();
    await t.ensureVisible(plug);
  }

  testWidgets(
    'Fan needs a connection, rotates continuously, coasts and stops',
    (t) async {
      await openFan(t);
      double blade() => t.widget<Transform>(rotor).transform.entry(0, 0);
      final button = find.text('Tekan Tombol Kipas');
      await t.ensureVisible(button);
      await t.tap(button);
      await t.pumpAndSettle();
      expect(find.text('Status: MATI'), findsOneWidget);
      expect(power, findsNothing);
      final start = t.getCenter(plug);
      await t.drag(plug, const Offset(-62, -44));
      await t.pumpAndSettle();
      expect(t.getCenter(plug), start);
      final end = t.getCenter(socket);
      final gesture = await t.startGesture(start);
      await gesture.moveBy((end - start) / 2);
      await t.pump();
      expect((t.getCenter(plug) - start).distance, greaterThan(20));
      await gesture.moveTo(end);
      await gesture.up();
      await t.pumpAndSettle();
      expect(plug, findsNothing);
      expect(find.text('Status: MATI'), findsOneWidget);
      await t.tap(power);
      await t.pump();
      await t.pump(const Duration(milliseconds: 900));
      expect(find.text('Status: NYALA'), findsOneWidget);
      expect(find.text('Lepas steker'), findsNothing);
      final spinning = blade();
      await t.pump(const Duration(milliseconds: 100));
      expect(blade(), isNot(closeTo(spinning, .001)));
      await t.tap(power);
      await t.pump();
      final coast = blade();
      await t.pump(const Duration(milliseconds: 120));
      expect(blade(), isNot(closeTo(coast, .001)));
      await t.pumpAndSettle();
      final stopped = blade();
      await t.pump(const Duration(seconds: 1));
      expect(blade(), stopped);
      await t.ensureVisible(find.text('Lepas steker'));
      await t.tap(find.text('Lepas steker'));
      await t.pumpAndSettle();
      expect(plug, findsOneWidget);
      expect(power, findsNothing);
    },
  );

  testWidgets('Two taps connect one appliance, with motion disabled', (
    t,
  ) async {
    await openFan(t, reduce: true);
    await t.tap(socket);
    await t.pump();
    expect(power, findsNothing);
    await t.tap(plug);
    await t.pump();
    await t.tap(socket);
    await t.pumpAndSettle();
    await t.tap(power);
    await t.pumpAndSettle();
    expect(find.text('Status: NYALA'), findsOneWidget);
    expect(t.widget<Transform>(rotor).transform.entry(0, 0), 1);
    await t.ensureVisible(find.text('Televisi (TV)'));
    await t.tap(find.text('Televisi (TV)'));
    await t.pumpAndSettle();
    expect(plug, findsOneWidget);
    expect(power, findsNothing);
  });
  testWidgets('Fan stops scheduling frames offscreen and resumes on return', (
    t,
  ) async {
    await openFan(t);
    await t.tap(plug);
    await t.pump();
    await t.tap(socket);
    await t.pumpAndSettle();
    await t.tap(power);
    await t.pump();
    t.view.physicalSize = const Size(375, 300);
    await t.pump();
    final position = Scrollable.of(t.element(rotor)).position;
    position.jumpTo(0);
    await t.pumpAndSettle(
      const Duration(milliseconds: 100),
      EnginePhase.sendSemanticsUpdate,
      const Duration(seconds: 4),
    );
    expect(t.getRect(rotor).top, greaterThanOrEqualTo(300));
    expect(t.binding.hasScheduledFrame, isFalse);
    await t.ensureVisible(rotor);
    await t.pump();
    await t.pump();
    final before = t.widget<Transform>(rotor).transform.entry(0, 0);
    await t.pump(const Duration(milliseconds: 300));
    expect(
      t.widget<Transform>(rotor).transform.entry(0, 0),
      isNot(closeTo(before, .001)),
    );
  });
}
