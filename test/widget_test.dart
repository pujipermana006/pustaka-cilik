import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pustaka_cilik/main.dart';
import 'package:pustaka_cilik/models/phonics_curriculum.dart';
import 'package:pustaka_cilik/services/speech_service.dart';
import 'package:pustaka_cilik/state/app_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> pumpFrame(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 350));
}

void main() {
  testWidgets(
    'End-to-end click-through: empty/error states, profile creation, themes, lesson play, smart review, and parental gate',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final speech = SilentSpeechService();
      final controller = AppController(speech: speech, injectedPrefs: prefs);

      await controller.loadFromDevice(simulateError: true);
      await tester.pumpWidget(PustakaCilikApp(controller: controller));
      await pumpFrame(tester);

      expect(find.text('Penyimpanan Perangkat Belum Siap'), findsOneWidget);
      await tester.tap(find.text('Coba Muat Ulang Data'));
      await pumpFrame(tester);

      expect(
        find.text('Siapa namamu?'),
        findsOneWidget,
      );
      expect(find.text('Mode Malam'), findsOneWidget);
      await tester.tap(find.text('Mode Malam'));
      await pumpFrame(tester);
      expect(controller.isDarkMode, isTrue);

      await tester.tap(find.text('Mode Siang'));
      await pumpFrame(tester);
      expect(controller.isDarkMode, isFalse);

      await tester.ensureVisible(find.text('Mulai bermain'));
      await tester.tap(find.text('Mulai bermain'));
      await pumpFrame(tester);
      expect(
        find.text('Tuliskan nama panggilan anak minimal 2 huruf.'),
        findsOneWidget,
      );

      await tester.ensureVisible(find.byType(TextField));
      await tester.enterText(find.byType(TextField), 'Rani');
      await tester.ensureVisible(find.text('6-7 tahun'));
      await tester.tap(find.text('6-7 tahun'));
      await pumpFrame(tester);
      await tester.ensureVisible(find.text('Mulai bermain'));
      await tester.tap(find.text('Mulai bermain'));
      await pumpFrame(tester);

      expect(find.textContaining('Hai, Rani!'), findsOneWidget);
      expect(find.text('Mulai Pos Bunyi Vokal'), findsOneWidget);

      await tester.tap(find.text('Mulai Pos Bunyi Vokal'));
      await pumpFrame(tester);

      final vokalLesson = NusantaraCurriculum.islands.first.lessons.first;
      for (var i = 0; i < vokalLesson.items.length; i++) {
        expect(find.text(vokalLesson.items[i].display), findsWidgets);
        await tester.ensureVisible(find.text('Dengar Bunyi Jelas'));
        await tester.tap(find.text('Dengar Bunyi Jelas'));
        await pumpFrame(tester);
        final nextBtn = i < vokalLesson.items.length - 1
            ? 'Lanjut ke Bunyi Berikutnya'
            : 'Lanjut ke Tahap Bermain';
        await tester.ensureVisible(find.text(nextBtn));
        await tester.tap(find.text(nextBtn));
        await pumpFrame(tester);
      }

      for (var i = 0; i < vokalLesson.items.length; i++) {
        final item = vokalLesson.items[i];
        if (i == 0) {
          final wrong = item.distractors.first;
          await tester.ensureVisible(find.text(wrong));
          await tester.tap(find.text(wrong));
          await pumpFrame(tester);
          expect(find.textContaining('Keping itu berbunyi'), findsOneWidget);
        }
        await tester.ensureVisible(find.text(item.display));
        await tester.tap(find.text(item.display));
        await pumpFrame(tester);

        final advanceLabel = i < vokalLesson.items.length - 1
            ? 'Lanjut ke Soal Berikutnya'
            : 'Lihat Hasil Pos Belajar';
        await tester.ensureVisible(find.text(advanceLabel));
        await tester.tap(find.text(advanceLabel));
        await pumpFrame(tester);
      }

      expect(find.textContaining('Selesai Dipelajari'), findsOneWidget);
      expect(controller.activeProfile!.reviewItemIds, contains('vokal_a'));
      await tester.ensureVisible(find.text('Kembali ke Peta Pulau Nusantara'));
      await tester.tap(find.text('Kembali ke Peta Pulau Nusantara'));
      await pumpFrame(tester);

      expect(find.text('Latih Ulang 1 Butir Sekarang'), findsOneWidget);
      await tester.ensureVisible(find.text('Latih Ulang 1 Butir Sekarang'));
      await tester.tap(find.text('Latih Ulang 1 Butir Sekarang'));
      await pumpFrame(tester);

      await tester.ensureVisible(find.text('a').last);
      await tester.tap(find.text('a').last);
      await pumpFrame(tester);
      await tester.ensureVisible(find.text('Lihat Hasil Pos Belajar'));
      await tester.tap(find.text('Lihat Hasil Pos Belajar'));
      await pumpFrame(tester);
      await tester.ensureVisible(find.text('Kembali ke Peta Pulau Nusantara'));
      await tester.tap(find.text('Kembali ke Peta Pulau Nusantara'));
      await pumpFrame(tester);

      expect(controller.activeProfile!.reviewItemIds, isEmpty);

      await tester.tap(find.text('Pojok Orang Tua'));
      await pumpFrame(tester);
      expect(find.text('Gerbang Orang Tua'), findsOneWidget);

      await tester.enterText(find.byType(TextField), '10');
      await tester.tap(find.text('Buka Pojok Orang Tua'));
      await pumpFrame(tester);
      expect(find.textContaining('Jawaban belum tepat'), findsOneWidget);

      // Parse the randomized adult math prompt "Berapa hasil A + B?"
      final questionWidget = tester.widget<Text>(
        find.textContaining('Berapa hasil '),
      );
      final match =
          RegExp(r'(\d+)\s*\+\s*(\d+)').firstMatch(questionWidget.data ?? '')!;
      final expectedSum =
          int.parse(match.group(1)!) + int.parse(match.group(2)!);

      await tester.enterText(find.byType(TextField), '$expectedSum');
      await tester.tap(find.text('Buka Pojok Orang Tua'));
      await pumpFrame(tester);

      expect(find.text('Pojok Orang Tua: Rani'), findsOneWidget);
      expect(find.text('1 dari 3 pos selesai'), findsOneWidget);
    },
  );

  testWidgets(
    'Word builder lesson works and layout holds across phone, tablet, desktop, and 200% text scale without overflow',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final controller = AppController(
        speech: SilentSpeechService(),
        injectedPrefs: prefs,
      );
      await controller.loadFromDevice();
      await controller.createProfile(name: 'Bima', ageBand: '4-5 tahun');

      tester.view.physicalSize = const Size(360, 780);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(
            size: Size(360, 780),
            textScaler: TextScaler.linear(2.0),
          ),
          child: PustakaCilikApp(controller: controller),
        ),
      );
      await pumpFrame(tester);
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Ulang'));
      await pumpFrame(tester);
      expect(find.text('Dermaga Ulang Pintar'), findsOneWidget);
      await tester.tap(find.text('Peta'));
      await pumpFrame(tester);

      tester.view.physicalSize = const Size(800, 1024);
      await tester.pumpWidget(PustakaCilikApp(controller: controller));
      await pumpFrame(tester);
      expect(tester.takeException(), isNull);

      tester.view.physicalSize = const Size(1280, 900);
      await tester.pumpWidget(PustakaCilikApp(controller: controller));
      await pumpFrame(tester);
      expect(tester.takeException(), isNull);

      await tester.ensureVisible(find.text('Pondok Cerita Kata'));
      await tester.tap(find.text('Pondok Cerita Kata'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Buka Pos 3.1'));
      await tester.tap(find.text('Buka Pos 3.1'));
      await pumpFrame(tester);

      final wordLesson = NusantaraCurriculum.islands[2].lessons.first;
      for (var i = 0; i < wordLesson.items.length; i++) {
        final nextBtn = i < wordLesson.items.length - 1
            ? 'Lanjut ke Bunyi Berikutnya'
            : 'Lanjut ke Tahap Bermain';
        await tester.ensureVisible(find.text(nextBtn));
        await tester.tap(find.text(nextBtn));
        await pumpFrame(tester);
      }

      await tester.ensureVisible(find.text('bu'));
      await tester.tap(find.text('bu'));
      await pumpFrame(tester);
      await tester.ensureVisible(find.text('ku'));
      await tester.tap(find.text('ku'));
      await pumpFrame(tester);
      expect(find.textContaining('Berhasil dirangkai!'), findsOneWidget);
    },
  );

  testWidgets(
    'Keyboard accessibility: Tab navigation reaches controls and Escape closes Parental Gate dialog',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final controller = AppController(
        speech: SilentSpeechService(),
        injectedPrefs: prefs,
      );
      await controller.loadFromDevice();
      await controller.createProfile(name: 'Damar', ageBand: '4-5 tahun');

      tester.view.physicalSize = const Size(1024, 768);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(PustakaCilikApp(controller: controller));
      await pumpFrame(tester);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await pumpFrame(tester);
      expect(FocusManager.instance.primaryFocus, isNotNull);

      await tester.tap(find.text('Pojok Orang Tua'));
      await pumpFrame(tester);
      expect(find.text('Gerbang Orang Tua'), findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await pumpFrame(tester);
      expect(find.text('Gerbang Orang Tua'), findsNothing);
    },
  );

  testWidgets(
    'Hijaiyah Playground supports explore with harakat, quiz, and tracing tabs',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final controller = AppController(
        speech: SilentSpeechService(),
        injectedPrefs: prefs,
      );
      await controller.loadFromDevice();
      await controller.createProfile(name: 'Aisyah', ageBand: '4-5 tahun');

      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(PustakaCilikApp(controller: controller));
      await pumpFrame(tester);

      await tester.ensureVisible(find.text('Taman Hijaiyah'));
      await tester.tap(find.text('Taman Hijaiyah'));
      await tester.pumpAndSettle();

      expect(find.text('Taman Hijaiyah'), findsWidgets);
      expect(find.text('Sentuh & Dengar'), findsOneWidget);

      // Switch harakat to Fathah
      await tester.ensureVisible(find.textContaining('Fathah'));
      await tester.tap(find.textContaining('Fathah'));
      await pumpFrame(tester);

      // Switch to Tebak Huruf quiz tab
      await tester.ensureVisible(find.text('Tebak Huruf'));
      await tester.tap(find.text('Tebak Huruf'));
      await pumpFrame(tester);
      expect(find.text('Tebak Huruf Hijaiyah!'), findsOneWidget);

      // Switch to Tulis Huruf tracing tab
      await tester.ensureVisible(find.text('Tulis Huruf'));
      await tester.tap(find.text('Tulis Huruf'));
      await pumpFrame(tester);
      expect(find.textContaining('Latihan Tulis:'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Matching Worksheet Playground supports split-body lines, odd-one-out (color/type/shape), and circle-same modes',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final controller = AppController(
        speech: SilentSpeechService(),
        injectedPrefs: prefs,
      );
      await controller.loadFromDevice();
      await controller.createProfile(name: 'Nadia', ageBand: '4-5 tahun');

      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(PustakaCilikApp(controller: controller));
      await pumpFrame(tester);

      await tester.ensureVisible(find.text('Cocokkan Gambar'));
      await tester.tap(find.text('Cocokkan Gambar'));
      await tester.pumpAndSettle();

      expect(find.text('Lembar Cocokkan & STEM'), findsWidgets);
      expect(find.text('Lengkapi Sebelah Badan'), findsOneWidget);

      await tester.ensureVisible(find.text('Robot Kiri'));
      await tester.tap(find.text('Robot Kiri'));
      await pumpFrame(tester);
      expect(find.textContaining('pasangan untuk Robot Kiri'), findsOneWidget);

      // Switch to Pilih yang Berbeda (Warna, Jenis, Bentuk)
      await tester.ensureVisible(find.text('Pilih yang Berbeda'));
      await tester.tap(find.text('Pilih yang Berbeda'));
      await pumpFrame(tester);
      expect(find.text('Mana Robot yang warnanya berbeda?'), findsOneWidget);

      await tester.ensureVisible(find.text('Robot Merah'));
      await tester.tap(find.text('Robot Merah'));
      await pumpFrame(tester);
      expect(find.textContaining('Hore, tepat!'), findsOneWidget);

      // Verify auto-advance advances automatically after ~1.3s
      await tester.pump(const Duration(milliseconds: 1350));
      await pumpFrame(tester);
      expect(find.text('Mana Kuda yang warnanya berbeda?'), findsOneWidget);

      // Switch filter to Beda Bentuk (5)
      await tester.ensureVisible(find.text('Beda Bentuk (5)'));
      await tester.tap(find.text('Beda Bentuk (5)'));
      await pumpFrame(tester);
      expect(find.text('Mana yang bentuknya berbeda?'), findsOneWidget);

      // Switch to Tantangan STEM tab
      await tester.ensureVisible(find.text('Tantangan STEM'));
      await tester.tap(find.text('Tantangan STEM'));
      await pumpFrame(tester);
      expect(find.textContaining('Lanjutkan polanya!'), findsOneWidget);

      // Switch to Lingkari yang Sama mode
      await tester.ensureVisible(find.text('Lingkari yang Sama'));
      await tester.tap(find.text('Lingkari yang Sama'));
      await pumpFrame(tester);
      expect(find.text('Cari Semua Gambar Robot'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Alphabet Tracing Playground shows guided node stroke order and navigates A-Z',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final controller = AppController(
        speech: SilentSpeechService(),
        injectedPrefs: prefs,
      );
      await controller.loadFromDevice();
      await controller.createProfile(name: 'Raka', ageBand: '4-5 tahun');

      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(PustakaCilikApp(controller: controller));
      await pumpFrame(tester);

      await tester.ensureVisible(find.text('Menulis Huruf'));
      await tester.tap(find.text('Menulis Huruf'));
      await tester.pumpAndSettle();

      expect(find.text('Menulis Huruf'), findsWidgets);
      expect(find.text('Huruf A untuk Apel'), findsOneWidget);
      expect(find.textContaining('Ini huruf A (Apel)'), findsOneWidget);

      await tester.ensureVisible(find.text('Huruf Berikutnya'));
      await tester.tap(find.text('Huruf Berikutnya'));
      await pumpFrame(tester);
      expect(find.text('Huruf B untuk Bola'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Number Garden supports 0-9 guided tracing, 1-10 counting, and visual addition/subtraction',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final controller = AppController(
        speech: SilentSpeechService(),
        injectedPrefs: prefs,
      );
      await controller.loadFromDevice();
      await controller.createProfile(name: 'Zaki', ageBand: '4-5 tahun');

      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(PustakaCilikApp(controller: controller));
      await pumpFrame(tester);

      await tester.ensureVisible(find.text('Kebun Angka'));
      await tester.tap(find.text('Kebun Angka'));
      await tester.pumpAndSettle();

      expect(find.text('Kebun Angka 0-10'), findsWidgets);
      expect(find.text('Angka 1 (Satu)'), findsOneWidget);

      await tester.ensureVisible(find.text('Hitung Benda 1-10'));
      await tester.tap(find.text('Hitung Benda 1-10'));
      await pumpFrame(tester);
      expect(find.text('Hitung Benda di Keranjang!'), findsOneWidget);

      await tester.ensureVisible(find.text('Banyak & Sedikit'));
      await tester.tap(find.text('Banyak & Sedikit'));
      await pumpFrame(tester);
      expect(find.textContaining('LEBIH BANYAK?'), findsOneWidget);

      await tester.ensureVisible(find.text('Keranjang Kiri'));
      await tester.tap(find.text('Keranjang Kiri'));
      await pumpFrame(tester);
      expect(find.textContaining('Hore, tepat!'), findsOneWidget);

      await tester.ensureVisible(find.text('Tambah & Kurang'));
      await tester.tap(find.text('Tambah & Kurang'));
      await pumpFrame(tester);
      expect(find.textContaining('Berapa jumlah 1 + 1 Apel?'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Sanggar Mewarnai: fill a region, undo, switch to character pages',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final controller = AppController(
        speech: SilentSpeechService(),
        injectedPrefs: prefs,
      );
      await controller.loadFromDevice();
      await controller.createProfile(name: 'Laras', ageBand: '4-5 tahun');

      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(PustakaCilikApp(controller: controller));
      await pumpFrame(tester);

      await tester.ensureVisible(find.text('Sanggar Mewarnai'));
      await tester.tap(find.text('Sanggar Mewarnai'));
      await tester.pumpAndSettle();
      expect(find.text('Sanggar Mewarnai'), findsWidgets);
      expect(find.text('0/14 Bagian'), findsOneWidget);

      // Pilih krayon biru lalu ketuk langit (tengah atas kanvas).
      await tester.tap(find.bySemanticsLabel('Krayon Biru'));
      await pumpFrame(tester);
      final canvas = find.byKey(const ValueKey('coloring-canvas'));
      await tester.ensureVisible(canvas);
      final rect = tester.getRect(canvas);
      await tester.tapAt(Offset(rect.center.dx, rect.top + rect.height * 0.1));
      await pumpFrame(tester);
      expect(find.text('1/14 Bagian'), findsOneWidget);
      expect(find.textContaining('Langit jadi warna biru'), findsOneWidget);

      await tester.tap(find.text('Urungkan'));
      await pumpFrame(tester);
      expect(find.text('0/14 Bagian'), findsOneWidget);

      await tester.ensureVisible(find.text('Karakter'));
      await tester.tap(find.text('Karakter'));
      await pumpFrame(tester);
      expect(find.text('Tarsius Kecil'), findsWidgets);
      expect(find.text('Ikan Badut'), findsWidgets);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Sanggar Mewarnai Bus Tayo: switches between Tayo, Lani, Rogi, Gani and shows always-visible example',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final controller = AppController(
        speech: SilentSpeechService(),
        injectedPrefs: prefs,
      );
      await controller.loadFromDevice();
      await controller.createProfile(name: 'Bima', ageBand: '4-5 tahun');

      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(PustakaCilikApp(controller: controller));
      await pumpFrame(tester);

      await tester.ensureVisible(find.text('Sanggar Mewarnai'));
      await tester.tap(find.text('Sanggar Mewarnai'));
      await tester.pumpAndSettle();

      // Contoh Warna preview is always visible directly without toggling a button
      expect(find.byKey(const ValueKey('coloring-example-preview')), findsOneWidget);

      // Switch to Bus Tayo category
      await tester.ensureVisible(find.text('Bus Tayo'));
      await tester.tap(find.text('Bus Tayo'));
      await pumpFrame(tester);

      expect(find.text('Bus Tayo 120'), findsWidgets);
      expect(find.text('Bus Lani 02'), findsWidgets);
      expect(find.text('Bus Rogi 1000'), findsWidgets);
      expect(find.text('Bus Gani 1339'), findsWidgets);

      // Fill sky on Bus Tayo canvas
      await tester.tap(find.bySemanticsLabel('Krayon Biru'));
      await pumpFrame(tester);
      final canvas = find.byKey(const ValueKey('coloring-canvas'));
      await tester.ensureVisible(canvas);
      final rect = tester.getRect(canvas);
      await tester.tapAt(
        Offset(rect.left + rect.width * 0.05, rect.top + rect.height * 0.1),
      );
      await pumpFrame(tester);
      expect(find.textContaining('Langit jadi warna biru'), findsOneWidget);

      // Switch to Lani, Rogi, and Gani
      await tester.ensureVisible(find.bySemanticsLabel('Gambar Bus Lani 02'));
      await tester.tap(find.bySemanticsLabel('Gambar Bus Lani 02'));
      await pumpFrame(tester);
      expect(find.textContaining('Ini Lani'), findsOneWidget);

      await tester.ensureVisible(find.bySemanticsLabel('Gambar Bus Rogi 1000'));
      await tester.tap(find.bySemanticsLabel('Gambar Bus Rogi 1000'));
      await pumpFrame(tester);
      expect(find.textContaining('Ini Rogi'), findsOneWidget);

      await tester.ensureVisible(find.bySemanticsLabel('Gambar Bus Gani 1339'));
      await tester.tap(find.bySemanticsLabel('Gambar Bus Gani 1339'));
      await pumpFrame(tester);
      expect(find.textContaining('Ini Gani'), findsOneWidget);

      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Rumah Kartu Memori: switches themes/levels and flips cards cleanly',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final controller = AppController(
        speech: SilentSpeechService(),
        injectedPrefs: prefs,
      );
      await controller.loadFromDevice();
      await controller.createProfile(name: 'Raka', ageBand: '4-5 tahun');

      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(PustakaCilikApp(controller: controller));
      await pumpFrame(tester);

      await tester.ensureVisible(find.text('Kartu Memori'));
      await tester.tap(find.text('Kartu Memori'));
      await tester.pumpAndSettle();

      expect(find.text('Rumah Kartu Memori'), findsWidgets);
      expect(find.text('0/3 Pasang'), findsOneWidget);

      // Flip the first card
      final card0 = find.byKey(const ValueKey('memory-card-0'));
      await tester.ensureVisible(card0);
      await tester.tap(card0);
      await pumpFrame(tester);
      expect(find.textContaining('Cari satu lagi yang sama'), findsOneWidget);

      // Switch level to Sedang (8)
      await tester.ensureVisible(find.text('Sedang (8)'));
      await tester.tap(find.text('Sedang (8)'));
      await pumpFrame(tester);
      expect(find.text('0/4 Pasang'), findsOneWidget);

      // Switch theme to Hewan Lucu
      await tester.ensureVisible(find.text('Hewan Lucu'));
      await tester.tap(find.text('Hewan Lucu'));
      await pumpFrame(tester);
      expect(find.text('0/4 Pasang'), findsOneWidget);

      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Dapur Cilik: free cooking Nasi Goreng, Pizza, Jus Buah, and Mie Baso Sohun',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final controller = AppController(
        speech: SilentSpeechService(),
        injectedPrefs: prefs,
      );
      await controller.loadFromDevice();
      await controller.createProfile(name: 'Nadia', ageBand: '4-5 tahun');

      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(PustakaCilikApp(controller: controller));
      await pumpFrame(tester);

      await tester.ensureVisible(find.text('Dapur Cilik'));
      await tester.tap(find.text('Dapur Cilik'));
      await tester.pumpAndSettle();

      expect(find.text('Dapur Cilik'), findsWidgets);
      expect(find.text('Nasi Goreng Ceria'), findsOneWidget);

      // Add Nasi & Telur, then stir 4 times until served
      await tester.ensureVisible(find.text('Nasi'));
      await tester.tap(find.text('Nasi'));
      await pumpFrame(tester);
      await tester.tap(find.text('Telur'));
      await pumpFrame(tester);

      for (var i = 0; i < 4; i++) {
        final cookBtn = find.textContaining('Aduk-Aduk!');
        await tester.ensureVisible(cookBtn);
        await tester.tap(cookBtn);
        await pumpFrame(tester);
      }
      expect(find.text('Siap Disajikan!'), findsOneWidget);
      expect(find.text('1 Hidangan'), findsOneWidget);

      // Switch to Pizza, Jus Buah, and Mie Baso Sohun
      await tester.ensureVisible(find.text('Pizza'));
      await tester.tap(find.text('Pizza'));
      await pumpFrame(tester);
      expect(find.text('Pizza / Roti Isi'), findsOneWidget);

      await tester.ensureVisible(find.text('Jus Buah'));
      await tester.tap(find.text('Jus Buah'));
      await pumpFrame(tester);
      expect(find.text('Jus Buah Segar'), findsOneWidget);

      await tester.ensureVisible(find.text('Mie Baso'));
      await tester.tap(find.text('Mie Baso'));
      await pumpFrame(tester);
      expect(find.text('Mie Baso Sohun'), findsOneWidget);
      expect(find.text('Sohun'), findsOneWidget);
      expect(find.text('Bakso'), findsOneWidget);

      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Rumah Pintar: toggles Lampu/TV/Kipas and answers Tebak Alatnya quiz',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final controller = AppController(
        speech: SilentSpeechService(),
        injectedPrefs: prefs,
      );
      await controller.loadFromDevice();
      await controller.createProfile(name: 'Salsa', ageBand: '4-5 tahun');

      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(PustakaCilikApp(controller: controller));
      await pumpFrame(tester);

      await tester.ensureVisible(find.text('Rumah Pintar'));
      await tester.tap(find.text('Rumah Pintar'));
      await tester.pumpAndSettle();

      expect(find.text('Rumah Pintar'), findsWidgets);
      expect(find.text('Status: MATI'), findsOneWidget);

      // Turn on Lampu via Saklar Dinding
      final plug = find.byKey(const ValueKey('power-plug'));
      final outlet = find.byKey(const ValueKey('power-outlet'));
      await tester.ensureVisible(plug);
      await tester.drag(plug, tester.getCenter(outlet) - tester.getCenter(plug));
      await pumpFrame(tester);
      await tester.ensureVisible(find.text('Tekan Saklar Dinding'));
      await tester.tap(find.text('Tekan Saklar Dinding'));
      await pumpFrame(tester);
      expect(find.text('Status: NYALA'), findsOneWidget);

      // Switch to Televisi & Kipas Angin
      await tester.ensureVisible(find.text('Televisi (TV)'));
      await tester.tap(find.text('Televisi (TV)'));
      await pumpFrame(tester);
      expect(find.text('Tekan Remot TV'), findsOneWidget);

      await tester.ensureVisible(find.text('Kipas Angin'));
      await tester.tap(find.text('Kipas Angin'));
      await pumpFrame(tester);
      expect(find.text('Tekan Tombol Kipas'), findsOneWidget);

      // Switch to Tebak Alatnya quiz mode and answer Lampu -> Saklar Dinding
      await tester.ensureVisible(find.text('Tebak Alatnya!'));
      await tester.tap(find.text('Tebak Alatnya!'));
      await pumpFrame(tester);
      await tester.ensureVisible(find.text('Saklar Dinding'));
      await tester.tap(find.text('Saklar Dinding'));
      await pumpFrame(tester);
      expect(find.text('1 Bintang'), findsOneWidget);
      expect(find.text('Soal Berikutnya'), findsOneWidget);

      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Lab Koding Cilik: runs Jalan Panah sequence, answers Kalau-Maka, and opens Cari Bug',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final controller = AppController(
        speech: SilentSpeechService(),
        injectedPrefs: prefs,
      );
      await controller.loadFromDevice();
      await controller.createProfile(name: 'Fajar', ageBand: '5-6 tahun');

      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(PustakaCilikApp(controller: controller));
      await pumpFrame(tester);

      await tester.ensureVisible(find.text('Lab Koding'));
      await tester.tap(find.text('Lab Koding'));
      await tester.pumpAndSettle();

      expect(find.text('Lab Koding Cilik'), findsWidgets);
      expect(find.text('Level 1: Jalan Lurus'), findsOneWidget);

      // Add 2 Right arrows and run!
      await tester.ensureVisible(find.text('Kanan'));
      await tester.tap(find.text('Kanan'));
      await pumpFrame(tester);
      await tester.tap(find.text('Kanan'));
      await pumpFrame(tester);

      await tester.ensureVisible(find.text('Jalankan ▶'));
      await tester.tap(find.text('Jalankan ▶'));
      await tester.pump(const Duration(milliseconds: 1100));
      expect(find.text('1 Bintang'), findsOneWidget);
      expect(find.text('Level Berikutnya'), findsOneWidget);

      // Switch to Kalau–Maka and answer Merah -> Bus Berhenti
      await tester.ensureVisible(find.text('Kalau–Maka'));
      await tester.tap(find.text('Kalau–Maka'));
      await pumpFrame(tester);
      await tester.ensureVisible(find.text('Bus Berhenti'));
      await tester.tap(find.text('Bus Berhenti'));
      await pumpFrame(tester);
      expect(find.text('2 Bintang'), findsOneWidget);

      // Switch to Cari Bug tab
      await tester.ensureVisible(find.text('Cari Bug'));
      await tester.tap(find.text('Cari Bug'));
      await pumpFrame(tester);
      expect(find.text('Bug 1: Panah Salah Arah'), findsOneWidget);

      expect(tester.takeException(), isNull);
    },
  );
}
