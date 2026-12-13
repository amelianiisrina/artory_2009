# Artory 2009

Artory merupakan aplikasi mobile berbasis Flutter yang dikembangkan untuk membantu pengguna menjelajahi berbagai karya seni dari Art Institute of Chicago. Pengguna dapat melihat informasi karya seni, menyimpan karya favorit, serta menguji pengetahuan tentang seni melalui permainan tebak karya seni.

## Fitur Aplikasi

- **Autentikasi Pengguna** — Pengguna dapat melakukan registrasi, login, dan logout menggunakan Firebase Authentication.
- **Eksplorasi Karya Seni** — Menampilkan koleksi karya seni yang diperoleh dari Art Institute of Chicago.
- **Detail Karya Seni** — Menampilkan informasi karya seni, seperti judul, nama seniman, tahun, medium, dan deskripsi.
- **Pencarian Karya Seni** — Memungkinkan pengguna mencari karya seni dari koleksi yang telah dimuat.
- **Infinite Scrolling** — Memuat lebih banyak karya seni secara otomatis ketika pengguna menggulir halaman.
- **Favorit** — Pengguna dapat menyimpan dan menghapus karya seni favorit. Data favorit disimpan secara lokal dan dipisahkan berdasarkan akun pengguna.
- **Guess the Artwork** — Permainan pilihan ganda untuk menguji pengetahuan pengguna mengenai karya seni dan senimannya.
- **Mode Gelap** — Menyediakan pilihan tema terang dan gelap dengan preferensi yang tersimpan.

## Halaman Aplikasi

Artory memiliki beberapa halaman utama, yaitu:

- Login
- Register
- Explore
- Detail Karya Seni
- Favorites
- Profile
- Guess the Artwork
- Permainan Kuis
- Hasil Kuis

## Teknologi yang Digunakan

| Teknologi | Kegunaan |
|---|---|
| Flutter dan Dart | Pengembangan aplikasi mobile |
| Provider | Pengelolaan state aplikasi |
| Firebase Authentication | Registrasi dan autentikasi pengguna |
| SQLite (sqflite) | Penyimpanan data favorit secara lokal |
| SharedPreferences | Penyimpanan preferensi tema |
| HTTP | Komunikasi dengan REST API |
| Art Institute of Chicago API | Sumber data karya seni |

## Integrasi API

Artory menggunakan **Art Institute of Chicago API** untuk memperoleh data karya seni.

- Dokumentasi API: [https://api.artic.edu/docs/](https://api.artic.edu/docs/)
- Base URL: `https://api.artic.edu/api/v1`
- Endpoint: `/artworks/search`
- Metode HTTP: `GET`

Data diperoleh dalam format JSON yang mencakup informasi seperti judul karya, nama seniman, tahun, medium, deskripsi, dan identitas gambar.

Aplikasi juga menerapkan pagination untuk memuat data karya seni secara bertahap ketika pengguna menjelajahi halaman Explore.

## Struktur Proyek

```text
lib/
├── auth/
├── models/
├── pages/
├── providers/
├── services/
├── theme/
├── widgets/
├── app.dart
├── firebase_options.dart
└── main.dart

assets/
├── fonts/
└── images/

test/
├── models/
├── services/
├── pages/
└── widget_test.dart
```

## Menjalankan Aplikasi

Untuk menjalankan proyek melalui Flutter:

```bash
flutter pub get
flutter run
```

Pastikan Flutter SDK dan konfigurasi Firebase telah tersedia.

## Pengujian

Pengujian aplikasi dapat dijalankan menggunakan perintah:

```bash
flutter analyze
flutter test
```

## Informasi APK

Artory telah dikembangkan hingga tahap build release APK.

Untuk menggunakan aplikasi, pengguna dapat memasang file APK yang disediakan secara terpisah dari repository.

## Informasi Proyek

| Keterangan | Detail |
|---|---|
| Nama Aplikasi | Artory 2009 |
| Nama Proyek | artory_2009 |
| Application ID | `dev.appmob.melia.artory_2009` |
| Framework | Flutter |
| Sumber Data | Art Institute of Chicago API |

## Sumber Data

Data karya seni diperoleh melalui [Art Institute of Chicago API](https://api.artic.edu/docs/).