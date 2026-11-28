# DESIGN.md: PustakaCilik

## Design Read
Reading this as: aplikasi edukasi fonik dan membaca interaktif (PustakaCilik) untuk anak usia 3 sampai 7 tahun beserta orang tua pendampingnya, dalam gaya buku cerita tropis Nusantara yang hangat dan tenang, dial `ENERGY 2 / RHYTHM 2 / MOTION 1`.

## Identitas & Karakter Produk
- **Nama Produk:** PustakaCilik
- **Maskot Utama:** Tarsius Kecil (digambar menggunakan ilustrasi vektor geometris kustom `CustomPainter` dengan mata bulat khas tarsius dan daun tropis kecil, tanpa memakai aset stok pihak ketiga).
- **Dunia Belajar:** Kepulauan Nusantara ramah anak dengan 3 pulau bertahap:
  1. **Pulau Bunyi:** Mengenal bunyi fonem huruf vokal dan konsonan Bahasa Indonesia (bukan sekadar nama abjad, melainkan bunyi baca sebenarnya).
  2. **Pulau Suku Kata:** Menggabungkan konsonan dan vokal menjadi suku kata terbuka (`ba`, `bi`, `bu`, `be`, `bo`, dst.) secara visual dan audio.
  3. **Pulau Kata:** Merangkai keping suku kata menjadi kata benda konkret sehari-hari tanpa batas waktu atau sistem kalah.
- **Keunggulan Fungsional (Menutupi Celah Aplikasi Sejenis):**
  - **Fonik Bertahap & Suara Bahasa Indonesia:** Panduan ucap menggunakan sintesis suara Bahasa Indonesia (`id-ID`) lintas platform (Web Speech API di browser & Flutter TTS di Android/iOS) ditambah umpan balik visual suku kata.
  - **Latihan Ulang Pintar (Smart Review):** Mencatat butir materi yang sempat salah pilih atau meminta petunjuk, lalu menyajikannya di dermaga latihan ulang tanpa memberi label negatif pada anak.
  - **Multi-Profil Anak Offline:** Menyimpan profil terpisah untuk kakak dan adik langsung di perangkat (`shared_preferences`) tanpa wajib membuat akun.
  - **Pojok Orang Tua dengan Gerbang Hitungan:** Menyajikan data progres asli per pulau, daftar materi yang sudah lancar vs perlu diulang, serta ide permainan lisan tanpa layar yang sesuai progres anak.

## Tiga Dial Liveliness
- **ENERGY 2 (Balanced):** Ramah dan hangat seperti halaman buku cerita bergambar, tidak bising oleh warna neon dan tidak kaku seperti aplikasi administrasi.
- **RHYTHM 2 (Consistent with intentional breaks):** Tata letak kartu pulau bervariasi mengikuti alur perjalanan peta (kartu utama pulau aktif tampil penuh sebagai titik fokus, diikuti jalur pulau pendamping dan bilah dermaga latihan ulang).
- **MOTION 1 (Calm interaction states):** Gerakan hanya muncul saat pengguna menyentuh tombol, memilih keping suku kata, atau berpindah halaman; tidak ada animasi berdenyut tanpa henti (`infinite pulse/float`) agar fokus anak tidak terpecah dan mematuhi `prefers-reduced-motion`.

## Palet Warna & Kontras (WCAG AA Terverifikasi)
Palet dibatasi pada 2 warna inti + 1 aksen terarah + warna dasar netral hangat (R-29):

### Mode Siang Cerita (Light Theme, Default)
Alasan pemilihan tema: warna kertas krem hangat mengurangi silau layar putih murni saat anak membaca huruf besar di siang hari.
- **Kertas Cerita (`#FBF6EC`):** Latar utama halaman.
- **Pasir Hangat (`#F3EADA`):** Permukaan kartu sekunder dan kotak keping baca.
- **Tinta Kayu (`#261F18`):** Teks utama (rasio kontras `15.09:1` di atas `#FBF6EC`, `13.62:1` di atas `#F3EADA`).
- **Tanah Teduh (`#594A3C`):** Teks penjelas sekunder (rasio kontras `7.89:1` di atas `#FBF6EC`).
- **Garis Batas Kontrol (`#7D6B55`):** Tepi tombol dan kartu interaktif (rasio non-teks `4.75:1` >= `3.0:1`).
- **Warna Inti 1, Hijau Rimba (`#1E5E43` dengan teks `#FFFFFF`, rasio `7.67:1`):** Identitas hutan tropis Nusantara dan penanda progres selesai.
- **Warna Inti 2, Terakota Kayu (`#9E472A` dengan teks `#FFFFFF`, rasio `6.20:1`):** Penanda elemen suku kata konsonan dan navigasi sekunder hangat.
- **Aksen Tunggal, Kuning Mangga (`#F2B830` dengan teks `#261F18`, rasio `9.04:1`, garis tepi `#946300` rasio `4.82:1`):** Hanya digunakan pada satu aksi utama (CTA utama di layar aktif) agar titik fokus jelas.

### Mode Malam Hutan Teduh (Dark Theme)
Alasan pemilihan tema: mendampingi sesi membaca sebelum tidur di kamar redup dengan kontras tetap aman di mata.
- **Hutan Malam (`#16201B`):** Latar utama gelap.
- **Kanopi Teduh (`#1F2E27`):** Permukaan kartu di mode gelap.
- **Krem Bulan (`#F4EFE6`):** Teks utama (rasio kontras `14.59:1` di atas `#16201B`).
- **Kabut Daun (`#B8C7BE`):** Teks sekunder (rasio kontras `9.51:1` di atas `#16201B`).
- **Garis Batas Kontrol Gelap (`#7E9488`):** Tepi elemen interaktif (rasio non-teks `5.16:1` >= `3.0:1`).
- **Hijau Rimba Malam (`#7AD6A2` dengan teks `#10241A`, rasio `9.28:1`):** Warna inti utama mode gelap.
- **Terakota Malam (`#F2A388` dengan teks `#261510`, rasio `8.66:1`):** Warna inti kedua mode gelap.
- **Kuning Mangga Malam (`#F5C445` dengan teks `#16201B`, rasio `10.24:1`):** Satu-satunya aksen CTA utama di mode gelap.

## Alasan Satu Baris untuk Keputusan Desain Utama (R-31)
- **Mengapa palet krem kertas, hijau rimba, dan kuning mangga:** Menciptakan suasana buku cerita alam Nusantara yang teduh di mata anak sekaligus memberi kontras tinggi untuk huruf baca.
- **Mengapa tata letak berpusat pada satu kartu pulau utama diikuti jalur bertahap:** Agar anak usia dini langsung tahu satu langkah belajar berikutnya tanpa bingung memilih dari banyak menu setara.
- **Mengapa tipografi bulat ramah baca (`Nunito` / sistem sans bulat bersih dengan spasi huruf lega):** Bentuk huruf `a`, `b`, `d`, `p`, `q` lebih mudah dibedakan oleh pembaca pemula dibanding huruf geometris sempit.
- **Mengapa skala spasi dan target sentuh minimal 52x52 px untuk anak (dan minimal 48x48 px untuk kontrol orang tua):** Menyesuaikan motorik jari anak usia 3 sampai 7 tahun agar tidak salah ketuk di layar ponsel maupun tablet.
- **Mengapa menggunakan kartu berkontur tepi tegas (`border 2px`) dengan bayangan tipis hanya pada kartu aktif:** Membedakan keping interaktif yang bisa ditekan dari latar cerita tanpa membuat seluruh halaman tampak melayang.
- **Mengapa ilustrasi vektor kustom Tarsius Kecil dan motif jejak daun:** Menjadi penanda identitas khas PustakaCilik yang konsisten di seluruh layar tanpa bergantung pada gambar stok generik.
- **Mengapa radius sudut dibedakan (`20px` untuk kartu pulau, `14px` untuk tombol & keping suku kata, `8px` untuk label status):** Menjaga hierarki bentuk antara wadah cerita, tombol tekan, dan penanda informasi (bukan serba kapsul/pill).
