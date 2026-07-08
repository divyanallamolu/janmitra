import 'package:flutter/material.dart';
import 'package:janmitra_ai/src/presentation/widgets/common/glass_card.dart';

class ReviewDetailSection extends StatelessWidget {
  const ReviewDetailSection({
    required this.title,
    required this.value,
    super.key,
    this.child,
  });

  final String title;
  final String value;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(title, style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 8),
          if (child != null) child! else Text(value),
        ],
      ),
    );
  }
}
