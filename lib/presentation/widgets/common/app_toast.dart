import 'package:flutter/material.dart';
import 'package:memoria/core/theme/app_theme_extensions.dart';

enum AppToastType { success, error, info }

/// Consistent toast/snackbar styling across the app instead of ad-hoc
/// ScaffoldMessenger calls scattered per-screen.
class AppToast {
  AppToast._();

  static void show(BuildContext context, String message, {AppToastType type = AppToastType.info}) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();

    final icon = switch (type) {
      AppToastType.success => Icons.check_circle_rounded,
      AppToastType.error => Icons.error_rounded,
      AppToastType.info => Icons.info_rounded,
    };
    final color = switch (type) {
      AppToastType.success => context.semanticColors.success,
      AppToastType.error => Theme.of(context).colorScheme.error,
      AppToastType.info => Theme.of(context).colorScheme.primary,
    };

    messenger.showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
      ),
    );
  }
}
