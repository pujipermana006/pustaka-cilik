import 'dart:ui';

import '../widgets/worksheet_art.dart';
import 'alphabet_strokes.dart';

class NumberTraceItem {
  const NumberTraceItem({
    required this.value,
    required this.wordId,
    required this.objectLabel,
    required this.artKind,
    required this.guide,
  });

  final int value;
  final String wordId;
  final String objectLabel;
  final WorksheetArtKind artKind;
  final LetterStrokeGuide guide;
}

enum MathOpKind {
  addition,
  subtraction,
}

enum CompareAskKind {
  more,
  less,
}

class QuantityCompareRound {
  const QuantityCompareRound({
    required this.id,
    required this.ask,
    required this.leftCount,
    required this.rightCount,
    required this.artKind,
    required this.itemName,
  });

  final String id;
  final CompareAskKind ask;
  final int leftCount;
  final int rightCount;
  final WorksheetArtKind artKind;
  final String itemName;

  // 0 = left basket, 1 = right basket
  int get correctSide {
    if (ask == CompareAskKind.more) {
      return leftCount > rightCount ? 0 : 1;
    }
    return leftCount < rightCount ? 0 : 1;
  }
}

class VisualMathRound {
  const VisualMathRound({
    required this.id,
    required this.op,
    required this.leftCount,
    required this.rightCount,
    required this.answer,
    required this.choices,
    required this.artKind,
    required this.itemName,
  });

  final String id;
  final MathOpKind op;
  final int leftCount;
  final int rightCount;
  final int answer;
  final List<int> choices;
  final WorksheetArtKind artKind;
  final String itemName;
}

class NumberCatalog {
  static const List<NumberTraceItem> traceNumbers = [
    NumberTraceItem(
      value: 0,
      wordId: 'Nol',
      objectLabel: 'Kosong',
      artKind: WorksheetArtKind.apple,
      guide: LetterStrokeGuide(
        strokes: [
          [
            Offset(0.50, 0.16),
            Offset(0.28, 0.34),
            Offset(0.26, 0.64),
            Offset(0.50, 0.84),
            Offset(0.74, 0.64),
            Offset(0.72, 0.34),
            Offset(0.50, 0.16),
          ],
        ],
        stepHints: ['Buat lingkaran lonjong penuh dari atas memutar kembali ke atas!'],
      ),
    ),
    NumberTraceItem(
      value: 1,
      wordId: 'Satu',
      objectLabel: 'Apel',
      artKind: WorksheetArtKind.apple,
      guide: LetterStrokeGuide(
        strokes: [
          [Offset(0.36, 0.30), Offset(0.52, 0.16)],
          [Offset(0.52, 0.16), Offset(0.52, 0.50), Offset(0.52, 0.84)],
        ],
        stepHints: [
          'Tarik garis pendek naik ke puncak angka 1!',
          'Tarik garis lurus dari atas ke bawah!',
        ],
      ),
    ),
    NumberTraceItem(
      value: 2,
      wordId: 'Dua',
      objectLabel: 'Robot',
      artKind: WorksheetArtKind.robot,
      guide: LetterStrokeGuide(
        strokes: [
          [
            Offset(0.28, 0.32),
            Offset(0.50, 0.16),
            Offset(0.72, 0.32),
            Offset(0.52, 0.58),
            Offset(0.26, 0.84),
          ],
          [Offset(0.26, 0.84), Offset(0.52, 0.84), Offset(0.76, 0.84)],
        ],
        stepHints: [
          'Lengkungkan kepala bebek lalu turun miring ke kiri bawah!',
          'Tarik garis alas mendatar ke kanan!',
        ],
      ),
    ),
    NumberTraceItem(
      value: 3,
      wordId: 'Tiga',
      objectLabel: 'Kuda',
      artKind: WorksheetArtKind.horse,
      guide: LetterStrokeGuide(
        strokes: [
          [
            Offset(0.30, 0.24),
            Offset(0.56, 0.16),
            Offset(0.70, 0.34),
            Offset(0.48, 0.48),
          ],
          [
            Offset(0.48, 0.48),
            Offset(0.72, 0.62),
            Offset(0.62, 0.82),
            Offset(0.28, 0.78),
          ],
        ],
        stepHints: [
          'Buat lengkungan atas ke kanan lalu masuk ke tengah!',
          'Buat lengkungan bawah memutar ke kiri bawah!',
        ],
      ),
    ),
    NumberTraceItem(
      value: 4,
      wordId: 'Empat',
      objectLabel: 'Bintang',
      artKind: WorksheetArtKind.starShape,
      guide: LetterStrokeGuide(
        strokes: [
          [Offset(0.58, 0.16), Offset(0.40, 0.42), Offset(0.24, 0.62)],
          [Offset(0.24, 0.62), Offset(0.50, 0.62), Offset(0.76, 0.62)],
          [Offset(0.60, 0.16), Offset(0.60, 0.52), Offset(0.60, 0.84)],
        ],
        stepHints: [
          'Tarik garis miring turun ke kiri!',
          'Tarik garis mendatar ke kanan!',
          'Tarik tiang lurus dari atas ke bawah!',
        ],
      ),
    ),
    NumberTraceItem(
      value: 5,
      wordId: 'Lima',
      objectLabel: 'Kupu-Kupu',
      artKind: WorksheetArtKind.butterfly,
      guide: LetterStrokeGuide(
        strokes: [
          [Offset(0.68, 0.18), Offset(0.48, 0.18), Offset(0.30, 0.18)],
          [Offset(0.30, 0.18), Offset(0.30, 0.34), Offset(0.30, 0.48)],
          [
            Offset(0.30, 0.48),
            Offset(0.64, 0.48),
            Offset(0.72, 0.68),
            Offset(0.54, 0.84),
            Offset(0.28, 0.78),
          ],
        ],
        stepHints: [
          'Tarik garis topi dari kanan ke kiri!',
          'Tarik garis pendek turun ke tengah!',
          'Buat perut buncit melengkung ke kanan bawah!',
        ],
      ),
    ),
    NumberTraceItem(
      value: 6,
      wordId: 'Enam',
      objectLabel: 'Roket',
      artKind: WorksheetArtKind.rocket,
      guide: LetterStrokeGuide(
        strokes: [
          [
            Offset(0.64, 0.18),
            Offset(0.38, 0.32),
            Offset(0.26, 0.60),
            Offset(0.46, 0.84),
            Offset(0.72, 0.68),
            Offset(0.58, 0.48),
            Offset(0.30, 0.56),
          ],
        ],
        stepHints: ['Turun melengkung ke bawah lalu tutup menjadi bulatan di bawah!'],
      ),
    ),
    NumberTraceItem(
      value: 7,
      wordId: 'Tujuh',
      objectLabel: 'Mobil',
      artKind: WorksheetArtKind.car,
      guide: LetterStrokeGuide(
        strokes: [
          [Offset(0.24, 0.18), Offset(0.50, 0.18), Offset(0.76, 0.18)],
          [Offset(0.76, 0.18), Offset(0.58, 0.52), Offset(0.40, 0.84)],
        ],
        stepHints: [
          'Tarik garis atap mendatar dari kiri ke kanan!',
          'Tarik garis miring turun ke kiri bawah!',
        ],
      ),
    ),
    NumberTraceItem(
      value: 8,
      wordId: 'Delapan',
      objectLabel: 'Kucing',
      artKind: WorksheetArtKind.cat,
      guide: LetterStrokeGuide(
        strokes: [
          [
            Offset(0.50, 0.16),
            Offset(0.30, 0.30),
            Offset(0.50, 0.48),
            Offset(0.72, 0.66),
            Offset(0.50, 0.84),
            Offset(0.28, 0.66),
            Offset(0.50, 0.48),
            Offset(0.70, 0.30),
            Offset(0.50, 0.16),
          ],
        ],
        stepHints: ['Ikuti jalur angka 8 seperti kaca mata menyilang dari atas!'],
      ),
    ),
    NumberTraceItem(
      value: 9,
      wordId: 'Sembilan',
      objectLabel: 'Apel',
      artKind: WorksheetArtKind.apple,
      guide: LetterStrokeGuide(
        strokes: [
          [
            Offset(0.68, 0.34),
            Offset(0.48, 0.16),
            Offset(0.28, 0.34),
            Offset(0.48, 0.50),
            Offset(0.68, 0.34),
          ],
          [Offset(0.68, 0.34), Offset(0.64, 0.64), Offset(0.44, 0.84)],
        ],
        stepHints: [
          'Buat kepala bulat di atas!',
          'Tarik kaki turun melengkung ke bawah!',
        ],
      ),
    ),
  ];

  static const List<VisualMathRound> mathRounds = [
    // Penjumlahan (+)
    VisualMathRound(
      id: 'add_1',
      op: MathOpKind.addition,
      leftCount: 1,
      rightCount: 1,
      answer: 2,
      choices: [1, 2, 3],
      artKind: WorksheetArtKind.apple,
      itemName: 'Apel',
    ),
    VisualMathRound(
      id: 'add_2',
      op: MathOpKind.addition,
      leftCount: 2,
      rightCount: 1,
      answer: 3,
      choices: [2, 3, 4],
      artKind: WorksheetArtKind.robot,
      itemName: 'Robot',
    ),
    VisualMathRound(
      id: 'add_3',
      op: MathOpKind.addition,
      leftCount: 2,
      rightCount: 2,
      answer: 4,
      choices: [3, 4, 5],
      artKind: WorksheetArtKind.horse,
      itemName: 'Kuda',
    ),
    VisualMathRound(
      id: 'add_4',
      op: MathOpKind.addition,
      leftCount: 3,
      rightCount: 2,
      answer: 5,
      choices: [4, 5, 6],
      artKind: WorksheetArtKind.starShape,
      itemName: 'Bintang',
    ),
    VisualMathRound(
      id: 'add_5',
      op: MathOpKind.addition,
      leftCount: 4,
      rightCount: 2,
      answer: 6,
      choices: [5, 6, 7],
      artKind: WorksheetArtKind.butterfly,
      itemName: 'Kupu-Kupu',
    ),
    VisualMathRound(
      id: 'add_6',
      op: MathOpKind.addition,
      leftCount: 4,
      rightCount: 3,
      answer: 7,
      choices: [6, 7, 8],
      artKind: WorksheetArtKind.rocket,
      itemName: 'Roket',
    ),
    // Pengurangan (-)
    VisualMathRound(
      id: 'sub_1',
      op: MathOpKind.subtraction,
      leftCount: 3,
      rightCount: 1,
      answer: 2,
      choices: [1, 2, 3],
      artKind: WorksheetArtKind.apple,
      itemName: 'Apel',
    ),
    VisualMathRound(
      id: 'sub_2',
      op: MathOpKind.subtraction,
      leftCount: 4,
      rightCount: 1,
      answer: 3,
      choices: [2, 3, 4],
      artKind: WorksheetArtKind.robot,
      itemName: 'Robot',
    ),
    VisualMathRound(
      id: 'sub_3',
      op: MathOpKind.subtraction,
      leftCount: 5,
      rightCount: 2,
      answer: 3,
      choices: [2, 3, 4],
      artKind: WorksheetArtKind.car,
      itemName: 'Mobil',
    ),
    VisualMathRound(
      id: 'sub_4',
      op: MathOpKind.subtraction,
      leftCount: 6,
      rightCount: 2,
      answer: 4,
      choices: [3, 4, 5],
      artKind: WorksheetArtKind.cat,
      itemName: 'Kucing',
    ),
  ];

  static const List<QuantityCompareRound> compareRounds = [
    QuantityCompareRound(
      id: 'cmp_more_1',
      ask: CompareAskKind.more,
      leftCount: 5,
      rightCount: 2,
      artKind: WorksheetArtKind.apple,
      itemName: 'Apel',
    ),
    QuantityCompareRound(
      id: 'cmp_less_1',
      ask: CompareAskKind.less,
      leftCount: 2,
      rightCount: 5,
      artKind: WorksheetArtKind.robot,
      itemName: 'Robot',
    ),
    QuantityCompareRound(
      id: 'cmp_more_2',
      ask: CompareAskKind.more,
      leftCount: 3,
      rightCount: 6,
      artKind: WorksheetArtKind.horse,
      itemName: 'Kuda',
    ),
    QuantityCompareRound(
      id: 'cmp_less_2',
      ask: CompareAskKind.less,
      leftCount: 6,
      rightCount: 3,
      artKind: WorksheetArtKind.starShape,
      itemName: 'Bintang',
    ),
    QuantityCompareRound(
      id: 'cmp_more_3',
      ask: CompareAskKind.more,
      leftCount: 7,
      rightCount: 4,
      artKind: WorksheetArtKind.butterfly,
      itemName: 'Kupu-Kupu',
    ),
    QuantityCompareRound(
      id: 'cmp_less_3',
      ask: CompareAskKind.less,
      leftCount: 5,
      rightCount: 2,
      artKind: WorksheetArtKind.rocket,
      itemName: 'Roket',
    ),
    QuantityCompareRound(
      id: 'cmp_more_4',
      ask: CompareAskKind.more,
      leftCount: 2,
      rightCount: 4,
      artKind: WorksheetArtKind.car,
      itemName: 'Mobil',
    ),
    QuantityCompareRound(
      id: 'cmp_less_4',
      ask: CompareAskKind.less,
      leftCount: 1,
      rightCount: 4,
      artKind: WorksheetArtKind.cat,
      itemName: 'Kucing',
    ),
    QuantityCompareRound(
      id: 'cmp_more_5',
      ask: CompareAskKind.more,
      leftCount: 6,
      rightCount: 3,
      artKind: WorksheetArtKind.elephant,
      itemName: 'Gajah',
    ),
    QuantityCompareRound(
      id: 'cmp_less_5',
      ask: CompareAskKind.less,
      leftCount: 7,
      rightCount: 3,
      artKind: WorksheetArtKind.apple,
      itemName: 'Apel',
    ),
  ];
}
