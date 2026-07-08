import 'package:flutter/material.dart';

class WaveformAnimation extends StatelessWidget {
  const WaveformAnimation({
    required this.amplitude,
    required this.isActive,
    super.key,
  });

  final double amplitude;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return SizedBox(
      height: 72,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: List<Widget>.generate(24, (int index) {
          final double phase = (index % 6) * 0.15;
          final double height = isActive
              ? 12 + (amplitude * 48 * (0.4 + (index % 4) * 0.15)) + phase * 8
              : 8 + (index % 3) * 2;

          return AnimatedContainer(
            duration: const Duration(milliseconds: 80),
            curve: Curves.easeOut,
            width: 4,
            height: height,
            margin: const EdgeInsets.symmetric(horizontal: 2),
            decoration: BoxDecoration(
              color: scheme.primary.withValues(alpha: isActive ? 0.9 : 0.35),
              borderRadius: BorderRadius.circular(8),
            ),
          );
        }),
      ),
    );
  }
}
