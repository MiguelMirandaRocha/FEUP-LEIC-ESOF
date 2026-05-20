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
    final radius = BorderRadius.circular(18);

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
          borderRadius: radius,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _buildImage(scheme),
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.black.withOpacity(0.00),
                            Colors.black.withOpacity(0.22),
                          ],
                        ),
                      ),
                    ),
                  ),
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
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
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
      ),
    );
  }

  Widget _buildImage(ColorScheme scheme) {
    final raw = ingredient.imageUrl;
    if (raw != null && raw.trim().isNotEmpty) {
      final url = raw.trim();
      if (url.startsWith('http://') || url.startsWith('https://')) {
        return Image.network(
          url,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) =>
              _PlaceholderImage(scheme: scheme),
        );
      }
      return Image.asset(
        url,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) =>
            _PlaceholderImage(scheme: scheme),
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
    final clamped = value.clamp(0.0, 1.0);
    final scheme = Theme.of(context).colorScheme;
    final bg = scheme.surfaceContainerHighest.withOpacity(0.65);

    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: Container(
        height: 10,
        decoration: BoxDecoration(
          color: bg,
          border: Border.all(color: Colors.black.withOpacity(0.06)),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0.0, end: clamped),
              duration: const Duration(milliseconds: 350),
              curve: Curves.easeOutCubic,
              builder: (context, t, child) => Align(
                alignment: Alignment.centerLeft,
                child: FractionallySizedBox(widthFactor: t, child: child),
              ),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [
                      color.withOpacity(0.85),
                      color,
                    ],
                  ),
                ),
                child: const SizedBox.expand(),
              ),
            ),
          ],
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
