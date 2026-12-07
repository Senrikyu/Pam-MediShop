import 'package:flutter/material.dart';

/// Цветной бейдж статуса заказа. Цвета берутся из ColorScheme, не зашиты.
class StatusBadge extends StatelessWidget {
  final String status;

  const StatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (Color background, Color foreground) = switch (status) {
      'Принят' => (scheme.secondaryContainer, scheme.onSecondaryContainer),
      'Готов к выдаче' => (scheme.primary, scheme.onPrimary),
      'Выдан' => (const Color(0xFFC8E6C9), const Color(0xFF1B5E20)),
      'Отменён' => (scheme.errorContainer, scheme.onErrorContainer),
      _ => (scheme.surfaceContainerHighest, scheme.onSurfaceVariant),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        status,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: foreground,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
