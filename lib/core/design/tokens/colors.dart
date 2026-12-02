import 'package:flutter/material.dart';

class AppColors {
  // ─── BRAND ────────────────────────────────────────────
  static const Color primary = Color(0xFF0D1B2A);       // midnight navy
  static const Color primaryDeep = Color(0xFF06111C);   // darkest navy
  static const Color secondary = Color(0xFF1B263B);     // deep blue-grey
  static const Color surface = Color(0xFF112233);       // satellite panel

  // ─── ACCENTS (satellite-intelligence) ─────────────────
  static const Color accentCyan = Color(0xFF00E5FF);    // cyan pulse
  static const Color accentTeal = Color(0xFF1DE9B6);    // teal highlight
  static const Color accentBlue = Color(0xFF448AFF);    // info blue

  // ─── RISK TIERS ───────────────────────────────────────
  static const Color riskHigh = Color(0xFFE53935);      // high confidence
  static const Color riskElevated = Color(0xFFFFB300);  // elevated
  static const Color riskLow = Color(0xFF43A047);       // low risk
  static const Color riskUnknown = Color(0xFF78909C);   // grey/unknown

  // ─── LIGHT THEME (fallback) ───────────────────────────
  static const Color lightBackground = Color(0xFFF8F9FA);
  static const Color lightSurface = Colors.white;
  static const Color lightTextPrimary = Color(0xFF1A1A1A);
  static const Color lightTextSecondary = Color(0xFF6B6B6B);

  // ─── DARK THEME (default) ─────────────────────────────
  static const Color darkBackground = Color(0xFF06111C);
  static const Color darkSurface = Color(0xFF0D1B2A);
  static const Color darkTextPrimary = Color(0xFFF1F1F1);
  static const Color darkTextSecondary = Color(0xFFA0A0B0);

  // ─── FRESHNESS ────────────────────────────────────────
  static const Color freshnessCurrent = Color(0xFF43A047);   // <10 days
  static const Color freshnessAging = Color(0xFFFFB300);     // 10–20 days
  static const Color freshnessStale = Color(0xFFE53935);     // >20 days
  static const Color freshnessUnavailable = Color(0xFF78909C);

  // ─── GRADIENT HELPERS ─────────────────────────────────
  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF06111C), Color(0xFF0D1B2A), Color(0xFF112233)],
  );

  static const LinearGradient accentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF00E5FF), Color(0xFF1DE9B6)],
  );
}
