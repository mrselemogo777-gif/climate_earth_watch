import 'package:flutter/material.dart';

class AppColors {
  // Brand Colors
  static const Color primary = Color(0xFF0D1B2A); // Deep Navy
  static const Color secondary = Color(0xFF1B263B);
  
  // Risk Tier Colors (The core of the app)
  static const Color riskHigh = Color(0xFFC62828);     // Red
  static const Color riskElevated = Color(0xFFF9A825); // Amber
  static const Color riskLow = Color(0xFF2E7D32);      // Green
  
  // Light Theme Surfaces
  static const Color lightBackground = Color(0xFFF8F9FA);
  static const Color lightSurface = Colors.white;
  static const Color lightTextPrimary = Color(0xFF1A1A1A);
  static const Color lightTextSecondary = Color(0xFF6B6B6B);
  
  // Dark Theme Surfaces
  static const Color darkBackground = Color(0xFF0A0F14);
  static const Color darkSurface = Color(0xFF121A22);
  static const Color darkTextPrimary = Color(0xFFF1F1F1);
  static const Color darkTextSecondary = Color(0xFFA0A0A0);
}
