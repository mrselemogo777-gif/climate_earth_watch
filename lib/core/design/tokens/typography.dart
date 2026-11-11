import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTypography {
  static TextTheme get textTheme => GoogleFonts.interTextTheme().copyWith(
    displayLarge: GoogleFonts.inter(fontSize: 28, fontWeight: FontWeight.w600, height: 1.2),
    titleLarge: GoogleFonts.inter(fontSize: 22, fontWeight: FontWeight.w600),
    titleMedium: GoogleFonts.inter(fontSize: 17, fontWeight: FontWeight.w600),
    bodyLarge: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w400),
    bodyMedium: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w400),
    labelSmall: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w500, letterSpacing: 0.5),
  );
}
