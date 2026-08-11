import 'package:flutter/material.dart';

/// Bold, high-contrast type scale. Deliberately built on the platform
/// default (Roboto on Android) rather than a bundled custom font, so the
/// app has zero network font-fetching and no binary font assets to manage —
/// weight/size/letter-spacing alone carry the "bold, friendly" hierarchy.
class AppTextStyles {
  AppTextStyles._();

  static TextTheme build(TextTheme base, Color primaryText, Color secondaryText) {
    return base.copyWith(
      displaySmall: base.displaySmall?.copyWith(
        fontWeight: FontWeight.w800,
        letterSpacing: -0.5,
        color: primaryText,
        height: 1.15,
      ),
      headlineMedium: base.headlineMedium?.copyWith(
        fontWeight: FontWeight.w800,
        letterSpacing: -0.4,
        color: primaryText,
        height: 1.2,
      ),
      headlineSmall: base.headlineSmall?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
        color: primaryText,
      ),
      titleLarge: base.titleLarge?.copyWith(
        fontWeight: FontWeight.w700,
        color: primaryText,
      ),
      titleMedium: base.titleMedium?.copyWith(
        fontWeight: FontWeight.w600,
        color: primaryText,
      ),
      titleSmall: base.titleSmall?.copyWith(
        fontWeight: FontWeight.w600,
        color: primaryText,
      ),
      bodyLarge: base.bodyLarge?.copyWith(color: primaryText, height: 1.4),
      bodyMedium: base.bodyMedium?.copyWith(color: primaryText, height: 1.4),
      bodySmall: base.bodySmall?.copyWith(color: secondaryText, height: 1.35),
      labelLarge: base.labelLarge?.copyWith(fontWeight: FontWeight.w700, color: primaryText),
      labelMedium: base.labelMedium?.copyWith(fontWeight: FontWeight.w600, color: secondaryText),
      labelSmall: base.labelSmall?.copyWith(fontWeight: FontWeight.w600, color: secondaryText),
    );
  }
}
