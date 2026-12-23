import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pustaka_cilik/models/phonics_curriculum.dart';
import 'package:pustaka_cilik/screens/lesson_play_screen.dart';
import 'package:pustaka_cilik/services/speech_service.dart';
import 'package:pustaka_cilik/state/app_controller.dart';
import 'package:pustaka_cilik/theme/app_theme.dart';
import 'package:pustaka_cilik/widgets/story_controls.dart';

void main() {
  testWidgets('Hints preserve the first syllable and support repeated tiles', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 760);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final speech = SilentSpeechService();
    final items = NusantaraCurriculum.islands.last.lessons
        .expand((lesson) => lesson.items)
        .where((item) => const ['buku', 'susu'].contains(item.display))
        .toList();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.buildLight(),
        home: LessonPlayScreen(
          controller: AppController(speech: speech),
          lessonId: 'review',
          title: 'Ulang',
          items: items,
          isSmartReview: true,
        ),
      ),
    );
    await tester.pumpAndSettle();
    final hints = find.byWidgetPredicate(
      (w) => w is PhonicsTileButton && w.isHint,
    );
    Future<void> tap(Finder target) async {
      await tester.ensureVisible(target);
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    await tap(find.text('Bantu aku'));
    expect(speech.lastSpokenText, 'bu');
    await tap(hints);
    await tap(find.text(items.first.distractors.first));
    expect(speech.lastSpokenText, 'ku');
    expect(find.text('Lepas'), findsOneWidget);
    await tap(hints);
    expect(find.textContaining('Berhasil dirangkai'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(hints, findsNothing);
    await tap(find.text('Bantu aku'));
    expect(hints, findsNWidgets(2));
    await tap(hints.first);
    expect(hints, findsOneWidget);
    await tap(hints);
    expect(find.textContaining('Berhasil dirangkai'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}
