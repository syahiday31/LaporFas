class ReportMessages {
  ReportMessages._();

  static const String descriptionMin = 'Deskripsi minimal 10 karakter';
  static const String descriptionMax = 'Deskripsi maksimal 500 karakter';
  static const String invalidPhoto =
      'Foto harus JPG atau PNG dan maksimal 2 MB.';
  static const String cameraDenied =
      'Izin kamera diperlukan untuk mengambil foto. Kamu juga bisa memilih dari galeri.';
  static const String outsideIndonesia =
      'Lokasi harus berada di wilayah Indonesia.';
  static const String locationUnavailable =
      'Lokasi otomatis tidak tersedia. Geser pin ke lokasi kerusakan.';
  static const String loadFailed =
      'Gagal memuat laporan. Periksa koneksi internetmu.';
  static const String categoriesLoadFailed =
      'Kategori gagal dimuat. Periksa koneksi aplikasi ke backend.';
  static const String categoriesUnavailable =
      'Kategori belum tersedia. Pastikan kategori sudah ditambahkan di backend.';
  static const String categoriesResponseInvalid =
      'Respons kategori dari backend tidak valid.';
  static const String noInternetSaved =
      'Tidak ada koneksi internet. Isianmu tersimpan di perangkat.';
  static const String noInternet = 'Tidak ada koneksi internet.';
  static const String photoProcessFailed = 'Foto gagal diproses. Coba lagi.';
  static const String noInternetSavedDialog =
      'Tidak ada koneksi internet. Isianmu tersimpan di perangkat dan tidak akan hilang';
  static const String issueNoCategory = 'Kategori belum dipilih';
  static const String issueNoPhoto = 'Foto belum ditambahkan';
  static const String issueNoLocation = 'Lokasi belum ditentukan';
}
