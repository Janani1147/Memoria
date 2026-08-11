import 'package:flutter/material.dart';
import 'package:memoria/core/theme/app_theme_extensions.dart';

/// A small celebratory checkmark pop used after a successful import/index
/// action (scales + fades in), the "positive reinforcement" moment.
class SuccessCheck extends StatefulWidget {
  const SuccessCheck({super.key, this.size = 64});

  final double size;

  @override
  State<SuccessCheck> createState() => _SuccessCheckState();
}

class _SuccessCheckState extends State<SuccessCheck> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 450),
  )..forward();

  late final Animation<double> _scale = CurvedAnimation(
    parent: _controller,
    curve: Curves.elasticOut,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final success = context.semanticColors.success;
    return ScaleTransition(
      scale: _scale,
      child: Container(
        width: widget.size,
        height: widget.size,
        decoration: BoxDecoration(color: success.withValues(alpha: 0.15), shape: BoxShape.circle),
        child: Icon(Icons.check_rounded, color: success, size: widget.size * 0.55),
      ),
    );
  }
}
