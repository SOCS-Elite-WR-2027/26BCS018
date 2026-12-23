import 'package:flutter/material.dart';

/// Displays a part's condition with an accessible icon, color, and text label.
class ConditionBadge extends StatelessWidget {
  const ConditionBadge({
    super.key,
    required this.condition,
  });

  /// Expected values: 'likeNew', 'good', 'fair', 'forParts'.
  final String condition;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final (label, icon, bg, fg) = switch (condition) {
      'likeNew' => (
          'Like New',
          Icons.verified_rounded,
          isDark ? const Color(0xFF064E3B) : const Color(0xFFD1FAE5),
          isDark ? const Color(0xFF6EE7B7) : const Color(0xFF065F46),
        ),
      'good' => (
          'Good',
          Icons.thumb_up_alt_rounded,
          isDark ? const Color(0xFF1E3A5F) : const Color(0xFFDBEAFE),
          isDark ? const Color(0xFF93C5FD) : const Color(0xFF1E40AF),
        ),
      'fair' => (
          'Fair',
          Icons.build_circle_rounded,
          isDark ? const Color(0xFF78350F) : const Color(0xFFFEF3C7),
          isDark ? const Color(0xFFFCD34D) : const Color(0xFF92400E),
        ),
      _ => (
          'For Parts',
          Icons.handyman_rounded,
          isDark ? const Color(0xFF7F1D1D) : const Color(0xFFFEE2E2),
          isDark ? const Color(0xFFFCA5A5) : const Color(0xFF991B1B),
        ),
    };

    return Semantics(
      label: 'Condition: $label',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: fg),
            const SizedBox(width: 4),
            Text(
              label,
              style: theme.textTheme.labelSmall?.copyWith(
                color: fg,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
