import 'package:flutter/material.dart';
import 'package:memoria/core/theme/app_spacing.dart';
import 'package:memoria/presentation/widgets/common/app_press_scale.dart';

/// The app's one card primitive: large rounded corners, soft tinted shadow,
/// optional press-scale when tappable. Every list tile / result / stat tile
/// in the app is built from this so surfaces read as one system.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(AppSpacing.md),
    this.color,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final card = Card(
      color: color,
      child: Padding(padding: padding, child: child),
    );

    if (onTap == null) return card;

    // AppPressScale owns the tap gesture itself (see its GestureDetector) —
    // deliberately not also wrapped in InkWell, which would put two
    // competing tap recognizers in the same gesture arena and fire onTap twice.
    return AppPressScale(onTap: onTap, child: card);
  }
}
