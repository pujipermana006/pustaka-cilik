import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pustaka_cilik/screens/cooking_kitchen_screen.dart';
import 'package:pustaka_cilik/services/speech_service.dart';
import 'package:pustaka_cilik/state/app_controller.dart';
import 'package:pustaka_cilik/theme/app_theme.dart';

void main() {
  testWidgets('Dapur Cilik shows each ingredient on a small screen', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final controller = AppController(speech: SilentSpeechService());
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.buildDark(),
        home: CookingKitchenScreen(controller: controller),
      ),
    );
    for (final menu in ['Nasi Goreng', 'Pizza', 'Jus Buah', 'Mie Baso']) {
      await tester.ensureVisible(find.text(menu));
      await tester.tap(find.text(menu));
      await tester.pumpAndSettle();
      final images = find.descendant(
        of: find.byType(GridView),
        matching: find.byType(Image),
      );
      expect(images, findsNWidgets(6));
      for (final image in tester.widgetList<Image>(images)) {
        final asset = image.image as AssetImage;
        expect(
          await tester.runAsync(
            () async => (await rootBundle.load(asset.assetName)).lengthInBytes,
          ),
          greaterThan(0),
        );
      }
    }
    await tester.ensureVisible(find.text('Kecap & Saus'));
    await tester.tap(find.text('Kecap & Saus'));
    await tester.pumpAndSettle();
    expect(find.text('×1'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
