/// Enum status laporan sesuai backend.
enum ReportStatus {
  menungguVerifikasi('menunggu_verifikasi', 'Menunggu Verifikasi'),
  diproses('diproses', 'Sedang Dikerjakan'),
  selesai('selesai', 'Selesai'),
  ditolak('ditolak', 'Ditolak');

  const ReportStatus(this.apiValue, this.label);

  /// Nilai yang dikirim/diterima dari API.
  final String apiValue;

  /// Label tampilan di UI.
  final String label;

  /// Konversi dari string API ke enum. Nilai tidak dikenal → menungguVerifikasi.
  static ReportStatus fromApi(String? value) {
    for (final status in ReportStatus.values) {
      if (status.apiValue == value) return status;
    }
    return ReportStatus.menungguVerifikasi;
  }
}
