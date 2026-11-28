import 'dart:ui';

class LetterStrokeGuide {
  const LetterStrokeGuide({
    required this.strokes,
    required this.stepHints,
  });

  // Each stroke is an ordered list of normalized (0..1) points that define checkpoints.
  final List<List<Offset>> strokes;
  final List<String> stepHints;
}

class AlphabetStrokeGuides {
  static LetterStrokeGuide forLetter(String key) {
    return _guides[key.toLowerCase()] ?? _guides['a']!;
  }

  static const Map<String, LetterStrokeGuide> _guides = {
    // A: stroke 1 bottom-left -> top apex, stroke 2 apex -> bottom-right, stroke 3 crossbar
    'a': LetterStrokeGuide(
      strokes: [
        [Offset(0.22, 0.84), Offset(0.36, 0.50), Offset(0.50, 0.16)],
        [Offset(0.50, 0.16), Offset(0.64, 0.50), Offset(0.78, 0.84)],
        [Offset(0.31, 0.58), Offset(0.50, 0.58), Offset(0.69, 0.58)],
      ],
      stepHints: [
        'Tarik dari kiri bawah naik ke puncak atas!',
        'Tarik dari puncak atas turun ke kanan bawah!',
        'Tarik garis tengah dari kiri ke kanan!',
      ],
    ),
    'b': LetterStrokeGuide(
      strokes: [
        [Offset(0.28, 0.16), Offset(0.28, 0.50), Offset(0.28, 0.84)],
        [
          Offset(0.28, 0.16),
          Offset(0.62, 0.18),
          Offset(0.70, 0.33),
          Offset(0.60, 0.48),
          Offset(0.28, 0.49),
        ],
        [
          Offset(0.28, 0.49),
          Offset(0.66, 0.52),
          Offset(0.74, 0.67),
          Offset(0.64, 0.83),
          Offset(0.28, 0.84),
        ],
      ],
      stepHints: [
        'Tarik tiang lurus dari atas ke bawah!',
        'Buat perut atas melengkung ke kanan!',
        'Buat perut bawah melengkung ke kanan!',
      ],
    ),
    'c': LetterStrokeGuide(
      strokes: [
        [
          Offset(0.74, 0.28),
          Offset(0.52, 0.16),
          Offset(0.28, 0.32),
          Offset(0.24, 0.52),
          Offset(0.30, 0.74),
          Offset(0.52, 0.84),
          Offset(0.74, 0.72),
        ],
      ],
      stepHints: [
        'Lengkungkan dari kanan atas memutar ke kiri hingga kanan bawah!',
      ],
    ),
    'd': LetterStrokeGuide(
      strokes: [
        [Offset(0.28, 0.16), Offset(0.28, 0.50), Offset(0.28, 0.84)],
        [
          Offset(0.28, 0.16),
          Offset(0.60, 0.20),
          Offset(0.75, 0.50),
          Offset(0.60, 0.80),
          Offset(0.28, 0.84),
        ],
      ],
      stepHints: [
        'Tarik garis lurus dari atas ke bawah!',
        'Buat lengkungan besar dari atas ke bawah!',
      ],
    ),
    'e': LetterStrokeGuide(
      strokes: [
        [Offset(0.28, 0.16), Offset(0.28, 0.50), Offset(0.28, 0.84)],
        [Offset(0.28, 0.16), Offset(0.52, 0.16), Offset(0.74, 0.16)],
        [Offset(0.28, 0.50), Offset(0.49, 0.50), Offset(0.68, 0.50)],
        [Offset(0.28, 0.84), Offset(0.52, 0.84), Offset(0.74, 0.84)],
      ],
      stepHints: [
        'Tarik tiang tegak dari atas ke bawah!',
        'Tarik garis atas ke kanan!',
        'Tarik garis tengah ke kanan!',
        'Tarik garis bawah ke kanan!',
      ],
    ),
    'f': LetterStrokeGuide(
      strokes: [
        [Offset(0.30, 0.16), Offset(0.30, 0.50), Offset(0.30, 0.84)],
        [Offset(0.30, 0.16), Offset(0.52, 0.16), Offset(0.74, 0.16)],
        [Offset(0.30, 0.50), Offset(0.50, 0.50), Offset(0.68, 0.50)],
      ],
      stepHints: [
        'Tarik tiang lurus dari atas ke bawah!',
        'Tarik garis atas ke kanan!',
        'Tarik garis tengah ke kanan!',
      ],
    ),
    'g': LetterStrokeGuide(
      strokes: [
        [
          Offset(0.74, 0.28),
          Offset(0.50, 0.16),
          Offset(0.26, 0.34),
          Offset(0.26, 0.68),
          Offset(0.50, 0.84),
          Offset(0.74, 0.72),
          Offset(0.74, 0.52),
          Offset(0.54, 0.52),
        ],
      ],
      stepHints: [
        'Buat lengkung seperti C lalu masuk ke tengah!',
      ],
    ),
    'h': LetterStrokeGuide(
      strokes: [
        [Offset(0.26, 0.16), Offset(0.26, 0.50), Offset(0.26, 0.84)],
        [Offset(0.74, 0.16), Offset(0.74, 0.50), Offset(0.74, 0.84)],
        [Offset(0.26, 0.50), Offset(0.50, 0.50), Offset(0.74, 0.50)],
      ],
      stepHints: [
        'Tarik tiang kiri dari atas ke bawah!',
        'Tarik tiang kanan dari atas ke bawah!',
        'Sambungkan garis tengah dari kiri ke kanan!',
      ],
    ),
    'i': LetterStrokeGuide(
      strokes: [
        [Offset(0.50, 0.16), Offset(0.50, 0.50), Offset(0.50, 0.84)],
        [Offset(0.32, 0.16), Offset(0.50, 0.16), Offset(0.68, 0.16)],
        [Offset(0.32, 0.84), Offset(0.50, 0.84), Offset(0.68, 0.84)],
      ],
      stepHints: [
        'Tarik tiang tegak di tengah dari atas ke bawah!',
        'Beri garis topi di atas!',
        'Beri garis alas di bawah!',
      ],
    ),
    'j': LetterStrokeGuide(
      strokes: [
        [
          Offset(0.62, 0.16),
          Offset(0.62, 0.54),
          Offset(0.58, 0.78),
          Offset(0.42, 0.84),
          Offset(0.26, 0.72),
        ],
        [Offset(0.36, 0.16), Offset(0.58, 0.16), Offset(0.76, 0.16)],
      ],
      stepHints: [
        'Tarik turun lalu melengkung ke kiri seperti kail!',
        'Beri garis atas dari kiri ke kanan!',
      ],
    ),
    'k': LetterStrokeGuide(
      strokes: [
        [Offset(0.28, 0.16), Offset(0.28, 0.50), Offset(0.28, 0.84)],
        [Offset(0.72, 0.18), Offset(0.50, 0.36), Offset(0.28, 0.52)],
        [Offset(0.38, 0.46), Offset(0.56, 0.65), Offset(0.74, 0.84)],
      ],
      stepHints: [
        'Tarik tiang kiri dari atas ke bawah!',
        'Tarik miring dari kanan atas ke tengah tiang!',
        'Tarik kaki miring dari tengah ke kanan bawah!',
      ],
    ),
    'l': LetterStrokeGuide(
      strokes: [
        [Offset(0.30, 0.16), Offset(0.30, 0.50), Offset(0.30, 0.84)],
        [Offset(0.30, 0.84), Offset(0.52, 0.84), Offset(0.74, 0.84)],
      ],
      stepHints: [
        'Tarik garis lurus dari atas ke bawah!',
        'Belok mendatar ke kanan di bawah!',
      ],
    ),
    'm': LetterStrokeGuide(
      strokes: [
        [Offset(0.22, 0.84), Offset(0.22, 0.50), Offset(0.22, 0.16)],
        [Offset(0.22, 0.16), Offset(0.36, 0.42), Offset(0.50, 0.64)],
        [Offset(0.50, 0.64), Offset(0.64, 0.42), Offset(0.78, 0.16)],
        [Offset(0.78, 0.16), Offset(0.78, 0.50), Offset(0.78, 0.84)],
      ],
      stepHints: [
        'Tarik naik dari kiri bawah ke kiri atas!',
        'Tarik miring turun ke lembah tengah!',
        'Tarik miring naik ke puncak kanan!',
        'Tarik lurus turun ke kanan bawah!',
      ],
    ),
    'n': LetterStrokeGuide(
      strokes: [
        [Offset(0.26, 0.84), Offset(0.26, 0.50), Offset(0.26, 0.16)],
        [Offset(0.26, 0.16), Offset(0.50, 0.50), Offset(0.74, 0.84)],
        [Offset(0.74, 0.84), Offset(0.74, 0.50), Offset(0.74, 0.16)],
      ],
      stepHints: [
        'Tarik tiang kiri naik ke atas!',
        'Tarik miring turun ke kanan bawah!',
        'Tarik tiang kanan naik ke atas!',
      ],
    ),
    'o': LetterStrokeGuide(
      strokes: [
        [
          Offset(0.50, 0.16),
          Offset(0.26, 0.30),
          Offset(0.22, 0.52),
          Offset(0.30, 0.76),
          Offset(0.50, 0.84),
          Offset(0.72, 0.74),
          Offset(0.78, 0.50),
          Offset(0.70, 0.26),
          Offset(0.50, 0.16),
        ],
      ],
      stepHints: [
        'Buat lingkaran besar penuh memutar dari atas kembali ke atas!',
      ],
    ),
    'p': LetterStrokeGuide(
      strokes: [
        [Offset(0.28, 0.16), Offset(0.28, 0.50), Offset(0.28, 0.84)],
        [
          Offset(0.28, 0.16),
          Offset(0.62, 0.18),
          Offset(0.74, 0.35),
          Offset(0.62, 0.52),
          Offset(0.28, 0.52),
        ],
      ],
      stepHints: [
        'Tarik tiang lurus dari atas ke bawah!',
        'Buat kepala bulat di sisi kanan atas!',
      ],
    ),
    'q': LetterStrokeGuide(
      strokes: [
        [
          Offset(0.50, 0.16),
          Offset(0.26, 0.30),
          Offset(0.22, 0.52),
          Offset(0.30, 0.76),
          Offset(0.50, 0.84),
          Offset(0.72, 0.74),
          Offset(0.78, 0.50),
          Offset(0.70, 0.26),
          Offset(0.50, 0.16),
        ],
        [Offset(0.56, 0.64), Offset(0.68, 0.76), Offset(0.80, 0.86)],
      ],
      stepHints: [
        'Buat lingkaran besar seperti huruf O!',
        'Tambahkan ekor miring kecil di kanan bawah!',
      ],
    ),
    'r': LetterStrokeGuide(
      strokes: [
        [Offset(0.28, 0.16), Offset(0.28, 0.50), Offset(0.28, 0.84)],
        [
          Offset(0.28, 0.16),
          Offset(0.62, 0.18),
          Offset(0.72, 0.34),
          Offset(0.60, 0.50),
          Offset(0.28, 0.50),
        ],
        [Offset(0.48, 0.50), Offset(0.62, 0.67), Offset(0.74, 0.84)],
      ],
      stepHints: [
        'Tarik tiang lurus dari atas ke bawah!',
        'Buat kepala bulat di kanan atas!',
        'Tarik kaki miring turun ke kanan bawah!',
      ],
    ),
    's': LetterStrokeGuide(
      strokes: [
        [
          Offset(0.72, 0.24),
          Offset(0.50, 0.16),
          Offset(0.28, 0.28),
          Offset(0.36, 0.46),
          Offset(0.64, 0.56),
          Offset(0.72, 0.72),
          Offset(0.50, 0.84),
          Offset(0.26, 0.76),
        ],
      ],
      stepHints: [
        'Ikuti jalur berkelok seperti huruf S dari atas ke bawah!',
      ],
    ),
    't': LetterStrokeGuide(
      strokes: [
        [Offset(0.50, 0.16), Offset(0.50, 0.50), Offset(0.50, 0.84)],
        [Offset(0.22, 0.16), Offset(0.50, 0.16), Offset(0.78, 0.16)],
      ],
      stepHints: [
        'Tarik tiang tengah lurus dari atas ke bawah!',
        'Tarik garis atap dari kiri ke kanan!',
      ],
    ),
    'u': LetterStrokeGuide(
      strokes: [
        [
          Offset(0.26, 0.16),
          Offset(0.26, 0.56),
          Offset(0.36, 0.80),
          Offset(0.50, 0.84),
          Offset(0.64, 0.80),
          Offset(0.74, 0.56),
          Offset(0.74, 0.16),
        ],
      ],
      stepHints: [
        'Turun di kiri, lengkungkan di bawah seperti mangkuk, lalu naik ke kanan!',
      ],
    ),
    'v': LetterStrokeGuide(
      strokes: [
        [Offset(0.22, 0.16), Offset(0.36, 0.50), Offset(0.50, 0.84)],
        [Offset(0.50, 0.84), Offset(0.64, 0.50), Offset(0.78, 0.16)],
      ],
      stepHints: [
        'Tarik miring dari kiri atas ke tengah bawah!',
        'Tarik miring naik ke kanan atas!',
      ],
    ),
    'w': LetterStrokeGuide(
      strokes: [
        [Offset(0.16, 0.16), Offset(0.24, 0.50), Offset(0.32, 0.84)],
        [Offset(0.32, 0.84), Offset(0.41, 0.54), Offset(0.50, 0.30)],
        [Offset(0.50, 0.30), Offset(0.59, 0.54), Offset(0.68, 0.84)],
        [Offset(0.68, 0.84), Offset(0.76, 0.50), Offset(0.84, 0.16)],
      ],
      stepHints: [
        'Tarik miring turun pertama!',
        'Tarik miring naik ke tengah!',
        'Tarik miring turun lagi!',
        'Tarik miring naik ke kanan atas!',
      ],
    ),
    'x': LetterStrokeGuide(
      strokes: [
        [Offset(0.24, 0.16), Offset(0.50, 0.50), Offset(0.76, 0.84)],
        [Offset(0.76, 0.16), Offset(0.50, 0.50), Offset(0.24, 0.84)],
      ],
      stepHints: [
        'Tarik garis miring dari kiri atas ke kanan bawah!',
        'Tarik garis silang dari kanan atas ke kiri bawah!',
      ],
    ),
    'y': LetterStrokeGuide(
      strokes: [
        [Offset(0.24, 0.16), Offset(0.37, 0.34), Offset(0.50, 0.52)],
        [Offset(0.76, 0.16), Offset(0.63, 0.34), Offset(0.50, 0.52)],
        [Offset(0.50, 0.52), Offset(0.50, 0.68), Offset(0.50, 0.84)],
      ],
      stepHints: [
        'Tarik miring dari kiri atas ke tengah!',
        'Tarik miring dari kanan atas ke tengah!',
        'Tarik tiang lurus ke bawah!',
      ],
    ),
    'z': LetterStrokeGuide(
      strokes: [
        [Offset(0.24, 0.18), Offset(0.50, 0.18), Offset(0.76, 0.18)],
        [Offset(0.76, 0.18), Offset(0.50, 0.50), Offset(0.24, 0.82)],
        [Offset(0.24, 0.82), Offset(0.50, 0.82), Offset(0.76, 0.82)],
      ],
      stepHints: [
        'Tarik garis atas dari kiri ke kanan!',
        'Tarik miring turun ke kiri bawah!',
        'Tarik garis bawah dari kiri ke kanan!',
      ],
    ),
  };
}
