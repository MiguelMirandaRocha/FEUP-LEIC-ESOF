import 'dart:ui';
import 'package:flutter/material.dart';
import '../models/ingredient.dart';

class IngredientCard extends StatelessWidget {
  final Ingredient ingredient;
  final VoidCallback? onTap;

  const IngredientCard({
    super.key,
    required this.ingredient,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final daysLeft = ingredient.daysLeft;

    final (chipLabel, chipColor) = _expiryChip(context, daysLeft);
    final barColor = _expiryBarColor(daysLeft);
    final barValue = _expiryBarValue(daysLeft);

    return Container(
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _buildImage(scheme),
                  if (chipLabel != null)
                    Positioned(
                      left: 8,
                      top: 8,
                      child: _ExpiryChip(label: chipLabel, color: chipColor),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    ingredient.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 2),
                  _buildSubtitle(theme),
                  const SizedBox(height: 6),
                  if (ingredient.quantity != null) ...[
                    Row(
                      children: [
                        const Icon(Icons.scale_outlined, size: 14, color: Colors.grey),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            ingredient.quantity!,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: Colors.grey[700],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                  ],
                  Row(
                    children: [
                      const Icon(Icons.calendar_today, size: 14, color: Colors.grey),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          _formatExpiry(ingredient.expirationDate),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: Colors.grey[700],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _FreshnessProgressBar(value: barValue, color: barColor),
                ],
              ),
            ),
          ],
        ),
      ),
    ));
  }

  Widget _buildImage(ColorScheme scheme) {
    if (ingredient.imageUrl != null && ingredient.imageUrl!.isNotEmpty) {
      return Image.network(
        ingredient.imageUrl!,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => _PlaceholderImage(scheme: scheme),
      );
    }
    return _PlaceholderImage(scheme: scheme);
  }

  Widget _buildSubtitle(ThemeData theme) {
    final text = ingredient.brand ?? 'Sem marca';
    return Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: theme.textTheme.bodySmall?.copyWith(
        color: Colors.grey[600],
        fontStyle: ingredient.brand == null ? FontStyle.italic : null,
      ),
    );
  }

  String _formatExpiry(DateTime date) {
    return 'Validade: ${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  (String?, Color) _expiryChip(BuildContext context, int daysLeft) {
    if (daysLeft < 0) return ('Expirado', Colors.red.shade200);
    if (daysLeft == 0) return ('Hoje', Colors.orange.shade200);
    if (daysLeft <= 3) return ('$daysLeft dias', Colors.orange.shade200);
    if (daysLeft <= 7) return ('$daysLeft dias', Colors.green.shade100);
    return (null, Colors.transparent);
  }

  Color _expiryBarColor(int daysLeft) {
    if (daysLeft < 0) return Colors.red.shade400;
    if (daysLeft <= 2) return Colors.red.shade400;
    if (daysLeft <= 7) return Colors.amber.shade500;
    return Colors.green.shade500;
  }

  double _expiryBarValue(int daysLeft) {
    if (daysLeft <= 0) return 0.0;
    const maxDays = 30;
    if (daysLeft >= maxDays) return 1.0;
    return daysLeft / maxDays;
  }
}

class _ExpiryChip extends StatelessWidget {
  final String label;
  final Color color;

  const _ExpiryChip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10.0, sigmaY: 10.0),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: color.withOpacity(0.85),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withOpacity(0.5)),
          ),
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: Colors.black87,
              letterSpacing: 0.2,
            ),
          ),
        ),
      ),
    );
  }
}

class _FreshnessProgressBar extends StatelessWidget {
  final double value;
  final Color color;

  const _FreshnessProgressBar({required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: SizedBox(
        height: 6,
        child: LinearProgressIndicator(
          value: value,
          backgroundColor: theme.colorScheme.surfaceContainerHighest,
          valueColor: AlwaysStoppedAnimation<Color>(color),
        ),
      ),
    );
  }
}

class _PlaceholderImage extends StatelessWidget {
  final ColorScheme scheme;
  const _PlaceholderImage({required this.scheme});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: scheme.surfaceContainerHighest,
      child: const Icon(Icons.fastfood, size: 40, color: Colors.grey),
    );
  }
}
