enum IslandKind {
  phoneme,
  syllable,
  wordBuilder,
}

class PhonicsItem {
  const PhonicsItem({
    required this.id,
    required this.display,
    required this.spokenPrompt,
    required this.phoneticHint,
    required this.anchorWord,
    required this.mouthTip,
    this.parts = const [],
    this.distractors = const [],
  });

  final String id;
  final String display;
  final String spokenPrompt;
  final String phoneticHint;
  final String anchorWord;

  // In word-building lessons the anchor is a clue, not the pictured noun.
  String get pictureWord => id.startsWith('kata_') ? display : anchorWord;

  final String mouthTip;
  // Used in Pulau Suku Kata (consonant + vowel) and Pulau Kata (ordered syllables).
  final List<String> parts;
  // Extra distractors for word-building or sound-matching tiles.
  final List<String> distractors;
}

class PhonicsLesson {
  const PhonicsLesson({
    required this.id,
    required this.islandId,
    required this.kind,
    required this.orderLabel,
    required this.title,
    required this.subtitle,
    required this.ctaLabel,
    required this.offScreenTip,
    required this.items,
  });

  final String id;
  final String islandId;
  final IslandKind kind;
  final String orderLabel;
  final String title;
  final String subtitle;
  final String ctaLabel;
  final String offScreenTip;
  final List<PhonicsItem> items;
}

class PhonicsIsland {
  const PhonicsIsland({
    required this.id,
    required this.kind,
    required this.numberLabel,
    required this.name,
    required this.tagline,
    required this.habitatNote,
    required this.lessons,
  });

  final String id;
  final IslandKind kind;
  final String numberLabel;
  final String name;
  final String tagline;
  final String habitatNote;
  final List<PhonicsLesson> lessons;
}

class NusantaraCurriculum {
  static const List<PhonicsIsland> islands = [
    PhonicsIsland(
      id: 'pulau_bunyi',
      kind: IslandKind.phoneme,
      numberLabel: 'Pulau 1',
      name: 'Pulau Bunyi Rimba',
      tagline: 'Kenali bunyi asli huruf vokal dan konsonan Bahasa Indonesia.',
      habitatNote: 'Hutan hujan tempat Tarsius Kecil mendengarkan bunyi huruf satu per satu.',
      lessons: [
        PhonicsLesson(
          id: 'bunyi_vokal',
          islandId: 'pulau_bunyi',
          kind: IslandKind.phoneme,
          orderLabel: 'Pos 1.1',
          title: 'Lima Bunyi Vokal',
          subtitle: 'Dengar dan tirukan bunyi a, i, u, e, o dengan bentuk mulut yang jelas.',
          ctaLabel: 'Mulai Pos Bunyi Vokal',
          offScreenTip: 'Ajak anak menunjuk benda di rumah sambil membunyikan huruf awalnya: a untuk air, i untuk ikan.',
          items: [
            PhonicsItem(
              id: 'vokal_a',
              display: 'a',
              spokenPrompt: 'aaa, seperti pada kata ayam',
              phoneticHint: 'Bunyi: aaa',
              anchorWord: 'ayam',
              mouthTip: 'Buka mulut lebar dan keluarkan suara aaa.',
              distractors: ['i', 'u', 'o'],
            ),
            PhonicsItem(
              id: 'vokal_i',
              display: 'i',
              spokenPrompt: 'iii, seperti pada kata ikan',
              phoneticHint: 'Bunyi: iii',
              anchorWord: 'ikan',
              mouthTip: 'Tarik sudut bibir seperti tersenyum sambil berbunyi iii.',
              distractors: ['a', 'e', 'u'],
            ),
            PhonicsItem(
              id: 'vokal_u',
              display: 'u',
              spokenPrompt: 'uuu, seperti pada kata udang',
              phoneticHint: 'Bunyi: uuu',
              anchorWord: 'udang',
              mouthTip: 'Majukan bibir membulat kecil sambil berbunyi uuu.',
              distractors: ['o', 'a', 'i'],
            ),
            PhonicsItem(
              id: 'vokal_e',
              display: 'e',
              spokenPrompt: 'eee, seperti pada kata elang',
              phoneticHint: 'Bunyi: eee',
              anchorWord: 'elang',
              mouthTip: 'Buka mulut sedikit santai lalu ucapkan eee.',
              distractors: ['i', 'a', 'o'],
            ),
            PhonicsItem(
              id: 'vokal_o',
              display: 'o',
              spokenPrompt: 'ooo, seperti pada kata ombak',
              phoneticHint: 'Bunyi: ooo',
              anchorWord: 'ombak',
              mouthTip: 'Bulatkan mulut seperti huruf o lalu ucapkan ooo.',
              distractors: ['u', 'a', 'e'],
            ),
          ],
        ),
        PhonicsLesson(
          id: 'bunyi_bibir',
          islandId: 'pulau_bunyi',
          kind: IslandKind.phoneme,
          orderLabel: 'Pos 1.2',
          title: 'Bunyi Bibir: b, m, p',
          subtitle: 'Rasakan dua bibir bertemu saat membunyikan huruf b, m, dan p.',
          ctaLabel: 'Mulai Pos Bunyi Bibir',
          offScreenTip: 'Main tebak gerak bibir tanpa suara: katupkan bibir untuk huruf m seperti gumaman mmm.',
          items: [
            PhonicsItem(
              id: 'konsonan_b',
              display: 'b',
              spokenPrompt: 'beh, seperti awal kata bola',
              phoneticHint: 'Bunyi awal: b (bola)',
              anchorWord: 'bola',
              mouthTip: 'Rapatkan bibir lalu lepaskan ringan. Perut huruf b menghadap ke kanan.',
              distractors: ['p', 'm', 'd'],
            ),
            PhonicsItem(
              id: 'konsonan_m',
              display: 'm',
              spokenPrompt: 'emmm, seperti awal kata mangga',
              phoneticHint: 'Bunyi dengung: mmm (mangga)',
              anchorWord: 'mangga',
              mouthTip: 'Tutup bibir rapat dan dengungkan suara mmm seperti mencium harum mangga.',
              distractors: ['n', 'b', 'p'],
            ),
            PhonicsItem(
              id: 'konsonan_p',
              display: 'p',
              spokenPrompt: 'peh, seperti awal kata pohon',
              phoneticHint: 'Bunyi hembus: p (pohon)',
              anchorWord: 'pohon',
              mouthTip: 'Rapatkan bibir lalu hembuskan angin kecil. Kaki huruf p turun ke bawah.',
              distractors: ['b', 'm', 'k'],
            ),
          ],
        ),
        PhonicsLesson(
          id: 'bunyi_lidah',
          islandId: 'pulau_bunyi',
          kind: IslandKind.phoneme,
          orderLabel: 'Pos 1.3',
          title: 'Bunyi Lidah: d, k, l, n, s, t',
          subtitle: 'Bedakan bentuk huruf d dan b, serta kenali desis huruf s.',
          ctaLabel: 'Mulai Pos Bunyi Lidah',
          offScreenTip: 'Tulis huruf b dan d besar di kertas, lalu ajak anak menaruh kancing di perut masing-masing huruf.',
          items: [
            PhonicsItem(
              id: 'konsonan_d',
              display: 'd',
              spokenPrompt: 'deh, seperti awal kata daun',
              phoneticHint: 'Bunyi awal: d (daun)',
              anchorWord: 'daun',
              mouthTip: 'Sentuhkan ujung lidah ke langit mulut depan. Perut huruf d menghadap ke kiri.',
              distractors: ['b', 't', 'l'],
            ),
            PhonicsItem(
              id: 'konsonan_k',
              display: 'k',
              spokenPrompt: 'keh, seperti awal kata kancil',
              phoneticHint: 'Bunyi awal: k (kancil)',
              anchorWord: 'kancil',
              mouthTip: 'Angkat pangkal lidah sedikit dan ucapkan bunyi pendek k.',
              distractors: ['t', 'p', 's'],
            ),
            PhonicsItem(
              id: 'konsonan_l',
              display: 'l',
              spokenPrompt: 'elll, seperti awal kata laut',
              phoneticHint: 'Bunyi alir: lll (laut)',
              anchorWord: 'laut',
              mouthTip: 'Tempelkan ujung lidah di belakang gigi atas sambil bersuara lll.',
              distractors: ['n', 't', 'd'],
            ),
            PhonicsItem(
              id: 'konsonan_n',
              display: 'n',
              spokenPrompt: 'ennn, seperti awal kata nanas',
              phoneticHint: 'Bunyi awal: nnn (nanas)',
              anchorWord: 'nanas',
              mouthTip: 'Huruf n punya satu lengkungan di atas, bunyinya nnn.',
              distractors: ['m', 'l', 'u'],
            ),
            PhonicsItem(
              id: 'konsonan_s',
              display: 's',
              spokenPrompt: 'esss, seperti awal kata semut',
              phoneticHint: 'Bunyi desis: sss (semut)',
              anchorWord: 'semut',
              mouthTip: 'Rapatkan gigi dan tiupkan bunyi mendesis halus sss.',
              distractors: ['k', 't', 'n'],
            ),
            PhonicsItem(
              id: 'konsonan_t',
              display: 't',
              spokenPrompt: 'teh, seperti awal kata tarsius',
              phoneticHint: 'Bunyi ketuk: t (tarsius)',
              anchorWord: 'tarsius',
              mouthTip: 'Ketukkan ujung lidah ringan di belakang gigi atas untuk huruf t.',
              distractors: ['d', 'l', 'k'],
            ),
          ],
        ),
      ],
    ),
    PhonicsIsland(
      id: 'pulau_suku_kata',
      kind: IslandKind.syllable,
      numberLabel: 'Pulau 2',
      name: 'Pulau Suku Kata Teluk',
      tagline: 'Gabungkan konsonan dan vokal langsung menjadi suku kata terbuka tanpa mengeja nama huruf.',
      habitatNote: 'Teluk tenang tempat dua keping perahu huruf bertemu menjadi satu bunyi utuh.',
      lessons: [
        PhonicsLesson(
          id: 'suku_ba_ma',
          islandId: 'pulau_suku_kata',
          kind: IslandKind.syllable,
          orderLabel: 'Pos 2.1',
          title: 'Keluarga ba-bi-bu & ma-mi-mu',
          subtitle: 'Satukan bunyi b dan m dengan vokal hingga terbaca langsung tanpa dieja.',
          ctaLabel: 'Mulai Pos Suku Kata ba & ma',
          offScreenTip: 'Tepuk tangan sekali setiap mengucapkan satu suku kata: ba (tepuk), bi (tepuk), bu (tepuk).',
          items: [
            PhonicsItem(
              id: 'suku_ba',
              display: 'ba',
              spokenPrompt: 'ba, seperti pada batu',
              phoneticHint: 'b + a menjadi ba',
              anchorWord: 'batu',
              mouthTip: 'Dari bibir rapat huruf b langsung buka mulut lebar menjadi ba.',
              parts: ['b', 'a'],
              distractors: ['bi', 'bu', 'ma'],
            ),
            PhonicsItem(
              id: 'suku_bi',
              display: 'bi',
              spokenPrompt: 'bi, seperti pada biru',
              phoneticHint: 'b + i menjadi bi',
              anchorWord: 'biru',
              mouthTip: 'Dari bibir rapat huruf b langsung tarik senyum menjadi bi.',
              parts: ['b', 'i'],
              distractors: ['ba', 'bu', 'mi'],
            ),
            PhonicsItem(
              id: 'suku_bu',
              display: 'bu',
              spokenPrompt: 'bu, seperti pada buku',
              phoneticHint: 'b + u menjadi bu',
              anchorWord: 'buku',
              mouthTip: 'Dari bibir rapat huruf b langsung bulatkan bibir menjadi bu.',
              parts: ['b', 'u'],
              distractors: ['ba', 'bo', 'mu'],
            ),
            PhonicsItem(
              id: 'suku_ma',
              display: 'ma',
              spokenPrompt: 'ma, seperti pada mata',
              phoneticHint: 'm + a menjadi ma',
              anchorWord: 'mata',
              mouthTip: 'Dengungkan mmm sebentar lalu buka mulut lebar menjadi ma.',
              parts: ['m', 'a'],
              distractors: ['mi', 'ba', 'mo'],
            ),
            PhonicsItem(
              id: 'suku_mi',
              display: 'mi',
              spokenPrompt: 'mi, seperti pada minum',
              phoneticHint: 'm + i menjadi mi',
              anchorWord: 'minum',
              mouthTip: 'Dengungkan mmm lalu tersenyum menjadi mi.',
              parts: ['m', 'i'],
              distractors: ['ma', 'mu', 'bi'],
            ),
            PhonicsItem(
              id: 'suku_mu',
              display: 'mu',
              spokenPrompt: 'mu, seperti pada mulut',
              phoneticHint: 'm + u menjadi mu',
              anchorWord: 'mulut',
              mouthTip: 'Dengungkan mmm lalu majukan bibir membulat menjadi mu.',
              parts: ['m', 'u'],
              distractors: ['ma', 'mi', 'bu'],
            ),
          ],
        ),
        PhonicsLesson(
          id: 'suku_pa_da',
          islandId: 'pulau_suku_kata',
          kind: IslandKind.syllable,
          orderLabel: 'Pos 2.2',
          title: 'Keluarga pa-pi-pu & da-di-du',
          subtitle: 'Latih ketepatan membaca suku kata awal p dan d tanpa tertukar.',
          ctaLabel: 'Mulai Pos Suku Kata pa & da',
          offScreenTip: 'Cari benda di dapur bersama anak yang berawalan pa (panci) atau da (dapur, daun).',
          items: [
            PhonicsItem(
              id: 'suku_pa',
              display: 'pa',
              spokenPrompt: 'pa, seperti pada padi',
              phoneticHint: 'p + a menjadi pa',
              anchorWord: 'padi',
              mouthTip: 'Perhatikan kaki huruf p turun ke bawah, lalu baca pa.',
              parts: ['p', 'a'],
              distractors: ['pi', 'da', 'ba'],
            ),
            PhonicsItem(
              id: 'suku_pi',
              display: 'pi',
              spokenPrompt: 'pi, seperti pada pisang',
              phoneticHint: 'p + i menjadi pi',
              anchorWord: 'pisang',
              mouthTip: 'Gabungkan bunyi p dan i langsung menjadi pi.',
              parts: ['p', 'i'],
              distractors: ['pa', 'pu', 'di'],
            ),
            PhonicsItem(
              id: 'suku_po',
              display: 'po',
              spokenPrompt: 'po, seperti pada pohon',
              phoneticHint: 'p + o menjadi po',
              anchorWord: 'pohon',
              mouthTip: 'Gabungkan bunyi p dengan mulut bulat o menjadi po.',
              parts: ['p', 'o'],
              distractors: ['pa', 'do', 'bo'],
            ),
            PhonicsItem(
              id: 'suku_da',
              display: 'da',
              spokenPrompt: 'da, seperti pada dagu',
              phoneticHint: 'd + a menjadi da',
              anchorWord: 'dagu',
              mouthTip: 'Perut huruf d di kiri, ketuk lidah dan buka mulut menjadi da.',
              parts: ['d', 'a'],
              distractors: ['di', 'pa', 'ba'],
            ),
            PhonicsItem(
              id: 'suku_di',
              display: 'di',
              spokenPrompt: 'di, seperti pada dinding',
              phoneticHint: 'd + i menjadi di',
              anchorWord: 'dinding',
              mouthTip: 'Gabungkan ketukan lidah d dengan senyum i menjadi di.',
              parts: ['d', 'i'],
              distractors: ['da', 'du', 'pi'],
            ),
            PhonicsItem(
              id: 'suku_du',
              display: 'du',
              spokenPrompt: 'du, seperti pada duri',
              phoneticHint: 'd + u menjadi du',
              anchorWord: 'duri',
              mouthTip: 'Gabungkan ketukan lidah d dengan bibir bulat u menjadi du.',
              parts: ['d', 'u'],
              distractors: ['da', 'di', 'pu'],
            ),
          ],
        ),
        PhonicsLesson(
          id: 'suku_ka_sa',
          islandId: 'pulau_suku_kata',
          kind: IslandKind.syllable,
          orderLabel: 'Pos 2.3',
          title: 'Keluarga ka-ki-ku & sa-si-su',
          subtitle: 'Bekal utama sebelum merangkai kata benda sehari-hari di Pulau Kata.',
          ctaLabel: 'Mulai Pos Suku Kata ka & sa',
          offScreenTip: 'Ucapkan suku kata pertama (misalnya ka...), lalu biarkan anak menyambung (...ki menjadi kaki).',
          items: [
            PhonicsItem(
              id: 'suku_ka',
              display: 'ka',
              spokenPrompt: 'ka, seperti pada kaki',
              phoneticHint: 'k + a menjadi ka',
              anchorWord: 'kaki',
              mouthTip: 'Bunyi k bertemu a langsung dibaca ka.',
              parts: ['k', 'a'],
              distractors: ['ki', 'ku', 'sa'],
            ),
            PhonicsItem(
              id: 'suku_ki',
              display: 'ki',
              spokenPrompt: 'ki, seperti pada kiri',
              phoneticHint: 'k + i menjadi ki',
              anchorWord: 'kiri',
              mouthTip: 'Bunyi k bertemu i langsung dibaca ki.',
              parts: ['k', 'i'],
              distractors: ['ka', 'ku', 'si'],
            ),
            PhonicsItem(
              id: 'suku_ku',
              display: 'ku',
              spokenPrompt: 'ku, seperti pada kuda',
              phoneticHint: 'k + u menjadi ku',
              anchorWord: 'kuda',
              mouthTip: 'Bunyi k bertemu u langsung dibaca ku.',
              parts: ['k', 'u'],
              distractors: ['ka', 'ko', 'su'],
            ),
            PhonicsItem(
              id: 'suku_sa',
              display: 'sa',
              spokenPrompt: 'sa, seperti pada sapi',
              phoneticHint: 's + a menjadi sa',
              anchorWord: 'sapi',
              mouthTip: 'Desis sss disambung mulut terbuka a menjadi sa.',
              parts: ['s', 'a'],
              distractors: ['si', 'su', 'ka'],
            ),
            PhonicsItem(
              id: 'suku_si',
              display: 'si',
              spokenPrompt: 'si, seperti pada sikat',
              phoneticHint: 's + i menjadi si',
              anchorWord: 'sikat',
              mouthTip: 'Desis sss disambung senyum i menjadi si.',
              parts: ['s', 'i'],
              distractors: ['sa', 'su', 'ki'],
            ),
            PhonicsItem(
              id: 'suku_su',
              display: 'su',
              spokenPrompt: 'su, seperti pada susu',
              phoneticHint: 's + u menjadi su',
              anchorWord: 'susu',
              mouthTip: 'Desis sss disambung bibir bulat u menjadi su.',
              parts: ['s', 'u'],
              distractors: ['sa', 'si', 'ku'],
            ),
          ],
        ),
      ],
    ),
    PhonicsIsland(
      id: 'pulau_kata',
      kind: IslandKind.wordBuilder,
      numberLabel: 'Pulau 3',
      name: 'Pulau Kata Dermaga',
      tagline: 'Rangkai dua keping suku kata menjadi kata bermakna yang dekat dengan keseharian anak.',
      habitatNote: 'Dermaga kayu tempat keping suku kata disusun menjadi cerita pendek.',
      lessons: [
        PhonicsLesson(
          id: 'kata_benda_dekat',
          islandId: 'pulau_kata',
          kind: IslandKind.wordBuilder,
          orderLabel: 'Pos 3.1',
          title: 'Benda di Sekitar Kita',
          subtitle: 'Susun dua suku kata terbuka menjadi nama benda di kamar dan ruang belajar.',
          ctaLabel: 'Mulai Pos Kata Benda Dekat',
          offScreenTip: 'Tempel kertas kecil bertuliskan su-ku ka-ta pada buku, meja, dan bola asli di rumah.',
          items: [
            PhonicsItem(
              id: 'kata_buku',
              display: 'buku',
              spokenPrompt: 'buku',
              phoneticHint: 'bu + ku',
              anchorWord: 'Benda berhalaman tempat kita membaca cerita.',
              mouthTip: 'Baca keping pertama bu, lalu sambung ku menjadi buku.',
              parts: ['bu', 'ku'],
              distractors: ['ba', 'ki'],
            ),
            PhonicsItem(
              id: 'kata_bola',
              display: 'bola',
              spokenPrompt: 'bola',
              phoneticHint: 'bo + la',
              anchorWord: 'Benda bulat yang bisa digelindingkan dan ditendang.',
              mouthTip: 'Baca bo lalu sambung la menjadi bola.',
              parts: ['bo', 'la'],
              distractors: ['bu', 'li'],
            ),
            PhonicsItem(
              id: 'kata_baju',
              display: 'baju',
              spokenPrompt: 'baju',
              phoneticHint: 'ba + ju',
              anchorWord: 'Pakaian yang kita kenakan di badan setiap hari.',
              mouthTip: 'Baca ba lalu sambung ju menjadi baju.',
              parts: ['ba', 'ju'],
              distractors: ['bi', 'ja'],
            ),
            PhonicsItem(
              id: 'kata_meja',
              display: 'meja',
              spokenPrompt: 'meja',
              phoneticHint: 'me + ja',
              anchorWord: 'Tempat kita menaruh buku saat menggambar atau menulis.',
              mouthTip: 'Baca me lalu sambung ja menjadi meja.',
              parts: ['me', 'ja'],
              distractors: ['ma', 'ju'],
            ),
          ],
        ),
        PhonicsLesson(
          id: 'kata_tubuh_makan',
          islandId: 'pulau_kata',
          kind: IslandKind.wordBuilder,
          orderLabel: 'Pos 3.2',
          title: 'Anggota Tubuh & Bekal Makan',
          subtitle: 'Rangkai kata dua suku kata tentang tubuh dan makanan sehat.',
          ctaLabel: 'Mulai Pos Kata Tubuh & Bekal',
          offScreenTip: 'Saat sarapan, ajak anak menebak dua suku kata dari menu di piring seperti na-si atau su-su.',
          items: [
            PhonicsItem(
              id: 'kata_mata',
              display: 'mata',
              spokenPrompt: 'mata',
              phoneticHint: 'ma + ta',
              anchorWord: 'Indra yang kita gunakan untuk melihat warna dan huruf.',
              mouthTip: 'Baca ma lalu sambung ta menjadi mata.',
              parts: ['ma', 'ta'],
              distractors: ['mi', 'tu'],
            ),
            PhonicsItem(
              id: 'kata_kaki',
              display: 'kaki',
              spokenPrompt: 'kaki',
              phoneticHint: 'ka + ki',
              anchorWord: 'Anggota tubuh untuk melangkah dan berlari.',
              mouthTip: 'Baca ka lalu sambung ki menjadi kaki.',
              parts: ['ka', 'ki'],
              distractors: ['ku', 'ka'],
            ),
            PhonicsItem(
              id: 'kata_susu',
              display: 'susu',
              spokenPrompt: 'susu',
              phoneticHint: 'su + su',
              anchorWord: 'Minuman putih hangat di gelas pagi hari.',
              mouthTip: 'Dua suku kata kembar: su ditambah su menjadi susu.',
              parts: ['su', 'su'],
              distractors: ['sa', 'si'],
            ),
            PhonicsItem(
              id: 'kata_nasi',
              display: 'nasi',
              spokenPrompt: 'nasi',
              phoneticHint: 'na + si',
              anchorWord: 'Makanan pokok hangat yang berasal dari bulir padi.',
              mouthTip: 'Baca na lalu sambung si menjadi nasi.',
              parts: ['na', 'si'],
              distractors: ['ni', 'sa'],
            ),
          ],
        ),
        PhonicsLesson(
          id: 'kata_alam_nusantara',
          islandId: 'pulau_kata',
          kind: IslandKind.wordBuilder,
          orderLabel: 'Pos 3.3',
          title: 'Alam & Satwa Sekitar',
          subtitle: 'Susun kata benda alam yang ditemui Tarsius Kecil di perjalanan.',
          ctaLabel: 'Mulai Pos Kata Alam',
          offScreenTip: 'Saat jalan pagi, minta anak menyebutkan benda alam dua suku kata seperti ba-tu atau pa-di.',
          items: [
            PhonicsItem(
              id: 'kata_kuda',
              display: 'kuda',
              spokenPrompt: 'kuda',
              phoneticHint: 'ku + da',
              anchorWord: 'Hewan berkaki empat yang berlari kencang di padang rumput.',
              mouthTip: 'Baca ku lalu sambung da menjadi kuda.',
              parts: ['ku', 'da'],
              distractors: ['ka', 'du'],
            ),
            PhonicsItem(
              id: 'kata_sapi',
              display: 'sapi',
              spokenPrompt: 'sapi',
              phoneticHint: 'sa + pi',
              anchorWord: 'Hewan ternak pemakan rumput penghasil susu.',
              mouthTip: 'Baca sa lalu sambung pi menjadi sapi.',
              parts: ['sa', 'pi'],
              distractors: ['si', 'pa'],
            ),
            PhonicsItem(
              id: 'kata_padi',
              display: 'padi',
              spokenPrompt: 'padi',
              phoneticHint: 'pa + di',
              anchorWord: 'Tanaman menguning di sawah sebelum diolah menjadi beras.',
              mouthTip: 'Baca pa lalu sambung di menjadi padi.',
              parts: ['pa', 'di'],
              distractors: ['pi', 'da'],
            ),
            PhonicsItem(
              id: 'kata_batu',
              display: 'batu',
              spokenPrompt: 'batu',
              phoneticHint: 'ba + tu',
              anchorWord: 'Benda keras alami di tepi sungai dan pantai.',
              mouthTip: 'Baca ba lalu sambung tu menjadi batu.',
              parts: ['ba', 'tu'],
              distractors: ['bu', 'ta'],
            ),
          ],
        ),
      ],
    ),
  ];

  static PhonicsLesson? findLessonById(String id) {
    for (final island in islands) {
      for (final lesson in island.lessons) {
        if (lesson.id == id) return lesson;
      }
    }
    return null;
  }

  static PhonicsItem? findItemById(String id) {
    for (final island in islands) {
      for (final lesson in island.lessons) {
        for (final item in lesson.items) {
          if (item.id == id) return item;
        }
      }
    }
    return null;
  }

  static int get totalLessonsCount =>
      islands.fold(0, (sum, island) => sum + island.lessons.length);
}
