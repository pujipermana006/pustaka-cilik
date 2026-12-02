import 'dart:math' as math;
import 'dart:ui';

/// Kanvas virtual tempat semua gambar mewarnai didefinisikan (rasio 4:3).
const double kColoringCanvasWidth = 400;
const double kColoringCanvasHeight = 300;

enum ColoringCategory { scenery, character, bus }

class CrayonColor {
  const CrayonColor(this.name, this.color);

  final String name;
  final Color color;
}

/// Krayon ramah anak dengan nama warna Bahasa Indonesia.
class Crayons {
  static const merah = CrayonColor('Merah', Color(0xFFE53935));
  static const oranye = CrayonColor('Oranye', Color(0xFFFF8F1F));
  static const kuning = CrayonColor('Kuning', Color(0xFFFFD43B));
  static const hijauMuda = CrayonColor('Hijau Muda', Color(0xFF9BD770));
  static const hijau = CrayonColor('Hijau', Color(0xFF2E9E5B));
  static const biruMuda = CrayonColor('Biru Muda', Color(0xFF8FD3F5));
  static const biru = CrayonColor('Biru', Color(0xFF2F6FE0));
  static const ungu = CrayonColor('Ungu', Color(0xFF8E5BD8));
  static const merahMuda = CrayonColor('Merah Muda', Color(0xFFFF8FB8));
  static const cokelat = CrayonColor('Cokelat', Color(0xFF8D5524));
  static const krem = CrayonColor('Krem', Color(0xFFF6D7A7));
  static const abuAbu = CrayonColor('Abu-abu', Color(0xFF9AA3AB));
  static const hitam = CrayonColor('Hitam', Color(0xFF2B2B2B));
  static const putih = CrayonColor('Putih', Color(0xFFFFFFFF));

  static const all = <CrayonColor>[
    merah,
    oranye,
    kuning,
    hijauMuda,
    hijau,
    biruMuda,
    biru,
    ungu,
    merahMuda,
    cokelat,
    krem,
    abuAbu,
    hitam,
    putih,
  ];
}

/// Satu bagian gambar yang bisa diketuk dan diisi warna.
class ColoringRegion {
  ColoringRegion({
    required this.id,
    required this.label,
    required this.path,
    required this.suggested,
  });

  final String id;
  final String label;
  final Path path;
  final CrayonColor suggested;
}

class ColoringPage {
  ColoringPage({
    required this.id,
    required this.title,
    required this.category,
    required this.prompt,
    required this.regions,
    Path? details,
    this.audioKey,
    this.badgeText,
    this.badgeCenter,
  }) : details = details ?? Path();

  final String id;
  final String title;
  final ColoringCategory category;

  /// Kalimat ajakan yang dibacakan Tarsius saat halaman dibuka.
  final String prompt;

  /// Urutan = urutan lukis. Bagian terakhir berada paling atas.
  final List<ColoringRegion> regions;

  /// Garis hiasan (tidak bisa diwarnai) yang digambar di atas semua bagian.
  final Path details;

  /// Opsional: kunci audio MP3 khusus (misalnya `bus_tayo`).
  final String? audioKey;

  /// Opsional: nomor/teks papan bus yang digambar di kanvas.
  final String? badgeText;
  final Offset? badgeCenter;

  /// Mencari bagian paling atas yang memuat titik (dalam koordinat virtual).
  ColoringRegion? hitTest(Offset point) {
    for (var i = regions.length - 1; i >= 0; i--) {
      if (regions[i].path.contains(point)) return regions[i];
    }
    return null;
  }
}

// ---------------------------------------------------------------------------
// Helper bentuk
// ---------------------------------------------------------------------------

Path _rect(double l, double t, double w, double h) =>
    Path()..addRect(Rect.fromLTWH(l, t, w, h));

Path _rrect(double l, double t, double w, double h, double r) => Path()
  ..addRRect(RRect.fromRectAndRadius(Rect.fromLTWH(l, t, w, h), Radius.circular(r)));

Path _circle(double cx, double cy, double r) =>
    Path()..addOval(Rect.fromCircle(center: Offset(cx, cy), radius: r));

Path _oval(double cx, double cy, double w, double h) => Path()
  ..addOval(Rect.fromCenter(center: Offset(cx, cy), width: w, height: h));

Path _poly(List<double> xy) {
  final points = <Offset>[
    for (var i = 0; i + 1 < xy.length; i += 2) Offset(xy[i], xy[i + 1]),
  ];
  return Path()..addPolygon(points, true);
}

Path _union(List<Path> paths) =>
    paths.reduce((a, b) => Path.combine(PathOperation.union, a, b));

Path _intersect(Path a, Path b) => Path.combine(PathOperation.intersect, a, b);

Path _difference(Path a, Path b) =>
    Path.combine(PathOperation.difference, a, b);

Path _cloud(double cx, double cy, double s) => _union([
      _circle(cx - 24 * s, cy + 4 * s, 18 * s),
      _circle(cx, cy - 6 * s, 24 * s),
      _circle(cx + 24 * s, cy + 4 * s, 18 * s),
      _rrect(cx - 40 * s, cy + 2 * s, 80 * s, 20 * s, 10 * s),
    ]);

Path _star(double cx, double cy, double outer, double inner, int points) {
  final xy = <double>[];
  for (var i = 0; i < points * 2; i++) {
    final r = i.isEven ? outer : inner;
    final a = -math.pi / 2 + i * math.pi / points;
    xy
      ..add(cx + r * math.cos(a))
      ..add(cy + r * math.sin(a));
  }
  return _poly(xy);
}

Path _petals(double cx, double cy, double petalR, double dist, int count) =>
    _union([
      for (var i = 0; i < count; i++)
        _circle(
          cx + dist * math.cos(2 * math.pi * i / count),
          cy + dist * math.sin(2 * math.pi * i / count),
          petalR,
        ),
    ]);

/// Daun lancip dari titik [a] ke [b] dengan lebar tengah [width].
Path _leaf(Offset a, Offset b, double width) {
  final mid = (a + b) / 2;
  final dir = b - a;
  final len = dir.distance;
  final normal = Offset(-dir.dy / len, dir.dx / len) * width;
  final c1 = mid + normal;
  final c2 = mid - normal;
  return Path()
    ..moveTo(a.dx, a.dy)
    ..quadraticBezierTo(c1.dx, c1.dy, b.dx, b.dy)
    ..quadraticBezierTo(c2.dx, c2.dy, a.dx, a.dy)
    ..close();
}

Path _ring(double cx, double cy, double outer, double inner, double cutY) =>
    _intersect(
      _difference(_circle(cx, cy, outer), _circle(cx, cy, inner)),
      _rect(0, 0, kColoringCanvasWidth, cutY),
    );

Path _seaweed(double x) => Path()
  ..moveTo(x - 10, 300)
  ..quadraticBezierTo(x - 30, 250, x - 5, 210)
  ..quadraticBezierTo(x + 15, 170, x - 5, 130)
  ..lineTo(x + 8, 128)
  ..quadraticBezierTo(x + 30, 170, x + 8, 212)
  ..quadraticBezierTo(x - 15, 250, x + 8, 300)
  ..close();

void _sunRays(Path p, double cx, double cy, double r1, double r2) {
  for (var i = 0; i < 8; i++) {
    final a = i * math.pi / 4;
    p
      ..moveTo(cx + r1 * math.cos(a), cy + r1 * math.sin(a))
      ..lineTo(cx + r2 * math.cos(a), cy + r2 * math.sin(a));
  }
}

void _sprout(Path p, double x, double y) {
  p
    ..moveTo(x - 5, y - 8)
    ..lineTo(x, y)
    ..lineTo(x + 5, y - 8)
    ..moveTo(x, y)
    ..lineTo(x, y - 10);
}

ColoringRegion _r(String id, String label, Path path, CrayonColor suggested) =>
    ColoringRegion(id: id, label: label, path: path, suggested: suggested);

// ---------------------------------------------------------------------------
// Katalog halaman mewarnai
// ---------------------------------------------------------------------------

class ColoringCatalog {
  static final List<ColoringPage> pages = [
    _mountainRiceField(),
    _beach(),
    _rainbowGarden(),
    _tarsius(),
    _cat(),
    _clownfish(),
    _busTayo(),
    _busLani(),
    _busRogi(),
    _busGani(),
  ];

  static List<ColoringPage> byCategory(ColoringCategory category) =>
      pages.where((p) => p.category == category).toList();

  // ------------------------- PEMANDANGAN -------------------------

  static ColoringPage _mountainRiceField() {
    final details = Path();
    _sunRays(details, 335, 62, 36, 48);
    for (final pt in const [
      [30.0, 250.0], [70.0, 275.0], [110.0, 240.0], [130.0, 285.0],
      [280.0, 280.0], [320.0, 285.0], [370.0, 270.0], [90.0, 215.0],
    ]) {
      _sprout(details, pt[0], pt[1]);
    }

    return ColoringPage(
      id: 'gunung_sawah',
      title: 'Gunung & Sawah',
      category: ColoringCategory.scenery,
      prompt: 'Ayo warnai gunung, sawah, dan rumah di desa!',
      details: details,
      regions: [
        _r('langit', 'Langit', _rect(0, 0, 400, 300), Crayons.biruMuda),
        _r('matahari', 'Matahari', _circle(335, 62, 28), Crayons.kuning),
        _r('awan', 'Awan', _cloud(115, 62, 1), Crayons.putih),
        _r('gunung_kiri', 'Gunung kiri', _poly([0, 215, 120, 72, 240, 215]),
            Crayons.hijau),
        _r('gunung_kanan', 'Gunung kanan',
            _poly([160, 215, 280, 96, 400, 215]), Crayons.ungu),
        _r(
          'sawah',
          'Sawah',
          Path()
            ..moveTo(0, 205)
            ..quadraticBezierTo(200, 175, 400, 205)
            ..lineTo(400, 300)
            ..lineTo(0, 300)
            ..close(),
          Crayons.hijauMuda,
        ),
        _r(
          'sungai',
          'Sungai',
          Path()
            ..moveTo(196, 193)
            ..lineTo(206, 193)
            ..cubicTo(250, 230, 225, 265, 262, 300)
            ..lineTo(150, 300)
            ..cubicTo(190, 262, 225, 232, 196, 193)
            ..close(),
          Crayons.biru,
        ),
        _r('pohon_batang', 'Batang pohon', _rect(50, 205, 14, 48),
            Crayons.cokelat),
        _r(
          'pohon_daun',
          'Daun pohon',
          _union([
            _circle(57, 186, 26),
            _circle(37, 200, 18),
            _circle(77, 200, 18),
          ]),
          Crayons.hijau,
        ),
        _r('rumah_dinding', 'Dinding rumah', _rect(292, 214, 72, 48),
            Crayons.krem),
        _r('rumah_atap', 'Atap rumah', _poly([282, 218, 328, 176, 374, 218]),
            Crayons.merah),
        _r('rumah_pintu', 'Pintu', _rrect(318, 232, 20, 30, 4),
            Crayons.cokelat),
        _r('rumah_jendela', 'Jendela', _rect(298, 226, 14, 14),
            Crayons.kuning),
        _r('rumah_jendela2', 'Jendela kanan', _rect(344, 226, 14, 14),
            Crayons.kuning),
      ],
    );
  }

  static ColoringPage _beach() {
    final sea = Path()..moveTo(0, 150);
    for (var x = 0.0; x < 400; x += 50) {
      sea.quadraticBezierTo(x + 25, 140, x + 50, 150);
    }
    sea
      ..lineTo(400, 300)
      ..lineTo(0, 300)
      ..close();

    final palmLeaves = _union([
      for (final end in const [
        Offset(300, 152),
        Offset(310, 112),
        Offset(352, 92),
        Offset(398, 112),
        Offset(408, 160),
      ])
        _leaf(const Offset(356, 140), end, 14),
    ]);

    final details = Path();
    _sunRays(details, 70, 60, 36, 48);
    details
      // Tiang perahu
      ..moveTo(245, 104)
      ..lineTo(245, 178)
      // Ombak kecil
      ..moveTo(30, 185)
      ..quadraticBezierTo(42, 177, 54, 185)
      ..moveTo(120, 170)
      ..quadraticBezierTo(132, 162, 144, 170)
      ..moveTo(300, 195)
      ..quadraticBezierTo(312, 187, 324, 195)
      // Pegangan ember
      ..moveTo(150, 250)
      ..quadraticBezierTo(165, 228, 180, 250);

    return ColoringPage(
      id: 'pantai',
      title: 'Pantai Nusantara',
      category: ColoringCategory.scenery,
      prompt: 'Ayo warnai laut, pasir, perahu, dan pohon kelapa!',
      details: details,
      regions: [
        _r('langit', 'Langit', _rect(0, 0, 400, 300), Crayons.biruMuda),
        _r('matahari', 'Matahari', _circle(70, 60, 28), Crayons.kuning),
        _r('awan', 'Awan', _cloud(220, 55, 0.9), Crayons.putih),
        _r('laut', 'Laut', sea, Crayons.biru),
        _r(
          'pasir',
          'Pasir',
          Path()
            ..moveTo(0, 235)
            ..cubicTo(120, 205, 260, 250, 400, 215)
            ..lineTo(400, 300)
            ..lineTo(0, 300)
            ..close(),
          Crayons.krem,
        ),
        _r('layar_kiri', 'Layar kiri', _poly([241, 112, 241, 174, 208, 174]),
            Crayons.putih),
        _r('layar_kanan', 'Layar kanan',
            _poly([249, 106, 249, 174, 292, 174]), Crayons.kuning),
        _r(
          'perahu',
          'Perahu',
          Path()
            ..moveTo(195, 178)
            ..lineTo(295, 178)
            ..quadraticBezierTo(285, 200, 265, 202)
            ..lineTo(225, 202)
            ..quadraticBezierTo(205, 200, 195, 178)
            ..close(),
          Crayons.merah,
        ),
        _r(
          'kelapa_batang',
          'Batang kelapa',
          Path()
            ..moveTo(330, 268)
            ..quadraticBezierTo(320, 200, 350, 140)
            ..lineTo(362, 144)
            ..quadraticBezierTo(336, 200, 346, 268)
            ..close(),
          Crayons.cokelat,
        ),
        _r('kelapa_daun', 'Daun kelapa', palmLeaves, Crayons.hijau),
        _r('kelapa_buah', 'Buah kelapa',
            _union([_circle(349, 150, 7), _circle(363, 152, 7)]),
            Crayons.oranye),
        _r('bintang_laut', 'Bintang laut', _star(90, 262, 18, 8, 5),
            Crayons.oranye),
        _r('ember', 'Ember pasir', _poly([150, 250, 180, 250, 175, 280, 155, 280]),
            Crayons.merahMuda),
      ],
    );
  }

  static ColoringPage _rainbowGarden() {
    final stemsAndLeaves = _union([
      _rect(77, 240, 6, 60),
      _rect(197, 253, 6, 47),
      _rect(317, 236, 6, 64),
      _leaf(const Offset(80, 275), const Offset(58, 262), 7),
      _leaf(const Offset(200, 285), const Offset(222, 272), 7),
      _leaf(const Offset(320, 270), const Offset(298, 258), 7),
    ]);

    final details = Path()
      // Antena kupu-kupu
      ..moveTo(256, 108)
      ..quadraticBezierTo(250, 92, 242, 90)
      ..moveTo(260, 108)
      ..quadraticBezierTo(266, 92, 274, 90);

    return ColoringPage(
      id: 'taman_pelangi',
      title: 'Taman Pelangi',
      category: ColoringCategory.scenery,
      prompt: 'Ayo warnai pelangi, bunga, dan kupu-kupu di taman!',
      details: details,
      regions: [
        _r('langit', 'Langit', _rect(0, 0, 400, 300), Crayons.biruMuda),
        _r('pelangi_1', 'Pelangi merah', _ring(200, 215, 170, 150, 215),
            Crayons.merah),
        _r('pelangi_2', 'Pelangi kuning', _ring(200, 215, 150, 130, 215),
            Crayons.kuning),
        _r('pelangi_3', 'Pelangi hijau', _ring(200, 215, 130, 110, 215),
            Crayons.hijau),
        _r('pelangi_4', 'Pelangi biru', _ring(200, 215, 110, 90, 215),
            Crayons.biru),
        _r('awan_kiri', 'Awan kiri', _cloud(42, 190, 0.85), Crayons.putih),
        _r('awan_kanan', 'Awan kanan', _cloud(358, 190, 0.85), Crayons.putih),
        _r(
          'rumput',
          'Rumput',
          Path()
            ..moveTo(0, 215)
            ..quadraticBezierTo(100, 192, 200, 212)
            ..quadraticBezierTo(300, 232, 400, 205)
            ..lineTo(400, 300)
            ..lineTo(0, 300)
            ..close(),
          Crayons.hijauMuda,
        ),
        _r('batang_bunga', 'Batang & daun bunga', stemsAndLeaves,
            Crayons.hijau),
        _r('bunga1_kelopak', 'Kelopak bunga kiri', _petals(80, 232, 11, 13, 6),
            Crayons.merahMuda),
        _r('bunga1_tengah', 'Tengah bunga kiri', _circle(80, 232, 8),
            Crayons.kuning),
        _r('bunga2_kelopak', 'Kelopak bunga tengah',
            _petals(200, 245, 11, 13, 5), Crayons.ungu),
        _r('bunga2_tengah', 'Tengah bunga tengah', _circle(200, 245, 8),
            Crayons.kuning),
        _r('bunga3_kelopak', 'Kelopak bunga kanan',
            _petals(320, 228, 11, 13, 6), Crayons.oranye),
        _r('bunga3_tengah', 'Tengah bunga kanan', _circle(320, 228, 8),
            Crayons.kuning),
        _r(
          'kupu_sayap',
          'Sayap kupu-kupu',
          _union([
            _oval(244, 116, 26, 30),
            _oval(272, 116, 26, 30),
            _oval(247, 138, 18, 20),
            _oval(269, 138, 18, 20),
          ]),
          Crayons.oranye,
        ),
        _r('kupu_badan', 'Badan kupu-kupu', _oval(258, 126, 7, 38),
            Crayons.hitam),
      ],
    );
  }

  // ------------------------- KARAKTER -------------------------

  static ColoringPage _tarsius() {
    final details = Path()
      // Senyum
      ..moveTo(188, 157)
      ..quadraticBezierTo(200, 167, 212, 157)
      // Telinga dalam
      ..addOval(Rect.fromCircle(center: const Offset(150, 85), radius: 11))
      ..addOval(Rect.fromCircle(center: const Offset(250, 85), radius: 11))
      // Kilau mata
      ..addOval(Rect.fromCircle(center: const Offset(180, 115), radius: 3))
      ..addOval(Rect.fromCircle(center: const Offset(228, 115), radius: 3));

    return ColoringPage(
      id: 'tarsius',
      title: 'Tarsius Kecil',
      category: ColoringCategory.character,
      prompt: 'Ini aku, Tarsius! Ayo beri warna pada badanku!',
      details: details,
      regions: [
        _r('latar', 'Latar belakang', _rect(0, 0, 400, 300), Crayons.hijauMuda),
        _r(
          'ekor',
          'Ekor',
          Path()
            ..moveTo(250, 228)
            ..cubicTo(320, 228, 340, 170, 310, 120)
            ..lineTo(321, 115)
            ..cubicTo(355, 175, 330, 246, 250, 246)
            ..close(),
          Crayons.cokelat,
        ),
        _r('dahan', 'Dahan pohon', _rrect(40, 240, 320, 20, 10),
            Crayons.cokelat),
        _r('badan', 'Badan', _oval(200, 200, 110, 100), Crayons.krem),
        _r('perut', 'Perut', _oval(200, 212, 60, 60), Crayons.putih),
        _r('telinga_kiri', 'Telinga kiri', _circle(150, 85, 22),
            Crayons.krem),
        _r('telinga_kanan', 'Telinga kanan', _circle(250, 85, 22),
            Crayons.krem),
        _r('kepala', 'Kepala', _circle(200, 120, 60), Crayons.krem),
        _r('mata_kiri', 'Mata kiri', _circle(176, 118, 22), Crayons.kuning),
        _r('mata_kanan', 'Mata kanan', _circle(224, 118, 22), Crayons.kuning),
        _r('pupil_kiri', 'Bola mata kiri', _circle(176, 120, 11),
            Crayons.hitam),
        _r('pupil_kanan', 'Bola mata kanan', _circle(224, 120, 11),
            Crayons.hitam),
        _r('hidung', 'Hidung', _oval(200, 146, 12, 8), Crayons.merahMuda),
        _r('tangan_kiri', 'Tangan kiri', _oval(165, 242, 28, 16),
            Crayons.krem),
        _r('tangan_kanan', 'Tangan kanan', _oval(235, 242, 28, 16),
            Crayons.krem),
      ],
    );
  }

  static ColoringPage _cat() {
    final details = Path()
      // Kumis
      ..moveTo(180, 136)
      ..lineTo(150, 130)
      ..moveTo(180, 141)
      ..lineTo(150, 144)
      ..moveTo(220, 136)
      ..lineTo(250, 130)
      ..moveTo(220, 141)
      ..lineTo(250, 144)
      // Mulut
      ..moveTo(200, 138)
      ..lineTo(200, 145)
      ..moveTo(190, 147)
      ..quadraticBezierTo(195, 151, 200, 145)
      ..quadraticBezierTo(205, 151, 210, 147)
      // Belang di badan
      ..moveTo(150, 215)
      ..quadraticBezierTo(162, 222, 158, 236)
      ..moveTo(250, 215)
      ..quadraticBezierTo(238, 222, 242, 236)
      ..moveTo(196, 195)
      ..lineTo(204, 195)
      ..moveTo(194, 205)
      ..lineTo(206, 205);

    return ColoringPage(
      id: 'kucing',
      title: 'Kucing Belang',
      category: ColoringCategory.character,
      prompt: 'Meong! Ayo warnai kucing belang yang lucu!',
      details: details,
      regions: [
        _r('latar', 'Latar belakang', _rect(0, 0, 400, 300), Crayons.merahMuda),
        _r(
          'ekor',
          'Ekor',
          Path()
            ..moveTo(250, 250)
            ..cubicTo(320, 250, 330, 200, 300, 170)
            ..lineTo(312, 162)
            ..cubicTo(345, 205, 330, 266, 250, 266)
            ..close(),
          Crayons.oranye,
        ),
        _r('badan', 'Badan', _oval(200, 225, 120, 100), Crayons.oranye),
        _r('telinga_kiri', 'Telinga kiri', _poly([138, 98, 150, 38, 188, 72]),
            Crayons.oranye),
        _r('telinga_kanan', 'Telinga kanan',
            _poly([262, 98, 250, 38, 212, 72]), Crayons.oranye),
        _r('telinga_dalam_kiri', 'Telinga dalam kiri',
            _poly([150, 84, 155, 54, 174, 72]), Crayons.merahMuda),
        _r('telinga_dalam_kanan', 'Telinga dalam kanan',
            _poly([250, 84, 245, 54, 226, 72]), Crayons.merahMuda),
        _r('kepala', 'Kepala', _oval(200, 115, 130, 105), Crayons.oranye),
        _r('mata_kiri', 'Mata kiri', _oval(175, 108, 24, 28), Crayons.hijauMuda),
        _r('mata_kanan', 'Mata kanan', _oval(225, 108, 24, 28),
            Crayons.hijauMuda),
        _r('pupil_kiri', 'Bola mata kiri', _oval(175, 110, 8, 18),
            Crayons.hitam),
        _r('pupil_kanan', 'Bola mata kanan', _oval(225, 110, 8, 18),
            Crayons.hitam),
        _r('hidung', 'Hidung', _poly([192, 129, 208, 129, 200, 138]),
            Crayons.merahMuda),
        _r('kalung', 'Kalung', _rrect(156, 160, 88, 12, 6), Crayons.biru),
        _r('lonceng', 'Lonceng', _circle(200, 180, 8), Crayons.kuning),
        _r('kaki_kiri', 'Kaki kiri', _oval(172, 270, 32, 18), Crayons.putih),
        _r('kaki_kanan', 'Kaki kanan', _oval(228, 270, 32, 18), Crayons.putih),
      ],
    );
  }

  static ColoringPage _clownfish() {
    final body = _oval(210, 150, 220, 130);
    final details = Path()
      // Mulut
      ..moveTo(306, 168)
      ..quadraticBezierTo(314, 174, 320, 166)
      // Garis sirip ekor
      ..moveTo(70, 120)
      ..lineTo(100, 145)
      ..moveTo(70, 180)
      ..lineTo(100, 155);

    return ColoringPage(
      id: 'ikan_badut',
      title: 'Ikan Badut',
      category: ColoringCategory.character,
      prompt: 'Blub blub! Ayo warnai ikan badut di laut!',
      details: details,
      regions: [
        _r('laut', 'Air laut', _rect(0, 0, 400, 300), Crayons.biruMuda),
        _r('rumput_laut_kiri', 'Rumput laut kiri', _seaweed(40), Crayons.hijau),
        _r('rumput_laut_kanan', 'Rumput laut kanan', _seaweed(365),
            Crayons.hijau),
        _r(
          'pasir',
          'Pasir laut',
          Path()
            ..moveTo(0, 272)
            ..quadraticBezierTo(200, 250, 400, 272)
            ..lineTo(400, 300)
            ..lineTo(0, 300)
            ..close(),
          Crayons.krem,
        ),
        _r(
          'ekor',
          'Ekor',
          Path()
            ..moveTo(115, 150)
            ..lineTo(55, 100)
            ..quadraticBezierTo(72, 150, 55, 200)
            ..close(),
          Crayons.oranye,
        ),
        _r(
          'sirip_atas',
          'Sirip atas',
          Path()
            ..moveTo(165, 96)
            ..quadraticBezierTo(210, 40, 258, 94)
            ..close(),
          Crayons.oranye,
        ),
        _r(
          'sirip_bawah',
          'Sirip bawah',
          Path()
            ..moveTo(182, 205)
            ..quadraticBezierTo(205, 248, 238, 205)
            ..close(),
          Crayons.oranye,
        ),
        _r('badan', 'Badan', body, Crayons.oranye),
        _r('belang_1', 'Belang kiri', _intersect(body, _oval(160, 150, 26, 150)),
            Crayons.putih),
        _r('belang_2', 'Belang kanan',
            _intersect(body, _oval(252, 150, 26, 150)), Crayons.putih),
        _r('sirip_samping', 'Sirip samping', _oval(205, 168, 38, 22),
            Crayons.oranye),
        _r('mata', 'Mata', _circle(285, 135, 14), Crayons.putih),
        _r('pupil', 'Bola mata', _circle(288, 135, 7), Crayons.hitam),
        _r(
          'gelembung',
          'Gelembung',
          _union([
            _circle(335, 82, 9),
            _circle(352, 56, 6),
            _circle(362, 34, 4),
          ]),
          Crayons.putih,
        ),
      ],
    );
  }

  // ------------------------- BUS TAYO & TEMAN -------------------------

  static ColoringPage _busPage({
    required String id,
    required String title,
    required String number,
    required String audioKey,
    required String prompt,
    required CrayonColor bodyColor,
    required CrayonColor stripeColor,
    bool hasEyelashes = false,
    bool hasSportyBrows = false,
  }) {
    final body = Path()
      ..addRRect(
        RRect.fromRectAndCorners(
          const Rect.fromLTWH(56, 86, 288, 152),
          topLeft: const Radius.circular(42),
          topRight: const Radius.circular(30),
          bottomLeft: const Radius.circular(18),
          bottomRight: const Radius.circular(18),
        ),
      );

    final details = Path();
    _sunRays(details, 346, 44, 24, 33);

    // Garis putus-putus jalan
    for (double x = 18; x < 380; x += 56) {
      details
        ..moveTo(x, 274)
        ..lineTo(x + 28, 274);
    }

    // Spion samping depan
    details
      ..addRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(38, 126, 12, 28),
          const Radius.circular(5),
        ),
      )
      ..moveTo(50, 140)
      ..lineTo(58, 140);

    // Senyum ceria di hidung bus
    details
      ..moveTo(86, 198)
      ..quadraticBezierTo(116, 214, 146, 198);

    // Bulu mata lucu untuk Lani
    if (hasEyelashes) {
      for (final cx in const [100.0, 134.0]) {
        details
          ..moveTo(cx - 8, 126)
          ..lineTo(cx - 13, 120)
          ..moveTo(cx + 8, 126)
          ..lineTo(cx + 13, 120);
      }
    }

    // Alis lincah untuk Rogi
    if (hasSportyBrows) {
      details
        ..moveTo(88, 120)
        ..lineTo(108, 124)
        ..moveTo(126, 124)
        ..lineTo(146, 120);
    }

    return ColoringPage(
      id: id,
      title: title,
      category: ColoringCategory.bus,
      prompt: prompt,
      audioKey: audioKey,
      badgeText: number,
      badgeCenter: const Offset(200, 74),
      details: details,
      regions: [
        _r('langit', 'Langit', _rect(0, 0, 400, 238), Crayons.biruMuda),
        _r('matahari', 'Matahari', _circle(346, 44, 19), Crayons.kuning),
        _r('awan', 'Awan', _cloud(86, 44, 0.72), Crayons.putih),
        _r('jalan', 'Jalan', _rect(0, 238, 400, 62), Crayons.abuAbu),
        _r('atap', 'Papan nomor', _rrect(144, 60, 112, 28, 10), Crayons.putih),
        _r('badan', 'Badan bus', body, bodyColor),
        _r(
          'garis',
          'Garis bus',
          _intersect(body, _rect(56, 184, 288, 26)),
          stripeColor,
        ),
        _r('kaca_depan', 'Kaca depan', _rrect(72, 104, 88, 68, 14),
            Crayons.biruMuda),
        _r('mata_kiri', 'Mata kiri', _circle(100, 138, 12), Crayons.putih),
        _r('pupil_kiri', 'Bola mata kiri', _circle(98, 139, 6), Crayons.hitam),
        _r('mata_kanan', 'Mata kanan', _circle(134, 138, 12), Crayons.putih),
        _r('pupil_kanan', 'Bola mata kanan', _circle(132, 139, 6),
            Crayons.hitam),
        _r('kaca_tengah', 'Kaca tengah', _rrect(176, 108, 70, 58, 10),
            Crayons.biruMuda),
        _r('kaca_belakang', 'Kaca belakang', _rrect(260, 108, 68, 58, 10),
            Crayons.biruMuda),
        _r('lampu_kiri', 'Lampu kiri', _circle(74, 198, 9), Crayons.kuning),
        _r('lampu_kanan', 'Lampu kanan', _circle(158, 198, 9), Crayons.kuning),
        _r('bumper', 'Bumper', _rrect(44, 218, 312, 22, 10), Crayons.abuAbu),
        _r('roda_depan', 'Roda depan', _circle(124, 240, 30), Crayons.hitam),
        _r('velg_depan', 'Velg depan', _circle(124, 240, 13), Crayons.putih),
        _r('roda_belakang', 'Roda belakang', _circle(280, 240, 30),
            Crayons.hitam),
        _r('velg_belakang', 'Velg belakang', _circle(280, 240, 13),
            Crayons.putih),
      ],
    );
  }

  static ColoringPage _busTayo() => _busPage(
        id: 'bus_tayo',
        title: 'Bus Tayo 120',
        number: '120',
        audioKey: 'bus_tayo',
        prompt:
            'Ini Tayo, bus kecil berwarna biru bernomor seratus dua puluh! Ayo warnai Tayo!',
        bodyColor: Crayons.biru,
        stripeColor: Crayons.kuning,
      );

  static ColoringPage _busLani() => _busPage(
        id: 'bus_lani',
        title: 'Bus Lani 02',
        number: '02',
        audioKey: 'bus_lani',
        prompt:
            'Ini Lani, bus kuning yang ramah bernomor nol dua! Ayo warnai Lani!',
        bodyColor: Crayons.kuning,
        stripeColor: Crayons.merahMuda,
        hasEyelashes: true,
      );

  static ColoringPage _busRogi() => _busPage(
        id: 'bus_rogi',
        title: 'Bus Rogi 1000',
        number: '1000',
        audioKey: 'bus_rogi',
        prompt:
            'Ini Rogi, bus hijau yang lincah bernomor seribu! Ayo warnai Rogi!',
        bodyColor: Crayons.hijau,
        stripeColor: Crayons.kuning,
        hasSportyBrows: true,
      );

  static ColoringPage _busGani() => _busPage(
        id: 'bus_gani',
        title: 'Bus Gani 1339',
        number: '1339',
        audioKey: 'bus_gani',
        prompt:
            'Ini Gani, bus merah yang baik hati bernomor seribu tiga ratus tiga puluh sembilan! Ayo warnai Gani!',
        bodyColor: Crayons.merah,
        stripeColor: Crayons.kuning,
      );
}
