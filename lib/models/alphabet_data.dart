import 'package:flutter/material.dart';

enum AlphabetCaseMode {
  upper,
  lower,
  both,
}

class AlphabetLetter {
  const AlphabetLetter({
    required this.key,
    required this.upper,
    required this.lower,
    required this.word,
    required this.icon,
    required this.bgColor,
    required this.accentColor,
    required this.strokeTipUpper,
    required this.strokeTipLower,
  });

  final String key;
  final String upper;
  final String lower;
  final String word;
  final IconData icon;
  final Color bgColor;
  final Color accentColor;
  final String strokeTipUpper;
  final String strokeTipLower;

  bool get isVowel => const {'a', 'i', 'u', 'e', 'o'}.contains(key);

  String displayFor(AlphabetCaseMode mode) {
    switch (mode) {
      case AlphabetCaseMode.upper:
        return upper;
      case AlphabetCaseMode.lower:
        return lower;
      case AlphabetCaseMode.both:
        return '$upper$lower';
    }
  }

  String strokeTipFor(AlphabetCaseMode mode) {
    return mode == AlphabetCaseMode.lower ? strokeTipLower : strokeTipUpper;
  }
}

class AlphabetCatalog {
  static const List<AlphabetLetter> letters = [
    AlphabetLetter(
      key: 'a',
      upper: 'A',
      lower: 'a',
      word: 'Apel',
      icon: Icons.apple_rounded,
      bgColor: Color(0xFFFFE4E6),
      accentColor: Color(0xFFE11D48),
      strokeTipUpper: 'Tarik miring ke kiri, miring ke kanan, lalu garis tengah.',
      strokeTipLower: 'Buat lengkung bulat kecil lalu tarik garis tegak di kanan.',
    ),
    AlphabetLetter(
      key: 'b',
      upper: 'B',
      lower: 'b',
      word: 'Bola',
      icon: Icons.sports_soccer_rounded,
      bgColor: Color(0xFFE6F9EF),
      accentColor: Color(0xFF16A34A),
      strokeTipUpper: 'Tarik garis tegak dari atas ke bawah, lalu dua lengkung ke kanan.',
      strokeTipLower: 'Tarik tiang tinggi dari atas ke bawah, lalu perut bulat ke kanan.',
    ),
    AlphabetLetter(
      key: 'c',
      upper: 'C',
      lower: 'c',
      word: 'Cicak',
      icon: Icons.pest_control_rounded,
      bgColor: Color(0xFFFFF3CD),
      accentColor: Color(0xFFD97706),
      strokeTipUpper: 'Mulai dari kanan atas, lengkungkan lebar ke kiri seperti bulan sabit.',
      strokeTipLower: 'Buat lengkungan kecil terbuka ke kanan seperti bulan sabit.',
    ),
    AlphabetLetter(
      key: 'd',
      upper: 'D',
      lower: 'd',
      word: 'Daun',
      icon: Icons.eco_rounded,
      bgColor: Color(0xFFDCFCE7),
      accentColor: Color(0xFF15803D),
      strokeTipUpper: 'Tarik garis lurus ke bawah lalu buat lengkungan besar ke kanan.',
      strokeTipLower: 'Buat perut bulat ke kiri dulu, lalu tarik tiang tinggi di kanan.',
    ),
    AlphabetLetter(
      key: 'e',
      upper: 'E',
      lower: 'e',
      word: 'Elang',
      icon: Icons.flutter_dash_rounded,
      bgColor: Color(0xFFE0F4FF),
      accentColor: Color(0xFF0284C7),
      strokeTipUpper: 'Tarik garis tegak ke bawah, lalu tiga garis mendatar ke kanan.',
      strokeTipLower: 'Tarik garis pendek ke kanan lalu lengkungkan memutar ke kiri bawah.',
    ),
    AlphabetLetter(
      key: 'f',
      upper: 'F',
      lower: 'f',
      word: 'Foto',
      icon: Icons.photo_camera_rounded,
      bgColor: Color(0xFFEDE9FE),
      accentColor: Color(0xFF7C3AED),
      strokeTipUpper: 'Tarik garis tegak ke bawah, lalu dua garis mendatar di atas dan tengah.',
      strokeTipLower: 'Lengkungkan sedikit di atas seperti tongkat, lalu garis melintang.',
    ),
    AlphabetLetter(
      key: 'g',
      upper: 'G',
      lower: 'g',
      word: 'Gajah',
      icon: Icons.pets_rounded,
      bgColor: Color(0xFFE0F2FE),
      accentColor: Color(0xFF0369A1),
      strokeTipUpper: 'Buat lengkung seperti C, lalu tambahkan garis masuk ke tengah.',
      strokeTipLower: 'Buat bulatan kecil lalu tarik ekor turun melengkung ke kiri.',
    ),
    AlphabetLetter(
      key: 'h',
      upper: 'H',
      lower: 'h',
      word: 'Hujan',
      icon: Icons.water_drop_rounded,
      bgColor: Color(0xFFE0F7FA),
      accentColor: Color(0xFF0096C7),
      strokeTipUpper: 'Buat dua tiang tegak kiri dan kanan, lalu sambungkan di tengah.',
      strokeTipLower: 'Tarik tiang tinggi dari atas ke bawah lalu buat lengkungan ke kanan.',
    ),
    AlphabetLetter(
      key: 'i',
      upper: 'I',
      lower: 'i',
      word: 'Ikan',
      icon: Icons.set_meal_rounded,
      bgColor: Color(0xFFE0F4FF),
      accentColor: Color(0xFF0284C7),
      strokeTipUpper: 'Tarik satu garis tegak lurus dari atas ke bawah.',
      strokeTipLower: 'Tarik garis pendek ke bawah lalu beri satu titik manis di atasnya.',
    ),
    AlphabetLetter(
      key: 'j',
      upper: 'J',
      lower: 'j',
      word: 'Jeruk',
      icon: Icons.brightness_5_rounded,
      bgColor: Color(0xFFFFEFE0),
      accentColor: Color(0xFFEA580C),
      strokeTipUpper: 'Tarik garis turun lalu belok melengkung ke kiri seperti kail.',
      strokeTipLower: 'Tarik garis turun melengkung ke kiri dan beri titik di atas.',
    ),
    AlphabetLetter(
      key: 'k',
      upper: 'K',
      lower: 'k',
      word: 'Kuda',
      icon: Icons.cruelty_free_rounded,
      bgColor: Color(0xFFFFF3CD),
      accentColor: Color(0xFFB45309),
      strokeTipUpper: 'Tarik tiang lurus ke bawah, lalu dua garis miring dari tengah.',
      strokeTipLower: 'Tarik tiang tinggi lalu buat dua garis miring kecil di bagian bawah.',
    ),
    AlphabetLetter(
      key: 'l',
      upper: 'L',
      lower: 'l',
      word: 'Laut',
      icon: Icons.sailing_rounded,
      bgColor: Color(0xFFE0F2FE),
      accentColor: Color(0xFF1D4ED8),
      strokeTipUpper: 'Tarik garis lurus ke bawah lalu belok mendatar ke kanan.',
      strokeTipLower: 'Tarik satu tiang tinggi lurus dari atas ke bawah.',
    ),
    AlphabetLetter(
      key: 'm',
      upper: 'M',
      lower: 'm',
      word: 'Mangga',
      icon: Icons.spa_rounded,
      bgColor: Color(0xFFFFF7CC),
      accentColor: Color(0xFFCA8A04),
      strokeTipUpper: 'Naik turun seperti dua puncak gunung yang tajam.',
      strokeTipLower: 'Tarik garis pendek lalu buat dua lengkungan bukit ke kanan.',
    ),
    AlphabetLetter(
      key: 'n',
      upper: 'N',
      lower: 'n',
      word: 'Nanas',
      icon: Icons.local_florist_rounded,
      bgColor: Color(0xFFFFF3CD),
      accentColor: Color(0xFFD97706),
      strokeTipUpper: 'Tarik tegak ke bawah, miring ke kanan bawah, lalu tegak ke atas.',
      strokeTipLower: 'Tarik garis pendek lalu buat satu lengkungan bukit ke kanan.',
    ),
    AlphabetLetter(
      key: 'o',
      upper: 'O',
      lower: 'o',
      word: 'Ombak',
      icon: Icons.waves_rounded,
      bgColor: Color(0xFFE0F2FE),
      accentColor: Color(0xFF0284C7),
      strokeTipUpper: 'Mulai dari atas, buat lingkaran besar penuh memutar ke kiri.',
      strokeTipLower: 'Buat lingkaran kecil bulat penuh yang bertemu kembali di atas.',
    ),
    AlphabetLetter(
      key: 'p',
      upper: 'P',
      lower: 'p',
      word: 'Pohon',
      icon: Icons.park_rounded,
      bgColor: Color(0xFFE6F9EF),
      accentColor: Color(0xFF15803D),
      strokeTipUpper: 'Tarik garis tegak ke bawah lalu buat satu kepala bulat di kanan atas.',
      strokeTipLower: 'Tarik tiang turun ke bawah garis lalu buat kepala bulat ke kanan.',
    ),
    AlphabetLetter(
      key: 'q',
      upper: 'Q',
      lower: 'q',
      word: 'Quran',
      icon: Icons.menu_book_rounded,
      bgColor: Color(0xFFEDE9FE),
      accentColor: Color(0xFF6D28D9),
      strokeTipUpper: 'Buat lingkaran seperti O, lalu beri ekor miring kecil di kanan bawah.',
      strokeTipLower: 'Buat kepala bulat ke kiri lalu tarik tiang turun di kanan.',
    ),
    AlphabetLetter(
      key: 'r',
      upper: 'R',
      lower: 'r',
      word: 'Rumah',
      icon: Icons.home_rounded,
      bgColor: Color(0xFFFFEFE0),
      accentColor: Color(0xFFEA580C),
      strokeTipUpper: 'Buat seperti huruf P, lalu tambah kaki miring ke kanan bawah.',
      strokeTipLower: 'Tarik garis pendek ke bawah lalu buat lengkung kecil ke kanan atas.',
    ),
    AlphabetLetter(
      key: 's',
      upper: 'S',
      lower: 's',
      word: 'Sapi',
      icon: Icons.agriculture_rounded,
      bgColor: Color(0xFFFFE4EC),
      accentColor: Color(0xFFDB2777),
      strokeTipUpper: 'Lengkungkan ke kiri atas lalu berbelok ke kanan bawah seperti jalan berkelok.',
      strokeTipLower: 'Sama seperti S besar dengan ukuran setengah tinggi.',
    ),
    AlphabetLetter(
      key: 't',
      upper: 'T',
      lower: 't',
      word: 'Topi',
      icon: Icons.checkroom_rounded,
      bgColor: Color(0xFFFFE4E6),
      accentColor: Color(0xFFE11D48),
      strokeTipUpper: 'Tarik garis tegak ke bawah lalu beri atap mendatar di atas.',
      strokeTipLower: 'Tarik garis tegak ke bawah lalu beri garis pendek melintang.',
    ),
    AlphabetLetter(
      key: 'u',
      upper: 'U',
      lower: 'u',
      word: 'Udang',
      icon: Icons.water_rounded,
      bgColor: Color(0xFFE0F7FA),
      accentColor: Color(0xFF0096C7),
      strokeTipUpper: 'Turun dari kiri, lengkungkan di bawah seperti mangkuk, lalu naik ke kanan.',
      strokeTipLower: 'Buat mangkuk kecil lalu tarik garis pendek turun di sisi kanan.',
    ),
    AlphabetLetter(
      key: 'v',
      upper: 'V',
      lower: 'v',
      word: 'Vas',
      icon: Icons.yard_rounded,
      bgColor: Color(0xFFDCFCE7),
      accentColor: Color(0xFF16A34A),
      strokeTipUpper: 'Tarik miring turun ke tengah bawah lalu miring naik ke kanan atas.',
      strokeTipLower: 'Tarik dua garis miring kecil bertemu lancip di bawah.',
    ),
    AlphabetLetter(
      key: 'w',
      upper: 'W',
      lower: 'w',
      word: 'Wortel',
      icon: Icons.eco_rounded,
      bgColor: Color(0xFFFFEFE0),
      accentColor: Color(0xFFEA580C),
      strokeTipUpper: 'Turun naik dua kali seperti huruf V bergandengan.',
      strokeTipLower: 'Turun naik dua kali dengan ukuran kecil yang rapi.',
    ),
    AlphabetLetter(
      key: 'x',
      upper: 'X',
      lower: 'x',
      word: 'Xilofon',
      icon: Icons.music_note_rounded,
      bgColor: Color(0xFFEDE9FE),
      accentColor: Color(0xFF7C3AED),
      strokeTipUpper: 'Buat dua garis miring yang saling menyilang di tengah.',
      strokeTipLower: 'Buat tanda silang kecil di tengah kotak tulis.',
    ),
    AlphabetLetter(
      key: 'y',
      upper: 'Y',
      lower: 'y',
      word: 'Yoyo',
      icon: Icons.toys_rounded,
      bgColor: Color(0xFFFFE4EC),
      accentColor: Color(0xFFDB2777),
      strokeTipUpper: 'Buat bentuk V kecil di atas lalu tarik kaki lurus ke bawah.',
      strokeTipLower: 'Tarik miring kecil ke kanan bawah lalu garis miring panjang ke kiri bawah.',
    ),
    AlphabetLetter(
      key: 'z',
      upper: 'Z',
      lower: 'z',
      word: 'Zebra',
      icon: Icons.star_rounded,
      bgColor: Color(0xFFFFF7CC),
      accentColor: Color(0xFFCA8A04),
      strokeTipUpper: 'Tarik mendatar ke kanan, miring ke kiri bawah, lalu mendatar ke kanan.',
      strokeTipLower: 'Garis zig-zag kecil: kanan, miring kiri, lalu kanan lagi.',
    ),
  ];
}
