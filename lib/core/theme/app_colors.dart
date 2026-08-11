import 'package:flutter/material.dart';

/// Memoria's original color system: a warm-indigo/coral/amber palette
/// chosen for the same "friendly, premium, high-energy" qualities as
/// best-in-class consumer apps, without reusing any other product's
/// specific hues, assets, or layout.
class AppColors {
  AppColors._();

  // Brand ---------------------------------------------------------------
  static const Color primaryLight = Color(0xFF5B5FEF);
  static const Color primaryDark = Color(0xFF8A8DFF);

  static const Color secondaryLight = Color(0xFFFF6B4A);
  static const Color secondaryDark = Color(0xFFFF8A6E);

  static const Color accentLight = Color(0xFFFFC53D);
  static const Color accentDark = Color(0xFFFFD166);

  // Semantic --------------------------------------------------------------
  static const Color successLight = Color(0xFF22C55E);
  static const Color successDark = Color(0xFF4ADE80);

  static const Color warningLight = Color(0xFFF59E0B);
  static const Color warningDark = Color(0xFFFBBF24);

  static const Color errorLight = Color(0xFFEF4444);
  static const Color errorDark = Color(0xFFF87171);

  // Surfaces ----------------------------------------------------------------
  static const Color backgroundLight = Color(0xFFFAFAFF);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surfaceAltLight = Color(0xFFF1F1FB);

  static const Color backgroundDark = Color(0xFF14152B);
  static const Color surfaceDark = Color(0xFF1E2040);
  static const Color surfaceAltDark = Color(0xFF262A52);

  // Text --------------------------------------------------------------------
  static const Color textPrimaryLight = Color(0xFF1A1B2E);
  static const Color textSecondaryLight = Color(0xFF6B6F8D);

  static const Color textPrimaryDark = Color(0xFFF4F4FC);
  static const Color textSecondaryDark = Color(0xFFA5A8C9);

  // Border ------------------------------------------------------------------
  static const Color borderLight = Color(0xFFE4E5F1);
  static const Color borderDark = Color(0xFF2E3060);

  /// Similarity-score gradient stops used on search result match badges —
  /// distinct from the semantic success/warning/error triad so a 62% match
  /// doesn't visually read as a "warning".
  static const List<Color> matchScoreStops = [
    Color(0xFFFF6B4A), // low
    Color(0xFFFFC53D), // medium
    Color(0xFF22C55E), // high
  ];

  static Color matchScoreColor(double score, Brightness brightness) {
    final clamped = score.clamp(0.0, 1.0);
    if (clamped < 0.5) return matchScoreStops[0];
    if (clamped < 0.75) return matchScoreStops[1];
    return matchScoreStops[2];
  }
}
