import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pustaka_cilik/main.dart';
import 'package:pustaka_cilik/services/foreground_timer.dart';
import 'package:pustaka_cilik/services/speech_service.dart';
import 'package:pustaka_cilik/state/app_controller.dart';
import 'package:pustaka_cilik/widgets/tarsius_mascot.dart';

void main() {
  testWidgets(
    'Timers pause, resume without catch-up and respect cancellation',
    (t) async {
      final lifecycle = t.binding.handleAppLifecycleStateChanged;
      addTearDown(() => lifecycle(AppLifecycleState.resumed));
      var ticks = 0;
      var advances = 0;
      final periodic = ForegroundTimer.periodic(
        const Duration(seconds: 1),
        (_) => ticks++,
      );
      addTearDown(periodic.cancel);
      lifecycle(AppLifecycleState.inactive);
      lifecycle(AppLifecycleState.hidden);
      lifecycle(AppLifecycleState.paused);
      final once = ForegroundTimer(
        const Duration(seconds: 1),
        () => advances++,
      );
      final cancelled = ForegroundTimer(
        const Duration(seconds: 1),
        () => advances++,
      );
      cancelled.cancel();
      await t.pump(const Duration(minutes: 5));
      expect((ticks, advances), (0, 0));
      lifecycle(AppLifecycleState.hidden);
      lifecycle(AppLifecycleState.inactive);
      lifecycle(AppLifecycleState.resumed);
      await t.pump(const Duration(seconds: 1));
      expect((ticks, advances), (1, 1));
      periodic.cancel();
      await t.pump(const Duration(seconds: 5));
      expect((ticks, advances), (1, 1));
      once.cancel();
    },
  );

  testWidgets('Suspension mutes audio without overwriting preferences', (
    t,
  ) async {
    final speech = SilentSpeechService();
    final controller = AppController(speech: speech)..continueInMemorySession();
    final lifecycle = t.binding.handleAppLifecycleStateChanged;
    addTearDown(() => lifecycle(AppLifecycleState.resumed));
    await t.pumpWidget(PustakaCilikApp(controller: controller));
    await t.pumpAndSettle();
    expect(t.binding.hasScheduledFrame, isFalse);
    lifecycle(AppLifecycleState.inactive);
    await t.pump();
    expect(speech.soundEnabled, isFalse);
    expect(controller.soundEnabled, isTrue);
    expect(
      TickerMode.valuesOf(t.element(find.byType(MaterialApp))).enabled,
      isFalse,
    );
    lifecycle(AppLifecycleState.resumed);
    await t.pump();
    expect(speech.soundEnabled, isTrue);
    await controller.toggleSound();
    lifecycle(AppLifecycleState.inactive);
    lifecycle(AppLifecycleState.resumed);
    await t.pumpAndSettle();
    expect(speech.soundEnabled, isFalse);
  });

  testWidgets('Reduced motion avoids scheduling invisible mascot frames', (
    t,
  ) async {
    await t.pumpWidget(
      const MediaQuery(
        data: MediaQueryData(disableAnimations: true),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: TarsiusMascot(),
        ),
      ),
    );
    expect(t.binding.transientCallbackCount, 0);
  });
}
