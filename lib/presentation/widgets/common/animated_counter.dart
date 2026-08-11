import 'package:flutter/material.dart';

/// Smoothly counts up to [value] whenever it changes, used on the
/// Statistics screen so numbers feel alive rather than just replacing text.
class AnimatedCounter extends StatelessWidget {
  const AnimatedCounter({super.key, required this.value, this.style, this.suffix = ''});

  final int value;
  final TextStyle? style;
  final String suffix;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value.toDouble()),
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeOutCubic,
      builder: (context, animatedValue, child) {
        return Text('${animatedValue.round()}$suffix', style: style);
      },
    );
  }
}
