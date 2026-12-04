import 'package:flutter/material.dart';

import '../theme/dosebell_tokens.dart';

class DosebellStatusChip extends StatelessWidget {
  const DosebellStatusChip({
    required this.label,
    required this.icon,
    required this.color,
    super.key,
  });

  final String label;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      child: Container(
        constraints: const BoxConstraints(
          minHeight: DosebellSizing.touchTarget,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: DosebellSpacing.x3,
          vertical: DosebellSpacing.x2,
        ),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: const BorderRadius.all(
            Radius.circular(DosebellSizing.cardRadius),
          ),
          border: Border.all(color: color),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(icon, size: DosebellSpacing.x4, color: color),
            const SizedBox(width: DosebellSpacing.x2),
            Text(
              label,
              style: Theme.of(
                context,
              ).textTheme.labelMedium?.copyWith(color: color),
            ),
          ],
        ),
      ),
    );
  }
}
