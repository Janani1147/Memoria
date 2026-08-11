import 'package:flutter/material.dart';
import 'package:memoria/core/theme/app_colors.dart';

/// Brand colors that don't map onto Material 3's [ColorScheme] slots
/// (success/warning/accent/border). Accessed via
/// `Theme.of(context).extension<AppSemanticColors>()!`.
@immutable
class AppSemanticColors extends ThemeExtension<AppSemanticColors> {
  const AppSemanticColors({
    required this.accent,
    required this.success,
    required this.warning,
    required this.border,
  });

  final Color accent;
  final Color success;
  final Color warning;
  final Color border;

  static const light = AppSemanticColors(
    accent: AppColors.accentLight,
    success: AppColors.successLight,
    warning: AppColors.warningLight,
    border: AppColors.borderLight,
  );

  static const dark = AppSemanticColors(
    accent: AppColors.accentDark,
    success: AppColors.successDark,
    warning: AppColors.warningDark,
    border: AppColors.borderDark,
  );

  @override
  AppSemanticColors copyWith({Color? accent, Color? success, Color? warning, Color? border}) {
    return AppSemanticColors(
      accent: accent ?? this.accent,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      border: border ?? this.border,
    );
  }

  @override
  AppSemanticColors lerp(ThemeExtension<AppSemanticColors>? other, double t) {
    if (other is! AppSemanticColors) return this;
    return AppSemanticColors(
      accent: Color.lerp(accent, other.accent, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      border: Color.lerp(border, other.border, t)!,
    );
  }
}

extension AppSemanticColorsX on BuildContext {
  AppSemanticColors get semanticColors => Theme.of(this).extension<AppSemanticColors>()!;
}
