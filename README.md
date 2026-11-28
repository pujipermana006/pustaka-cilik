# PustakaCilik

PustakaCilik adalah aplikasi belajar fonik, suku kata, dan membaca permulaan Bahasa Indonesia untuk anak usia 3 sampai 7 tahun bersama maskot Tarsius Kecil. Proyek ini dibangun dengan Flutter sehingga satu basis kode dapat dijalankan di Android, iOS, maupun peramban Web, serta langsung siap dipublikasikan ke Vercel.

Arah visual, rasio kontras WCAG AA, dan alasan keputusan desain terdokumentasi di [DESIGN.md](DESIGN.md).

## Apa yang Dipelajari Anak

Perjalanan belajar dibagi menjadi tiga pulau berurutan agar anak tidak melompat dari menghafal abjad langsung ke mengeja kata panjang:

1. Pulau Bunyi Rimba mengenalkan bunyi fonem vokal (`a, i, u, e, o`) dan konsonan (`b, m, p, d, k, l, n, s, t`) disertai panduan gerak bibir dan lidah.
2. Pulau Suku Kata Teluk melatih penggabungan konsonan dan vokal menjadi suku kata terbuka (`ba, bi, bu`, `ma, mi, mu`, `pa, da, ka, sa`) lewat keping interaktif yang bisa disentuh satu per satu.
3. Pulau Kata Dermaga mengajak anak menyusun keping suku kata menjadi nama benda konkret di sekitarnya (`buku`, `bola`, `mata`, `kuda`, `padi`) tanpa batas waktu dan tanpa sistem kalah.

Ketika anak membutuhkan percobaan kedua pada suatu bunyi atau kata, aplikasi otomatis menyimpannya ke Dermaga Ulang Pintar untuk dilatih kembali di sesi berikutnya. Satu perangkat juga dapat menyimpan beberapa profil anak sekaligus secara luring menggunakan penyimpanan lokal (`shared_preferences`) tanpa perlu mendaftar akun.

Untuk orang tua, tersedia Pojok Orang Tua di balik gerbang hitungan dewasa yang merangkum progres nyata tiap pulau, memisahkan butir yang sudah lancar dari yang perlu diulang, memberikan ide permainan lisan 3 menit tanpa layar sesuai pos terakhir anak, serta menyediakan pilihan tema Siang Cerita dan Malam Hutan Teduh.

## Menjalankan Proyek Secara Lokal

Pastikan Flutter SDK sudah terpasang di komputer Anda (`flutter --version`).

```bash
flutter pub get
flutter test
flutter run -d chrome
flutter run -d android
```

Untuk mengaktifkan folder target iOS di macOS dan memilih sertifikat Apple Development pribadi Anda, jalankan perintah berikut satu kali di terminal:

```bash
flutter create --platforms=ios .
flutter run -d ios
```

## Deploy Web Gratis ke Vercel

Vercel menyediakan subdomain publik gratis seperti `https://pustaka-cilik.vercel.app` lengkap dengan HTTPS, sehingga Anda bisa mempublikasikan versi web sebelum membeli domain sendiri.

### Cara 1: Unggah Hasil Build Lokal (Paling Cepat)
Kompilasi dilakukan di Mac Anda lalu isi folder `build/web` langsung dikirim ke Vercel:

```bash
flutter build web --release --no-wasm-dry-run
vercel deploy build/web --prod
```

Jika Vercel CLI belum terpasang, Anda dapat memasangnya lewat Homebrew (`brew install vercel-cli`).

### Cara 2: Otomatis dari Repositori GitHub
Proyek ini sudah menyertakan `vercel.json` dan `scripts/vercel_build.sh`. Cukup unggah proyek ke GitHub, pilih **Add New Project** di dashboard Vercel, lalu impor repositori tersebut. Vercel akan menjalankan `scripts/vercel_build.sh` dan menerbitkan direktori `build/web` secara otomatis.
