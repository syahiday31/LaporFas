import 'package:flutter/material.dart';

String? categoryAssetForCategory(String name) {
  switch (name.toLowerCase()) {
    case 'jalan berlubang':
      return 'assets/images/jalan_berlubang.svg';
    case 'lampu jalan mati':
      return 'assets/images/lampu_jalan_mati.svg';
    case 'drainase tersumbat':
      return 'assets/images/drainase_tersumbat.svg';
    case 'rambu rusak':
      return 'assets/images/rambu_rusak.svg';
    case 'fasilitas taman':
      return 'assets/images/fasilitas_taman.svg';
    default:
      return null;
  }
}

IconData iconForCategory(String name) {
  switch (name.toLowerCase()) {
    case 'jalan berlubang':
      return Icons.edit_road_rounded;
    case 'lampu jalan mati':
      return Icons.lightbulb_outline_rounded;
    case 'drainase tersumbat':
      return Icons.water_drop_outlined;
    case 'rambu rusak':
      return Icons.signpost_outlined;
    case 'fasilitas taman':
      return Icons.park_outlined;
    case 'lainnya':
      return Icons.more_horiz_rounded;
    default:
      return Icons.report_problem_outlined;
  }
}
