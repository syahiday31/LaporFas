import 'package:flutter/painting.dart';
import 'package:google_fonts/google_fonts.dart';

import 'warga_colors.dart';

/// Gaya teks khusus Modul Warga (font Poppins).
class WargaTextStyles {
  WargaTextStyles._();

  /// Judul layar — 20 sp, bold, biru tua.
  static TextStyle get screenTitle => GoogleFonts.poppins(
    fontSize: 20,
    fontWeight: FontWeight.w700,
    color: WargaColors.primaryDark,
  );

  /// Teks isi — 14 sp, reguler.
  static TextStyle get body => GoogleFonts.poppins(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: WargaColors.textDark,
  );

  /// Teks isi tebal — 14 sp, semibold.
  static TextStyle get bodyStrong => GoogleFonts.poppins(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: WargaColors.textDark,
  );

  /// Keterangan kecil — 12 sp, reguler.
  static TextStyle get caption => GoogleFonts.poppins(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: WargaColors.textDark,
  );

  /// Label tombol — 14 sp, bold (warna ditentukan tombol).
  static TextStyle get button =>
      GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w700);

  /// Tautan — 14 sp, bold, biru utama, tanpa garis bawah.
  static TextStyle get link => GoogleFonts.poppins(
    fontSize: 14,
    fontWeight: FontWeight.w700,
    color: WargaColors.primary,
    decoration: TextDecoration.none,
  );

  /// Label chip — 12 sp, semibold (warna ditentukan chip).
  static TextStyle get chipLabel =>
      GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600);
}
