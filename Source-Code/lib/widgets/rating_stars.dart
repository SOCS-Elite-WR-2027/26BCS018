import 'package:flutter/material.dart';

/// Displays a seller's average star rating and review count.
/// Shows "No ratings yet" when [reviewCount] is 0.
class RatingStars extends StatelessWidget {
  const RatingStars({
    super.key,
    required this.averageRating,
    required this.reviewCount,
    this.compact = true,
  });

  final double averageRating;
  final int reviewCount;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    if (reviewCount <= 0) {
      return Text(
        'No ratings yet',
        style: theme.textTheme.bodySmall?.copyWith(
          color: colorScheme.onSurfaceVariant,
          fontStyle: FontStyle.italic,
        ),
      );
    }

    final formatted = averageRating.toStringAsFixed(1);
    return Semantics(
      label: 'Rated $formatted out of 5 from $reviewCount reviews',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.star_rounded,
            size: compact ? 16 : 20,
            color: const Color(0xFFD97706),
          ),
          const SizedBox(width: 3),
          Text(
            formatted,
            style: (compact
                    ? theme.textTheme.labelMedium
                    : theme.textTheme.titleSmall)
                ?.copyWith(
              fontWeight: FontWeight.w700,
              color: colorScheme.onSurface,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(width: 3),
          Text(
            '($reviewCount)',
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
