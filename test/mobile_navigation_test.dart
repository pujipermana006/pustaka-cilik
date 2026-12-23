import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pustaka_cilik/main.dart';
import 'package:pustaka_cilik/services/speech_service.dart';
import 'package:pustaka_cilik/state/app_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Open each activity on a phone using the bundled fonts', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 760);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.runAsync(() async {
      for (final family in ['Nunito', 'Noto Naskh Arabic']) {
        final file = family.replaceAll(' ', '');
        final font = FontLoader(family)
          ..addFont(rootBundle.load('assets/fonts/$file.ttf'));
        await font.load();
      }
    });
    SharedPreferences.setMockInitialValues({});
    final controller = AppController(
      speech: SilentSpeechService(),
      injectedPrefs: await SharedPreferences.getInstance(),
    );
    await controller.loadFromDevice();
    await tester.pumpWidget(PustakaCilikApp(controller: controller));
    await tester.enterText(find.byType(TextField), 'Rani');
    await tester.ensureVisible(find.text('Mulai bermain'));
    await tester.tap(find.text('Mulai bermain'));
    await tester.pumpAndSettle();
    for (final name in [
      'Menulis Huruf',
      'Taman Hijaiyah',
      'Cocokkan Gambar',
      'Kebun Angka',
      'Sanggar Mewarnai',
      'Kartu Memori',
      'Dapur Cilik',
      'Rumah Pintar',
      'Lab Koding',
    ]) {
      final entry = find.text(name);
      await tester.ensureVisible(entry);
      await tester.tap(entry);
      await tester.pumpAndSettle();
      expect(
        find.byTooltip('Kembali ke Peta Pulau'),
        findsOneWidget,
        reason: name,
      );
      expect(tester.takeException(), isNull, reason: name);
      await tester.tap(find.byTooltip('Kembali ke Peta Pulau'));
      await tester.pumpAndSettle();
    }
  });
}
