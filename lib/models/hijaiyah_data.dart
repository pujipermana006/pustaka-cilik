enum HarakatMode {
  base,
  fathah,
  kasrah,
  dhammah,
}

class HijaiyahLetter {
  const HijaiyahLetter({
    required this.id,
    required this.arabic,
    required this.fathahArabic,
    required this.kasrahArabic,
    required this.dhammahArabic,
    required this.nameId,
    required this.readA,
    required this.readI,
    required this.readU,
    required this.shapeHint,
  });

  final String id;
  final String arabic;
  final String fathahArabic;
  final String kasrahArabic;
  final String dhammahArabic;
  final String nameId;
  final String readA;
  final String readI;
  final String readU;
  final String shapeHint;

  String glyphFor(HarakatMode mode) {
    switch (mode) {
      case HarakatMode.base:
        return arabic;
      case HarakatMode.fathah:
        return fathahArabic;
      case HarakatMode.kasrah:
        return kasrahArabic;
      case HarakatMode.dhammah:
        return dhammahArabic;
    }
  }

  String readingFor(HarakatMode mode) {
    switch (mode) {
      case HarakatMode.base:
        return nameId;
      case HarakatMode.fathah:
        return readA;
      case HarakatMode.kasrah:
        return readI;
      case HarakatMode.dhammah:
        return readU;
    }
  }

  String audioKeyFor(HarakatMode mode) {
    switch (mode) {
      case HarakatMode.base:
        return '${id}_base';
      case HarakatMode.fathah:
        return '${id}_a';
      case HarakatMode.kasrah:
        return '${id}_i';
      case HarakatMode.dhammah:
        return '${id}_u';
    }
  }
}

class HijaiyahCatalog {
  static const List<HijaiyahLetter> letters = [
    HijaiyahLetter(
      id: 'alif',
      arabic: 'ا',
      fathahArabic: 'أَ',
      kasrahArabic: 'إِ',
      dhammahArabic: 'أُ',
      nameId: 'Alif',
      readA: 'A',
      readI: 'I',
      readU: 'U',
      shapeHint: 'Tegak lurus seperti tiang berdiri.',
    ),
    HijaiyahLetter(
      id: 'ba',
      arabic: 'ب',
      fathahArabic: 'بَ',
      kasrahArabic: 'بِ',
      dhammahArabic: 'بُ',
      nameId: 'Ba',
      readA: 'Ba',
      readI: 'Bi',
      readU: 'Bu',
      shapeHint: 'Seperti perahu dengan satu titik di bawah.',
    ),
    HijaiyahLetter(
      id: 'ta',
      arabic: 'ت',
      fathahArabic: 'تَ',
      kasrahArabic: 'تِ',
      dhammahArabic: 'تُ',
      nameId: 'Ta',
      readA: 'Ta',
      readI: 'Ti',
      readU: 'Tu',
      shapeHint: 'Seperti perahu dengan dua titik di atas.',
    ),
    HijaiyahLetter(
      id: 'tsa',
      arabic: 'ث',
      fathahArabic: 'ثَ',
      kasrahArabic: 'ثِ',
      dhammahArabic: 'ثُ',
      nameId: 'Tsa',
      readA: 'Tsa',
      readI: 'Tsi',
      readU: 'Tsu',
      shapeHint: 'Seperti perahu dengan tiga titik di atas.',
    ),
    HijaiyahLetter(
      id: 'jim',
      arabic: 'ج',
      fathahArabic: 'جَ',
      kasrahArabic: 'جِ',
      dhammahArabic: 'جُ',
      nameId: 'Jim',
      readA: 'Ja',
      readI: 'Ji',
      readU: 'Ju',
      shapeHint: 'Perut melengkung dengan satu titik di tengah.',
    ),
    HijaiyahLetter(
      id: 'ha',
      arabic: 'ح',
      fathahArabic: 'حَ',
      kasrahArabic: 'حِ',
      dhammahArabic: 'حُ',
      nameId: 'Ha',
      readA: 'Ha',
      readI: 'Hi',
      readU: 'Hu',
      shapeHint: 'Seperti Jim tapi bersih tanpa titik, bunyi halus dari tenggorokan.',
    ),
    HijaiyahLetter(
      id: 'kho',
      arabic: 'خ',
      fathahArabic: 'خَ',
      kasrahArabic: 'خِ',
      dhammahArabic: 'خُ',
      nameId: 'Kho',
      readA: 'Kho',
      readI: 'Khi',
      readU: 'Khu',
      shapeHint: 'Seperti Ha dengan satu titik di atas kepala.',
    ),
    HijaiyahLetter(
      id: 'dal',
      arabic: 'د',
      fathahArabic: 'دَ',
      kasrahArabic: 'دِ',
      dhammahArabic: 'دُ',
      nameId: 'Dal',
      readA: 'Da',
      readI: 'Di',
      readU: 'Du',
      shapeHint: 'Melengkung kecil ke kiri tanpa titik.',
    ),
    HijaiyahLetter(
      id: 'dzal',
      arabic: 'ذ',
      fathahArabic: 'ذَ',
      kasrahArabic: 'ذِ',
      dhammahArabic: 'ذُ',
      nameId: 'Dzal',
      readA: 'Dza',
      readI: 'Dzi',
      readU: 'Dzu',
      shapeHint: 'Seperti Dal dengan satu titik di atas.',
    ),
    HijaiyahLetter(
      id: 'ro',
      arabic: 'ر',
      fathahArabic: 'رَ',
      kasrahArabic: 'رِ',
      dhammahArabic: 'رُ',
      nameId: 'Ro',
      readA: 'Ro',
      readI: 'Ri',
      readU: 'Ru',
      shapeHint: 'Seperti bulan sabit panjang tanpa titik.',
    ),
    HijaiyahLetter(
      id: 'zai',
      arabic: 'ز',
      fathahArabic: 'زَ',
      kasrahArabic: 'زِ',
      dhammahArabic: 'زُ',
      nameId: 'Zai',
      readA: 'Za',
      readI: 'Zi',
      readU: 'Zu',
      shapeHint: 'Seperti Ro dengan satu titik di atas.',
    ),
    HijaiyahLetter(
      id: 'sin',
      arabic: 'س',
      fathahArabic: 'سَ',
      kasrahArabic: 'سِ',
      dhammahArabic: 'سُ',
      nameId: 'Sin',
      readA: 'Sa',
      readI: 'Si',
      readU: 'Su',
      shapeHint: 'Punya gigi kecil seperti ombak lalu mangkuk besar.',
    ),
    HijaiyahLetter(
      id: 'syin',
      arabic: 'ش',
      fathahArabic: 'شَ',
      kasrahArabic: 'شِ',
      dhammahArabic: 'شُ',
      nameId: 'Syin',
      readA: 'Sya',
      readI: 'Syi',
      readU: 'Syu',
      shapeHint: 'Seperti Sin dengan tiga titik di atasnya.',
    ),
    HijaiyahLetter(
      id: 'shod',
      arabic: 'ص',
      fathahArabic: 'صَ',
      kasrahArabic: 'صِ',
      dhammahArabic: 'صُ',
      nameId: 'Shod',
      readA: 'Sho',
      readI: 'Shi',
      readU: 'Shu',
      shapeHint: 'Kepala lonjong tanpa titik diikuti mangkuk besar.',
    ),
    HijaiyahLetter(
      id: 'dhod',
      arabic: 'ض',
      fathahArabic: 'ضَ',
      kasrahArabic: 'ضِ',
      dhammahArabic: 'ضُ',
      nameId: 'Dhod',
      readA: 'Dho',
      readI: 'Dhi',
      readU: 'Dhu',
      shapeHint: 'Seperti Shod dengan satu titik di atas kepala.',
    ),
    HijaiyahLetter(
      id: 'tho',
      arabic: 'ط',
      fathahArabic: 'طَ',
      kasrahArabic: 'طِ',
      dhammahArabic: 'طُ',
      nameId: 'Tho',
      readA: 'Tho',
      readI: 'Thi',
      readU: 'Thu',
      shapeHint: 'Bentuk lonjong dengan tiang tegak di atasnya.',
    ),
    HijaiyahLetter(
      id: 'zho',
      arabic: 'ظ',
      fathahArabic: 'ظَ',
      kasrahArabic: 'ظِ',
      dhammahArabic: 'ظُ',
      nameId: 'Zho',
      readA: 'Zho',
      readI: 'Zhi',
      readU: 'Zhu',
      shapeHint: 'Seperti Tho ditambah satu titik di samping tiang.',
    ),
    HijaiyahLetter(
      id: 'ain',
      arabic: 'ع',
      fathahArabic: 'عَ',
      kasrahArabic: 'عِ',
      dhammahArabic: 'عُ',
      nameId: 'Ain',
      readA: "'A",
      readI: "'I",
      readU: "'U",
      shapeHint: 'Lengkungan kecil di atas dan lengkungan besar di bawah.',
    ),
    HijaiyahLetter(
      id: 'ghoin',
      arabic: 'غ',
      fathahArabic: 'غَ',
      kasrahArabic: 'غِ',
      dhammahArabic: 'غُ',
      nameId: 'Ghoin',
      readA: 'Gho',
      readI: 'Ghi',
      readU: 'Ghu',
      shapeHint: 'Seperti Ain dengan satu titik di atas.',
    ),
    HijaiyahLetter(
      id: 'fa',
      arabic: 'ف',
      fathahArabic: 'فَ',
      kasrahArabic: 'فِ',
      dhammahArabic: 'فُ',
      nameId: 'Fa',
      readA: 'Fa',
      readI: 'Fi',
      readU: 'Fu',
      shapeHint: 'Kepala bulat kecil dengan satu titik di atas dan ekor mendatar.',
    ),
    HijaiyahLetter(
      id: 'qof',
      arabic: 'ق',
      fathahArabic: 'قَ',
      kasrahArabic: 'قِ',
      dhammahArabic: 'قُ',
      nameId: 'Qof',
      readA: 'Qo',
      readI: 'Qi',
      readU: 'Qu',
      shapeHint: 'Kepala bulat dengan dua titik di atas dan mangkuk dalam.',
    ),
    HijaiyahLetter(
      id: 'kaf',
      arabic: 'ك',
      fathahArabic: 'كَ',
      kasrahArabic: 'كِ',
      dhammahArabic: 'كُ',
      nameId: 'Kaf',
      readA: 'Ka',
      readI: 'Ki',
      readU: 'Ku',
      shapeHint: 'Tiang tinggi melengkung dengan tanda kecil di dalamnya.',
    ),
    HijaiyahLetter(
      id: 'lam',
      arabic: 'ل',
      fathahArabic: 'لَ',
      kasrahArabic: 'لِ',
      dhammahArabic: 'لُ',
      nameId: 'Lam',
      readA: 'La',
      readI: 'Li',
      readU: 'Lu',
      shapeHint: 'Seperti gagang payung terbalik tanpa titik.',
    ),
    HijaiyahLetter(
      id: 'mim',
      arabic: 'م',
      fathahArabic: 'مَ',
      kasrahArabic: 'مِ',
      dhammahArabic: 'مُ',
      nameId: 'Mim',
      readA: 'Ma',
      readI: 'Mi',
      readU: 'Mu',
      shapeHint: 'Bulatan kecil di atas lalu ekor turun ke bawah.',
    ),
    HijaiyahLetter(
      id: 'nun',
      arabic: 'ن',
      fathahArabic: 'نَ',
      kasrahArabic: 'نِ',
      dhammahArabic: 'نُ',
      nameId: 'Nun',
      readA: 'Na',
      readI: 'Ni',
      readU: 'Nu',
      shapeHint: 'Mangkuk bulat dengan satu titik di tengah atas.',
    ),
    HijaiyahLetter(
      id: 'waw',
      arabic: 'و',
      fathahArabic: 'وَ',
      kasrahArabic: 'وِ',
      dhammahArabic: 'وُ',
      nameId: 'Waw',
      readA: 'Wa',
      readI: 'Wi',
      readU: 'Wu',
      shapeHint: 'Kepala bulat seperti angka sembilan melengkung.',
    ),
    HijaiyahLetter(
      id: 'haa',
      arabic: 'ه',
      fathahArabic: 'هَ',
      kasrahArabic: 'هِ',
      dhammahArabic: 'هُ',
      nameId: 'Ha',
      readA: 'Ha',
      readI: 'Hi',
      readU: 'Hu',
      shapeHint: 'Bulatan lembut seperti lingkaran kecil tanpa titik.',
    ),
    HijaiyahLetter(
      id: 'ya',
      arabic: 'ي',
      fathahArabic: 'يَ',
      kasrahArabic: 'يِ',
      dhammahArabic: 'يُ',
      nameId: 'Ya',
      readA: 'Ya',
      readI: 'Yi',
      readU: 'Yu',
      shapeHint: 'Seperti bebek berenang dengan dua titik di bawah.',
    ),
  ];
}
