# Portofolio Mobile menggunakan Flutter

![CI](https://github.com/adreezadamica/myportofolio_mobile/actions/workflows/main.yaml/badge.svg)

## Deskripsi Proyek
Portofolio mobile yang mengambil data dari backend Django menggunakan Flutter. Berisi daftar proyek dan daftar pengalaman.

## Setup

1. `flutter pub get`
2. `dart run build_runner build --delete-conflicting-outputs`
3. `flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:8000` (database di pws masih kosong)

Backend: https://github.com/adreezadamica/myportofolio

### Tugas 8
1. `push()` menambahkan route baru di atas stack, sehingga route lama tetap ada di bawahnya dan user bisa kembali. `pushReplacement()` mengganti route teratas dengan route baru, jadi route teratas lama hilang dari stack. `pop()` membuang route teratas dan kembali ke route di bawahnya.
   
    Untuk membuka formulir dari action card saya memakai `Navigator.push()` ke `ExperienceFormPage`, sehingga tombol Back bawaan device/browser bisa kembali lagi ke halaman utama. Opsi Home di drawer memakai `pushReplacement()` ke `MyHomePage` agar halaman formulir yang sedang tampil diganti dengan halaman utama, sehingga pengguna kembali ke beranda.

2. `Scaffold` menyediakan kerangka halaman (AppBar, drawer, body) yang sama di setiap halaman, sehingga strukturnya konsisten. Selain itu, `LeftDrawer` dibuat sebagai widget terpisah di `lib/widgets/` dan dipakai ulang di halaman utama dan halaman formulir, jadi navigasi selalu sama. Contoh penggunaan warna tema di lebih dari satu halaman: `Theme.of(context).colorScheme.primary` dipakai sebagai warna AppBar di halaman utama dan halaman formulir, sehingga keduanya otomatis seragam dan berubah bersamaan jika tema di `main.dart` diganti. Selain itu, `LeftDrawer` yang sama (header `Colors.indigo`) tampil di kedua halaman.

3. Formulir disusun dengan `Form` > `SingleChildScrollView` > `Column`, dengan setiap field dibungkus `Padding` (`EdgeInsets.all(8.0)`) agar ada jarak antarfield dan dari samping layar. `Column` sendiri tidak bisa di-scroll, sehingga pada layar sempit atau saat papan ketik tampil konten akan overflow. `SingleChildScrollView` membuat seluruh field dan tombol Simpan tetap bisa dijangkau dengan di-_scroll_. Masalah overflow yang sama juga terjadi di halaman utama setelah kartu bertambah, dan saya selesaikan dengan `SingleChildScrollView` pula.

4. `GlobalKey<FormState>` dipasang pada `Form` agar tombol Simpan bisa mengakses state form dari luar field. Tiap `validator` mengembalikan pesan error jika isian tidak sesuai aturan, atau `null` jika valid. Saat Simpan ditekan, `validate()` menjalankan semua validator sekaligus, menampilkan pesan error di kolom yang bermasalah, dan mengembalikan `true` hanya jika semuanya lolos, sehingga dialog baru muncul setelah itu.

   Contoh nilai yang ditolak: Organisasi yang hanya berisi spasi, atau Tanggal Selesai yang lebih awal dari Tanggal Mulai. Jenis input atau papan ketik saja tidak cukup karena tidak mencegah spasi kosong, nilai yang di-_paste_, maupun hubungan antarfield. Date picker memperbolehkan memilih tanggal apa pun secara terpisah, jadi urutan tanggal tetap perlu dicek oleh validator.



### Tugas 9
1. Dengan `@JsonSerializable(fieldRename: FieldRename.snake)`, saya cukup menulis nama field Dart seperti `endedAt`, lalu `build_runner` otomatis menerjemahkannya ke `ended_at` yang dipakai Django. Jadi saya tidak perlu mengetik nama field JSON secara manual. Kalau saya kirim `Map<String, dynamic>` langsung dari widget, salah ketik dikit saja tidak ketahuan. Misalnya, kalau di model Experience saya menulis `'endedAt'` padahal backend mengharapkan `'ended_at'`. Django tidak akan error, hanya mengabaikannya, sehingga tanggal selesai tidak tersimpan dan experience itu selalu tampil "Ongoing". Sedangkan `@JsonKey(includeToJson: false)` saya pakai untuk field yang diisi server, seperti `id`, `started_at`, dan `star_count`, supaya tidak ikut terkirim saat POST karena di serializer field itu hanya bisa dibaca.

2. Fungsi `build()` bisa dipanggil berulang kali, misalnya setiap kali ada `setState` atau status login berubah. Kalau `Future` dibuat di dalam `build()`, setiap pemanggilan akan mengirim request HTTP baru dan `FutureBuilder` menampilkan loading lagi, sehingga layar berkedip dan server dipanggil terus-menerus. Dengan membuatnya di `initState()`, request hanya dikirim sekali ketika layar dibuka, dan baru dikirim lagi saat saya sengaja memanggil `_reload()` lewat pull-to-refresh atau tombol Retry. Untuk `ApiException`, kalau `ApiClient` hanya mengembalikan `null`, kita tidak tahu apa yang sebenarnya terjadi. Bisa jadi token salah (401), data tidak ada (404), atau server bermasalah (500). Dengan melempar exception, `FutureBuilder` bisa menampilkan pesan error beserta tombol Retry, dan form bisa menangani 401 secara khusus dengan logout lalu meminta login ulang.

3. `SessionAuthentication` bergantung pada cookie sesi dan token CSRF yang disimpan di browser, ini cocok untuk halaman web Django dan Django Admin. `TokenAuthentication` tidak memakai cookie. Klien mengirim header `Authorization: Token <key>` di setiap request, sehingga lebih mudah dipakai aplikasi mobile yang tidak mengelola cookie seperti browser. `myportofolio_mobile` memakai token karena alasan tersebut, sedangkan `SessionAuthentication` tetap diaktifkan karena halaman web dan Admin masih membutuhkannya. Di `settings.py`, `TokenAuthentication` saya simpan lebih dulu agar request tanpa token yang valid dijawab 401, bukan 403, sehingga aplikasi bisa membedakan "belum login atau token tidak berlaku" dari "tidak punya izin".

4. Di `main.yaml` ada dua job. Job `build` pakai `very_good_workflows`, yang menjalankan `build_runner` (dari bagian `setup`), memeriksa pemformatan dengan `dart format`, menjalankan `flutter analyze`, lalu menjalankan test beserta coveragenya. Job `build_apk` hanya berjalan kalau `build` sukses (`needs: build`), lalu membangun APK release dan mengunggahnya sebagai artefak `app-release-apk`. File `*.g.dart` dimasukkan ke `.gitignore` karena itu file hasil generate dari model, bukan kode yang ditulis sendiri. Kalau ikut di-commit, riwayat Git jadi penuh dan bisa tidak sinkron dengan model. CI tetap bisa menganalisis dan membangun aplikasi karena `build_runner` dijalankan ulang di CI (di `setup` dan di langkah `build_apk`), jadi file itu dibuat ulang setiap kali pipeline berjalan.


### AI Disclosure: 
Saya menggunakan Claude Sonnet 5.5 Medium untuk membantu pengerjaan tugas ini. 
- Strategi pengerjaan: saya upload PDF tugas 9 ke Claude, lalu meminta poin poin apa saja yang penting untuk saya kerjakan (tutorial 10 saya baca ulang sendiri sambil menerapkan pola yang sama pada tugas ini). Untuk setiap tahap yang saya lakukan, saya meminta Claude untuk membuat pesan conventional commit yang pas agar rapi juga di GitHub.
- Bagian yang dibantu AI: 
1. Penulisan `lib/models/experience.dart` (`@JsonSerializable`, `includeToJson: false` pada field yang diisi server) mengikuti pola `project.dart` dan `ExperienceSerializer` milik Django. 
2. Penulisan `experience_list_screen.dart` (`FutureBuilder`, `RefreshIndicator`, kondisi loading, error dengan Retry, dan kosong) dan `experience_detail_screen.dart` (menampilkan semua field), keduanya diturunkan dari `project_list_screen.dart` dan `project_detail_screen.dart` saya. 
3. Sisanya saya mengikuti sendiri sesuai pola tutorial 10 dan jika ada line error saya juga minta Claude untuk mem-_fix_ nya.

note: Penulisan dengan font berbeda seperti `myportofolio_mobile` dan _fix_ di pertanyaan reflektif memang saya sesuaikan agar lebih enak dibaca, bukan hasil AI.

