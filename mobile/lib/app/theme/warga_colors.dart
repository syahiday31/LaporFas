import 'dart:ui';

/// Token warna khusus Modul Warga.
/// Terpisah dari AppColors (milik Syahid/Auth).
class WargaColors {
  WargaColors._();

  // Palet utama
  static const primary = Color(0xFF246BCE);
  static const primaryDark = Color(0xFF174A8B);
  static const background = Color(0xFFF5F8FF);
  static const accent = Color(0xFFFFC943);
  static const surfaceMuted = Color(0xFFF5F7FA);
  static const textDark = Color(0xFF303846);
  static const surface = Color(0xFFFFFFFF);

  // Warna status
  static const statusPendingBg = Color(0xFFEEF1F6);
  static const statusPendingFg = Color(0xFF5B6472);
  static const statusProgressBg = Color(0xFFFFF3D1);
  static const statusProgressFg = Color(0xFF8A6100);
  static const statusRejectedBg = Color(0xFFFDECEA);
  static const statusRejectedFg = Color(0xFFC62828);
  static const statusDoneBg = Color(0xFFE3F5EA);
  static const statusDoneFg = Color(0xFF1E7A45);

  // Utilitas
  static const error = Color(0xFFC62828);
  static const divider = Color(0xFFE3E8F2);
}
