# Modul Warga LaporFas

## Ruang Lingkup
Modul Warga mencakup alur S-04 sampai S-07 dan tampilan T1-T14:
- Daftar laporan, filter status, reload, dan halaman kosong.
- Pembuatan laporan: kategori, foto, lokasi, deskripsi, ringkasan, dan kirim.
- Draft laporan lokal, geocoding, kompresi foto, dan progress unggah.
- Halaman sukses, detail laporan, progress timeline, penolakan, dan penyelesaian.

## Struktur
- `mobile/lib/features/reports/domain/`: entity, rules, messages, timeline, dan repository abstrak.
- `mobile/lib/features/reports/data/`: datasource, repository implementasi, lokasi, gambar, dan draft.
- `mobile/lib/features/reports/presentation/`: controller, halaman, dan widget.
- `mobile/lib/features/reports/reports_dependencies.dart`: penyatuan dependency runtime.
- Shared baru Modul Warga berada di `mobile/lib/shared/widgets/` dan memakai `WargaColors`/`WargaTextStyles`.

## Endpoint
- `GET categories`
- `GET reports?status={apiValue}&page={n}`
- `GET reports/{id}`
- `POST reports` multipart: `category_id`, `description`, `latitude`, `longitude`, `address?`, dan `photos[]` sebanyak 1-3.

Keterangan angka koordinat dikirim dengan 7 desimal. Response sukses Laravel berbentuk `{success,message,data}`; daftar memiliki `meta`.

## Validasi
- Deskripsi 10-500 karakter setelah trim.
- Foto JPG/JPEG/PNG, maksimal 2 MB, hasil kompresi maksimal 1280 px sisi terpanjang.
- Maksimal 3 foto.
- Latitude Indonesia: -11 sampai 6; longitude: 95 sampai 141.

## Menjalankan Backend
```powershell
cd C:\LaporFas\backend
php artisan migrate
php artisan db:seed --class=CategorySeeder
php artisan storage:link
php artisan serve --host=0.0.0.0
```

## Menjalankan Flutter
Android emulator:
```powershell
cd C:\LaporFas\mobile
flutter run -d emulator-... --dart-define=API_BASE_URL=http://10.0.2.2:8000/api
```

HP fisik:
```powershell
flutter run -d <device-id> --dart-define=API_BASE_URL=http://<IP-LAPTOP>:8000/api
```

Chrome:
```powershell
flutter run -d chrome --dart-define=API_BASE_URL=http://127.0.0.1:8000/api
```

## Data Demo
Setel email profile warga di environment backend:
```powershell
$env:DEMO_EMAIL="email-warga@example.com"
php artisan db:seed --class=DemoReportSeeder
```
Jika `DEMO_EMAIL` kosong, seeder memakai profile warga terlama.

## Izin Android
Android manifest Modul Warga menggunakan izin kamera, lokasi fine/coarse, dan internet. Izin lokasi/layanan GPS diproses oleh `LocationService`.

## Integrasi
- `main.dart`: satu `ApiClient` dipakai Auth dan Modul Warga; locale Indonesia diinisialisasi.
- `app.dart`: role `warga` masuk `WargaGate`; role lain tetap alur lama.
- `ReportStatusHistory` memakai tabel `report_status_history`.
- SDK/Dart dipertahankan sesuai `pubspec.yaml`; tidak ada package UI baru.

## Batasan
- Reverse geocoding emulator dapat kosong atau tidak memiliki Google Play.
- Foto diproses lokal lalu dikirim sekaligus dalam satu request multipart.
- Tab Profil masih placeholder milik Nazla dan belum halaman profil penuh.

## Cara Pengujian

### Chrome (web)
Chrome dapat menguji login, daftar laporan, filter, detail, dan routing Modul Warga.
Buat Laporan hanya sebagian dapat diuji di web: kompres foto, kamera, GPS, dan penyimpanan file dirancang untuk Android dan tidak didukung penuh.
Untuk Chrome gunakan:
```powershell
flutter run -d chrome --dart-define=API_BASE_URL=http://127.0.0.1:8000/api
```
Pastikan Laravel tersedia di `127.0.0.1:8000` dan konfigurasinya mengizinkan CORS.

### Emulator/HP Android
Checklist alur utama:
1. Pilih kategori.
2. Ambil atau pilih 1-3 foto.
3. Tentukan lokasi di peta.
4. Isi deskripsi 10-500 karakter.
5. Periksa ringkasan.
6. Kirim laporan.
7. Buka halaman sukses.
8. Buka detail laporan.

Uji kondisi khusus:
- status memuat dan galat memuat;
- tanpa internet saat kirim;
- izin lokasi ditolak atau GPS mati;
- izin kamera ditolak;
- foto ekstensi/tampilan tidak valid;
- lokasi dipindahkan ke luar Indonesia;
- laporan dibatalkan sebelum dikirim;
- regresi Auth: register, login, logout, dan lupa password.

## Cara Commit dan Push
Sebagai pemeriksaan akhir sebelum commit dan push:

- `git add -A`
  - Menambahkan semua perubahan yang belum dipush ke area staged Git.
  - Termasuk file baru dan modifikasi, tetapi `.env` serta `.env.*` dilewati oleh `.gitignore`.
  - Gunakan sesudah pemeriksaan status lokal; jangan tambahkan file build, Android generated, secret, atau keystore.
- `git diff --cached --name-status`
  - Menampilkan daftar file yang benar-benar akan masuk commit beserta statusnya.
  - `A` berarti file baru, `M` modifikasi, dan `D` penghapusan.
- `git diff --cached --stat`
  - Menampilkan ringkasan jumlah penambahan/penghapusan per file staged.

Setelah daftar staged aman:
```powershell
git commit -m "feat: implement Modul Warga"
git push origin nazril
```
Jangan push `.env`, `*.jks`, `*.keystore`, atau file crash log.
