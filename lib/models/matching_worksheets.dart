import 'package:flutter/material.dart';

import '../widgets/worksheet_art.dart';

enum WorksheetKind {
  splitHalf,
  partToWhole,
  shadowMatch,
  sameTwin,
  sameColor,
}

enum OddCategory {
  color,
  type,
  shape,
}

enum StemKind {
  pattern,
  counting,
  sizeCompare,
}

class PictureToken {
  const PictureToken({
    required this.id,
    required this.label,
    required this.artKind,
    required this.bgColor,
    this.tintOverride,
    this.half = ArtHalf.full,
  });

  final String id;
  final String label;
  final WorksheetArtKind artKind;
  final Color bgColor;
  final Color? tintOverride;
  final ArtHalf half;
}

class MatchPair {
  const MatchPair({
    required this.pairId,
    required this.left,
    required this.right,
    this.rightIsShadow = false,
  });

  final String pairId;
  final PictureToken left;
  final PictureToken right;
  final bool rightIsShadow;
}

class MatchingWorksheet {
  const MatchingWorksheet({
    required this.id,
    required this.numberLabel,
    required this.title,
    required this.instruction,
    required this.kind,
    required this.pairs,
    required this.rightOrder,
  });

  final String id;
  final String numberLabel;
  final String title;
  final String instruction;
  final WorksheetKind kind;
  final List<MatchPair> pairs;
  final List<int> rightOrder;
}

class OddOneOutRound {
  const OddOneOutRound({
    required this.id,
    required this.category,
    required this.categoryLabel,
    required this.question,
    required this.explanation,
    required this.items,
    required this.oddIndex,
  });

  final String id;
  final OddCategory category;
  final String categoryLabel;
  final String question;
  final String explanation;
  final List<PictureToken> items;
  final int oddIndex;
}

class StemRound {
  const StemRound({
    required this.id,
    required this.kind,
    required this.badgeLabel,
    required this.question,
    required this.explanation,
    this.sequence = const [],
    this.countToken,
    this.countTarget = 0,
    this.choiceTokens = const [],
    this.choiceNumbers = const [],
    this.choiceSizes = const [],
    required this.correctIndex,
  });

  final String id;
  final StemKind kind;
  final String badgeLabel;
  final String question;
  final String explanation;
  final List<PictureToken> sequence;
  final PictureToken? countToken;
  final int countTarget;
  final List<PictureToken> choiceTokens;
  final List<int> choiceNumbers;
  final List<double> choiceSizes;
  final int correctIndex;
}

class FindSameRound {
  const FindSameRound({
    required this.id,
    required this.title,
    required this.target,
    required this.grid,
  });

  final String id;
  final String title;
  final PictureToken target;
  final List<PictureToken> grid;
}

class MatchingCatalog {
  static const robot = PictureToken(
    id: 'robot',
    label: 'Robot',
    artKind: WorksheetArtKind.robot,
    bgColor: Color(0xFFE0F2FE),
  );
  static const robotRed = PictureToken(
    id: 'robot_red',
    label: 'Robot Merah',
    artKind: WorksheetArtKind.robot,
    bgColor: Color(0xFFFFE4E6),
    tintOverride: Color(0xFFFF5A5F),
  );
  static const robotGreen = PictureToken(
    id: 'robot_green',
    label: 'Robot Hijau',
    artKind: WorksheetArtKind.robot,
    bgColor: Color(0xFFDCFCE7),
    tintOverride: Color(0xFF24B47E),
  );
  static const robotHand = PictureToken(
    id: 'robot_hand',
    label: 'Tangan Robot',
    artKind: WorksheetArtKind.robotHand,
    bgColor: Color(0xFFE0F2FE),
  );
  static const horse = PictureToken(
    id: 'horse',
    label: 'Kuda',
    artKind: WorksheetArtKind.horse,
    bgColor: Color(0xFFFFEFE0),
  );
  static const horsePurple = PictureToken(
    id: 'horse_purple',
    label: 'Kuda Ungu',
    artKind: WorksheetArtKind.horse,
    bgColor: Color(0xFFEDE9FE),
    tintOverride: Color(0xFF8B5CF6),
  );
  static const horseHead = PictureToken(
    id: 'horse_head',
    label: 'Kepala Kuda',
    artKind: WorksheetArtKind.horseHead,
    bgColor: Color(0xFFFFEFE0),
  );
  static const butterfly = PictureToken(
    id: 'butterfly',
    label: 'Kupu-Kupu',
    artKind: WorksheetArtKind.butterfly,
    bgColor: Color(0xFFFFF3CD),
  );
  static const butterflyBlue = PictureToken(
    id: 'butterfly_blue',
    label: 'Kupu Biru',
    artKind: WorksheetArtKind.butterfly,
    bgColor: Color(0xFFE0F2FE),
    tintOverride: Color(0xFF2EA3F2),
  );
  static const butterflyWing = PictureToken(
    id: 'butterfly_wing',
    label: 'Sayap Kupu',
    artKind: WorksheetArtKind.butterflyWing,
    bgColor: Color(0xFFFFF3CD),
  );
  static const rocket = PictureToken(
    id: 'rocket',
    label: 'Roket',
    artKind: WorksheetArtKind.rocket,
    bgColor: Color(0xFFFFE4E6),
  );
  static const cat = PictureToken(
    id: 'cat',
    label: 'Kucing',
    artKind: WorksheetArtKind.cat,
    bgColor: Color(0xFFFFF3CD),
  );
  static const elephant = PictureToken(
    id: 'elephant',
    label: 'Gajah',
    artKind: WorksheetArtKind.elephant,
    bgColor: Color(0xFFE0F4FF),
  );
  static const car = PictureToken(
    id: 'car',
    label: 'Mobil',
    artKind: WorksheetArtKind.car,
    bgColor: Color(0xFFFFF7CC),
  );
  static const carBlue = PictureToken(
    id: 'car_blue',
    label: 'Mobil Biru',
    artKind: WorksheetArtKind.car,
    bgColor: Color(0xFFE0F2FE),
    tintOverride: Color(0xFF2EA3F2),
  );
  static const carWheel = PictureToken(
    id: 'car_wheel',
    label: 'Roda Mobil',
    artKind: WorksheetArtKind.carWheel,
    bgColor: Color(0xFFF1F5F9),
  );
  static const apple = PictureToken(
    id: 'apple',
    label: 'Apel Merah',
    artKind: WorksheetArtKind.apple,
    bgColor: Color(0xFFFFE4E6),
    tintOverride: Color(0xFFFF5A5F),
  );
  static const appleGreen = PictureToken(
    id: 'apple_green',
    label: 'Apel Hijau',
    artKind: WorksheetArtKind.apple,
    bgColor: Color(0xFFDCFCE7),
    tintOverride: Color(0xFF22C55E),
  );

  static const circleGreen = PictureToken(
    id: 'circle_g',
    label: 'Lingkaran',
    artKind: WorksheetArtKind.circleShape,
    bgColor: Color(0xFFE6F9EF),
    tintOverride: Color(0xFF24B47E),
  );
  static const squareBlue = PictureToken(
    id: 'square_b',
    label: 'Kotak',
    artKind: WorksheetArtKind.squareShape,
    bgColor: Color(0xFFE0F2FE),
    tintOverride: Color(0xFF2EA3F2),
  );
  static const triangleOrange = PictureToken(
    id: 'triangle_o',
    label: 'Segitiga',
    artKind: WorksheetArtKind.triangleShape,
    bgColor: Color(0xFFFFF3CD),
    tintOverride: Color(0xFFFF8A4C),
  );
  static const starYellow = PictureToken(
    id: 'star_y',
    label: 'Bintang',
    artKind: WorksheetArtKind.starShape,
    bgColor: Color(0xFFFFF7CC),
    tintOverride: Color(0xFFFFC226),
  );

  static const robotLeft = PictureToken(
    id: 'robot_l',
    label: 'Robot Kiri',
    artKind: WorksheetArtKind.robot,
    bgColor: Color(0xFFE0F2FE),
    half: ArtHalf.left,
  );
  static const robotRight = PictureToken(
    id: 'robot_r',
    label: 'Robot Kanan',
    artKind: WorksheetArtKind.robot,
    bgColor: Color(0xFFE0F2FE),
    half: ArtHalf.right,
  );
  static const horseLeft = PictureToken(
    id: 'horse_l',
    label: 'Kuda Kiri',
    artKind: WorksheetArtKind.horse,
    bgColor: Color(0xFFFFEFE0),
    half: ArtHalf.left,
  );
  static const horseRight = PictureToken(
    id: 'horse_r',
    label: 'Kuda Kanan',
    artKind: WorksheetArtKind.horse,
    bgColor: Color(0xFFFFEFE0),
    half: ArtHalf.right,
  );
  static const butterflyLeft = PictureToken(
    id: 'bf_l',
    label: 'Kupu Kiri',
    artKind: WorksheetArtKind.butterfly,
    bgColor: Color(0xFFFFF3CD),
    half: ArtHalf.left,
  );
  static const butterflyRight = PictureToken(
    id: 'bf_r',
    label: 'Kupu Kanan',
    artKind: WorksheetArtKind.butterfly,
    bgColor: Color(0xFFFFF3CD),
    half: ArtHalf.right,
  );
  static const rocketLeft = PictureToken(
    id: 'rocket_l',
    label: 'Roket Kiri',
    artKind: WorksheetArtKind.rocket,
    bgColor: Color(0xFFFFE4E6),
    half: ArtHalf.left,
  );
  static const rocketRight = PictureToken(
    id: 'rocket_r',
    label: 'Roket Kanan',
    artKind: WorksheetArtKind.rocket,
    bgColor: Color(0xFFFFE4E6),
    half: ArtHalf.right,
  );

  static const List<MatchingWorksheet> worksheets = [
    MatchingWorksheet(
      id: 'ws_sebelah_badan',
      numberLabel: 'Lembar 1',
      title: 'Lengkapi Sebelah Badan',
      instruction:
          'Hubungkan sebelah badan kiri (Robot, Kuda, Kupu-Kupu, Roket) dengan pasangan kanannya!',
      kind: WorksheetKind.splitHalf,
      pairs: [
        MatchPair(pairId: 'sb1', left: robotLeft, right: robotRight),
        MatchPair(pairId: 'sb2', left: horseLeft, right: horseRight),
        MatchPair(pairId: 'sb3', left: butterflyLeft, right: butterflyRight),
        MatchPair(pairId: 'sb4', left: rocketLeft, right: rocketRight),
      ],
      rightOrder: [2, 0, 3, 1],
    ),
    MatchingWorksheet(
      id: 'ws_bagian_tubuh',
      numberLabel: 'Lembar 2',
      title: 'Bagian & Benda Utuhnya',
      instruction:
          'Pasangkan Tangan Robot, Kepala Kuda, Sayap Kupu, dan Roda ke benda utuhnya!',
      kind: WorksheetKind.partToWhole,
      pairs: [
        MatchPair(pairId: 'pt1', left: robotHand, right: robot),
        MatchPair(pairId: 'pt2', left: horseHead, right: horse),
        MatchPair(pairId: 'pt3', left: butterflyWing, right: butterfly),
        MatchPair(pairId: 'pt4', left: carWheel, right: car),
      ],
      rightOrder: [1, 3, 0, 2],
    ),
    MatchingWorksheet(
      id: 'ws_bayangan_satwa',
      numberLabel: 'Lembar 3',
      title: 'Satwa & Bayangannya',
      instruction:
          'Cocokkan Kuda, Kucing, Gajah, dan Kupu-Kupu dengan bayangan gelapnya!',
      kind: WorksheetKind.shadowMatch,
      pairs: [
        MatchPair(pairId: 'sh1', left: horse, right: horse, rightIsShadow: true),
        MatchPair(pairId: 'sh2', left: cat, right: cat, rightIsShadow: true),
        MatchPair(
            pairId: 'sh3', left: elephant, right: elephant, rightIsShadow: true),
        MatchPair(
            pairId: 'sh4',
            left: butterfly,
            right: butterfly,
            rightIsShadow: true),
      ],
      rightOrder: [3, 0, 2, 1],
    ),
    MatchingWorksheet(
      id: 'ws_bayangan_benda',
      numberLabel: 'Lembar 4',
      title: 'Robot & Benda dengan Bayangannya',
      instruction:
          'Tarik garis dari Robot, Roket, Mobil, dan Apel ke bayangan yang cocok!',
      kind: WorksheetKind.shadowMatch,
      pairs: [
        MatchPair(pairId: 'sb_1', left: robot, right: robot, rightIsShadow: true),
        MatchPair(
            pairId: 'sb_2', left: rocket, right: rocket, rightIsShadow: true),
        MatchPair(pairId: 'sb_3', left: car, right: car, rightIsShadow: true),
        MatchPair(pairId: 'sb_4', left: apple, right: apple, rightIsShadow: true),
      ],
      rightOrder: [2, 3, 1, 0],
    ),
    MatchingWorksheet(
      id: 'ws_kembar_satwa_benda',
      numberLabel: 'Lembar 5',
      title: 'Persamaan Benda Kembar',
      instruction:
          'Cari gambar yang sama persis di sisi kiri dan kanan lalu sambungkan!',
      kind: WorksheetKind.sameTwin,
      pairs: [
        MatchPair(pairId: 'tw1', left: robot, right: robot),
        MatchPair(pairId: 'tw2', left: horse, right: horse),
        MatchPair(pairId: 'tw3', left: rocket, right: rocket),
        MatchPair(pairId: 'tw4', left: elephant, right: elephant),
      ],
      rightOrder: [1, 2, 3, 0],
    ),
    MatchingWorksheet(
      id: 'ws_kembar_bentuk',
      numberLabel: 'Lembar 6',
      title: 'Persamaan Bentuk Geometri',
      instruction:
          'Pasangkan bentuk Lingkaran, Kotak, Segitiga, dan Bintang yang sama!',
      kind: WorksheetKind.sameTwin,
      pairs: [
        MatchPair(pairId: 'gf1', left: circleGreen, right: circleGreen),
        MatchPair(pairId: 'gf2', left: squareBlue, right: squareBlue),
        MatchPair(pairId: 'gf3', left: triangleOrange, right: triangleOrange),
        MatchPair(pairId: 'gf4', left: starYellow, right: starYellow),
      ],
      rightOrder: [3, 2, 0, 1],
    ),
    MatchingWorksheet(
      id: 'ws_persamaan_warna',
      numberLabel: 'Lembar 7',
      title: 'Persamaan Warna yang Sama',
      instruction:
          'Sambungkan dua benda berbeda yang memiliki WARNA SAMA (Merah, Biru, Kuning, Hijau)!',
      kind: WorksheetKind.sameColor,
      pairs: [
        MatchPair(pairId: 'wc1', left: apple, right: robotRed),
        MatchPair(pairId: 'wc2', left: robot, right: carBlue),
        MatchPair(pairId: 'wc3', left: car, right: starYellow),
        MatchPair(pairId: 'wc4', left: circleGreen, right: appleGreen),
      ],
      rightOrder: [2, 0, 3, 1],
    ),
  ];

  // 15 Curated Odd-One-Out Rounds (5 Warna, 5 Jenis, 5 Bentuk)
  static const List<OddOneOutRound> oddOneOutRounds = [
    // 5 Beda Warna
    OddOneOutRound(
      id: 'odd_warna_robot',
      category: OddCategory.color,
      categoryLabel: 'Beda Warna',
      question: 'Mana Robot yang warnanya berbeda?',
      explanation: 'Robot Merah berbeda karena tiga robot lainnya berwarna Biru!',
      items: [robot, robotRed, robot, robot],
      oddIndex: 1,
    ),
    OddOneOutRound(
      id: 'odd_warna_kuda',
      category: OddCategory.color,
      categoryLabel: 'Beda Warna',
      question: 'Mana Kuda yang warnanya berbeda?',
      explanation: 'Kuda Ungu berbeda karena tiga kuda lainnya berwarna Cokelat!',
      items: [horse, horse, horsePurple, horse],
      oddIndex: 2,
    ),
    OddOneOutRound(
      id: 'odd_warna_apel',
      category: OddCategory.color,
      categoryLabel: 'Beda Warna',
      question: 'Mana Apel yang warnanya berbeda?',
      explanation: 'Apel Hijau berbeda karena tiga apel lainnya berwarna Merah!',
      items: [apple, apple, apple, appleGreen],
      oddIndex: 3,
    ),
    OddOneOutRound(
      id: 'odd_warna_mobil',
      category: OddCategory.color,
      categoryLabel: 'Beda Warna',
      question: 'Mana Mobil yang warnanya berbeda?',
      explanation: 'Mobil Biru berbeda karena tiga mobil lainnya berwarna Kuning!',
      items: [carBlue, car, car, car],
      oddIndex: 0,
    ),
    OddOneOutRound(
      id: 'odd_warna_kupu',
      category: OddCategory.color,
      categoryLabel: 'Beda Warna',
      question: 'Mana Kupu-Kupu yang warnanya berbeda?',
      explanation: 'Kupu Biru berbeda karena tiga lainnya berwarna Oranye!',
      items: [butterfly, butterflyBlue, butterfly, butterfly],
      oddIndex: 1,
    ),

    // 5 Beda Jenis
    OddOneOutRound(
      id: 'odd_jenis_robot',
      category: OddCategory.type,
      categoryLabel: 'Beda Jenis',
      question: 'Mana yang BUKAN hewan?',
      explanation: 'Robot adalah mesin, sedangkan Kuda, Kucing, dan Gajah adalah hewan!',
      items: [horse, cat, robot, elephant],
      oddIndex: 2,
    ),
    OddOneOutRound(
      id: 'odd_jenis_kuda',
      category: OddCategory.type,
      categoryLabel: 'Beda Jenis',
      question: 'Mana yang BUKAN kendaraan atau mesin?',
      explanation: 'Kuda adalah hewan, sedangkan Mobil, Roket, dan Robot adalah mesin!',
      items: [car, rocket, horse, robot],
      oddIndex: 2,
    ),
    OddOneOutRound(
      id: 'odd_jenis_apel',
      category: OddCategory.type,
      categoryLabel: 'Beda Jenis',
      question: 'Mana yang merupakan buah (bukan hewan)?',
      explanation: 'Apel adalah buah, sedangkan Kupu-Kupu, Kucing, dan Gajah adalah hewan!',
      items: [apple, butterfly, cat, elephant],
      oddIndex: 0,
    ),
    OddOneOutRound(
      id: 'odd_jenis_terbang',
      category: OddCategory.type,
      categoryLabel: 'Beda Jenis',
      question: 'Mana yang TIDAK bisa terbang?',
      explanation: 'Kucing berjalan di darat, sedangkan Kupu-Kupu dan Roket bisa terbang!',
      items: [butterfly, rocket, butterflyBlue, cat],
      oddIndex: 3,
    ),
    OddOneOutRound(
      id: 'odd_jenis_bagian',
      category: OddCategory.type,
      categoryLabel: 'Beda Jenis',
      question: 'Mana yang merupakan hewan hidup?',
      explanation: 'Gajah adalah hewan, sedangkan Robot, Mobil, dan Roda adalah benda buatan!',
      items: [robot, elephant, car, carWheel],
      oddIndex: 1,
    ),

    // 5 Beda Bentuk
    OddOneOutRound(
      id: 'odd_bentuk_segitiga',
      category: OddCategory.shape,
      categoryLabel: 'Beda Bentuk',
      question: 'Mana yang bentuknya berbeda?',
      explanation: 'Segitiga berbeda karena tiga lainnya berbentuk Lingkaran!',
      items: [
        circleGreen,
        PictureToken(
          id: 'sh_t1',
          label: 'Segitiga',
          artKind: WorksheetArtKind.triangleShape,
          bgColor: Color(0xFFE6F9EF),
          tintOverride: Color(0xFF24B47E),
        ),
        circleGreen,
        circleGreen,
      ],
      oddIndex: 1,
    ),
    OddOneOutRound(
      id: 'odd_bentuk_bintang',
      category: OddCategory.shape,
      categoryLabel: 'Beda Bentuk',
      question: 'Mana yang bentuknya berbeda?',
      explanation: 'Bintang berbeda karena tiga lainnya berbentuk Kotak!',
      items: [
        squareBlue,
        squareBlue,
        squareBlue,
        PictureToken(
          id: 'sh_st1',
          label: 'Bintang',
          artKind: WorksheetArtKind.starShape,
          bgColor: Color(0xFFE0F2FE),
          tintOverride: Color(0xFF2EA3F2),
        ),
      ],
      oddIndex: 3,
    ),
    OddOneOutRound(
      id: 'odd_bentuk_kotak',
      category: OddCategory.shape,
      categoryLabel: 'Beda Bentuk',
      question: 'Mana yang bentuknya berbeda?',
      explanation: 'Kotak berbeda karena tiga lainnya berbentuk Segitiga!',
      items: [
        triangleOrange,
        triangleOrange,
        PictureToken(
          id: 'sh_sq1',
          label: 'Kotak',
          artKind: WorksheetArtKind.squareShape,
          bgColor: Color(0xFFFFF3CD),
          tintOverride: Color(0xFFFF8A4C),
        ),
        triangleOrange,
      ],
      oddIndex: 2,
    ),
    OddOneOutRound(
      id: 'odd_bentuk_lingkaran',
      category: OddCategory.shape,
      categoryLabel: 'Beda Bentuk',
      question: 'Mana yang bentuknya berbeda?',
      explanation: 'Lingkaran berbeda karena tiga lainnya berbentuk Bintang!',
      items: [
        PictureToken(
          id: 'sh_cir1',
          label: 'Lingkaran',
          artKind: WorksheetArtKind.circleShape,
          bgColor: Color(0xFFFFF7CC),
          tintOverride: Color(0xFFFFC226),
        ),
        starYellow,
        starYellow,
        starYellow,
      ],
      oddIndex: 0,
    ),
    OddOneOutRound(
      id: 'odd_bentuk_roda',
      category: OddCategory.shape,
      categoryLabel: 'Beda Bentuk',
      question: 'Mana yang bentuknya kotak (bukan bulat)?',
      explanation: 'Kotak bersudut empat, sedangkan Lingkaran dan Roda berbentuk bulat!',
      items: [circleGreen, carWheel, squareBlue, apple],
      oddIndex: 2,
    ),
  ];

  // 9 STEM Challenge Rounds (Pattern Logic, Counting, Size Measurement)
  static const List<StemRound> stemRounds = [
    // 3 Pattern Logic (Pola Berulang)
    StemRound(
      id: 'stem_pola_1',
      kind: StemKind.pattern,
      badgeLabel: 'STEM: Pola Logika',
      question: 'Lanjutkan polanya! Gambar apa yang cocok di kotak tanda tanya?',
      explanation: 'Polanya bergantian: Robot, Kuda, Robot, lalu Kuda!',
      sequence: [robot, horse, robot],
      choiceTokens: [horse, apple, car],
      correctIndex: 0,
    ),
    StemRound(
      id: 'stem_pola_2',
      kind: StemKind.pattern,
      badgeLabel: 'STEM: Pola Bentuk',
      question: 'Bentuk apa selanjutnya mengikuti pola di atas?',
      explanation: 'Polanya: Lingkaran, Segitiga, Lingkaran, lalu Segitiga!',
      sequence: [circleGreen, triangleOrange, circleGreen],
      choiceTokens: [squareBlue, triangleOrange, starYellow],
      correctIndex: 1,
    ),
    StemRound(
      id: 'stem_pola_3',
      kind: StemKind.pattern,
      badgeLabel: 'STEM: Pola Warna',
      question: 'Apel warna apa berikutnya dalam pola ini?',
      explanation: 'Polanya: Apel Merah, Apel Hijau, Apel Merah, lalu Apel Hijau!',
      sequence: [apple, appleGreen, apple],
      choiceTokens: [apple, horse, appleGreen],
      correctIndex: 2,
    ),

    // 3 Visual Counting (Berhitung STEM)
    StemRound(
      id: 'stem_hitung_1',
      kind: StemKind.counting,
      badgeLabel: 'STEM: Berhitung',
      question: 'Hitung bersama! Ada berapa Robot di kotak ini?',
      explanation: 'Ada 3 Robot! Satu, dua, tiga!',
      countToken: robot,
      countTarget: 3,
      choiceNumbers: [2, 3, 4],
      correctIndex: 1,
    ),
    StemRound(
      id: 'stem_hitung_2',
      kind: StemKind.counting,
      badgeLabel: 'STEM: Berhitung',
      question: 'Ada berapa Apel Merah di atas meja?',
      explanation: 'Ada 4 Apel Merah! Satu, dua, tiga, empat!',
      countToken: apple,
      countTarget: 4,
      choiceNumbers: [3, 4, 5],
      correctIndex: 1,
    ),
    StemRound(
      id: 'stem_hitung_3',
      kind: StemKind.counting,
      badgeLabel: 'STEM: Berhitung',
      question: 'Ayo hitung! Ada berapa Bintang kuning bersinar?',
      explanation: 'Ada 5 Bintang! Satu, dua, tiga, empat, lima!',
      countToken: starYellow,
      countTarget: 5,
      choiceNumbers: [4, 5, 6],
      correctIndex: 1,
    ),

    // 3 Size Measurement (Bandingkan Ukuran)
    StemRound(
      id: 'stem_ukur_1',
      kind: StemKind.sizeCompare,
      badgeLabel: 'STEM: Ukuran',
      question: 'Pilih Robot yang ukurannya PALING BESAR!',
      explanation: 'Benar! Robot yang paling besar ada di sebelah kanan!',
      choiceTokens: [robot, robot, robot],
      choiceSizes: [46, 66, 90],
      correctIndex: 2,
    ),
    StemRound(
      id: 'stem_ukur_2',
      kind: StemKind.sizeCompare,
      badgeLabel: 'STEM: Ukuran',
      question: 'Pilih Kuda yang ukurannya PALING KECIL!',
      explanation: 'Tepat sekali! Kuda yang paling kecil ada di sebelah kiri!',
      choiceTokens: [horse, horse, horse],
      choiceSizes: [44, 68, 88],
      correctIndex: 0,
    ),
    StemRound(
      id: 'stem_ukur_3',
      kind: StemKind.sizeCompare,
      badgeLabel: 'STEM: Ukuran',
      question: 'Pilih Roket yang ukurannya PALING BESAR!',
      explanation: 'Hebat! Roket paling besar ada di tengah!',
      choiceTokens: [rocket, rocket, rocket],
      choiceSizes: [48, 90, 64],
      correctIndex: 1,
    ),
  ];

  static const List<FindSameRound> findSameRounds = [
    FindSameRound(
      id: 'find_robot',
      title: 'Cari Semua Gambar Robot',
      target: robot,
      grid: [robot, horse, car, apple, robot, cat, rocket, robot, elephant],
    ),
    FindSameRound(
      id: 'find_horse',
      title: 'Cari Semua Gambar Kuda',
      target: horse,
      grid: [cat, horse, robot, horse, rocket, apple, elephant, car, horse],
    ),
    FindSameRound(
      id: 'find_butterfly',
      title: 'Cari Semua Gambar Kupu-Kupu',
      target: butterfly,
      grid: [
        butterfly,
        car,
        horse,
        robot,
        butterfly,
        apple,
        butterfly,
        cat,
        rocket,
      ],
    ),
    FindSameRound(
      id: 'find_rocket',
      title: 'Cari Semua Gambar Roket',
      target: rocket,
      grid: [
        horse,
        rocket,
        apple,
        rocket,
        car,
        robot,
        cat,
        elephant,
        rocket,
      ],
    ),
    FindSameRound(
      id: 'find_car',
      title: 'Cari Semua Gambar Mobil',
      target: car,
      grid: [
        car,
        apple,
        robot,
        horse,
        car,
        rocket,
        butterfly,
        car,
        cat,
      ],
    ),
  ];
}
