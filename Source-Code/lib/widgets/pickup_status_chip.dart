import 'package:flutter/material.dart';

/// Displays pickup arrangement status with consistent Material 3 styling.
class PickupStatusChip extends StatelessWidget {
  const PickupStatusChip({
    super.key,
    required this.status,
  });

  /// Expected values: 'pending', 'confirmed', 'completed', 'cancelled', 'declined'.
  final String status;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final (label, icon, bg, fg) = switch (status) {
      'pending' => (
          'Pending',
          Icons.schedule_rounded,
          isDark ? const Color(0xFF78350F) : const Color(0xFFFEF3C7),
          isDark ? const Color(0xFFFCD34D) : const Color(0xFF92400E),
        ),
      'confirmed' => (
          'Confirmed',
          Icons.event_available_rounded,
          isDark ? const Color(0xFF1E3A5F) : const Color(0xFFDBEAFE),
          isDark ? const Color(0xFF93C5FD) : const Color(0xFF1E40AF),
        ),
      'completed' => (
          'Completed',
          Icons.check_circle_rounded,
          isDark ? const Color(0xFF064E3B) : const Color(0xFFD1FAE5),
          isDark ? const Color(0xFF6EE7B7) : const Color(0xFF065F46),
        ),
      'declined' => (
          'Declined',
          Icons.block_rounded,
          isDark ? const Color(0xFF7F1D1D) : const Color(0xFFFEE2E2),
          isDark ? const Color(0xFFFCA5A5) : const Color(0xFF991B1B),
        ),
      _ => (
          'Cancelled',
          Icons.cancel_rounded,
          theme.colorScheme.surfaceContainerHighest,
          theme.colorScheme.onSurfaceVariant,
        ),
    };

    return Semantics(
      label: 'Pickup status: $label',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15, color: fg),
            const SizedBox(width: 5),
            Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(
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
