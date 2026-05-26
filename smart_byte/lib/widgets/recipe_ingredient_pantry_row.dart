import 'package:flutter/material.dart';

import '../utils/pantry_status_label.dart';

/// One recipe ingredient line with optional pantry availability feedback.
class RecipeIngredientPantryRow extends StatelessWidget {
  const RecipeIngredientPantryRow({
    super.key,
    required this.displayName,
    required this.quantityLine,
    this.note,
    this.inPantry,
    this.daysLeft,
  });

  final String displayName;
  final String quantityLine;
  final String? note;

  /// When null, pantry status is hidden (no session / no pantry data).
  final bool? inPantry;
  final int? daysLeft;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final title = _buildTitle();
    final showStatus = inPantry != null;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showStatus) ...[
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Icon(
                inPantry! ? Icons.check_circle : Icons.remove_circle_outline,
                size: 20,
                color: _iconColor(cs),
              ),
            ),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                if (showStatus) ...[
                  const SizedBox(height: 2),
                  Text(
                    pantryStatusLabel(
                      inPantry: inPantry!,
                      daysLeft: daysLeft,
                    ),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: _statusColor(cs),
                          fontWeight: isExpiringSoon(daysLeft)
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _buildTitle() {
    final qty = quantityLine.trim();
    final base = qty.isEmpty ? displayName : '$qty$displayName';
    if (note != null && note!.trim().isNotEmpty) {
      return '$base — ${note!.trim()}';
    }
    return base;
  }

  Color _iconColor(ColorScheme cs) {
    if (inPantry != true) return cs.onSurfaceVariant;
    if (isExpiringSoon(daysLeft)) return cs.tertiary;
    return cs.primary;
  }

  Color _statusColor(ColorScheme cs) {
    if (inPantry != true) return cs.onSurfaceVariant;
    if (isExpiringSoon(daysLeft)) return cs.tertiary;
    return cs.onSurfaceVariant;
  }
}
