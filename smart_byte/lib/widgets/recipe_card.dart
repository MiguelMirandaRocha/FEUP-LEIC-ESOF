import 'package:flutter/material.dart';

import '../models/recipe.dart';
import '../utils/recipe_recommendation.dart';

/// Compact recipe tile used in the catalog grid.
///
/// Pure presentational widget — the parent owns navigation. Kept stateless and
/// without service deps so it can be exercised in widget tests.
class RecipeCard extends StatelessWidget {
  const RecipeCard({
    super.key,
    required this.recipe,
    this.matchScore,
    this.onTap,
  });

  final Recipe recipe;
  final RecipeMatchScore? matchScore;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final titleStyle = Theme.of(context).textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w700,
          height: 1.15,
        );

    return Material(
      color: cs.surface,
      elevation: 1,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _buildImage(context),
                  // Subtle gradient for text legibility on top of images.
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.22),
                          Colors.black.withValues(alpha: 0.52),
                        ],
                        stops: const [0.55, 0.78, 1.0],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 10,
                    top: 10,
                    child: _MetaPill(
                      icon: Icons.fitness_center,
                      label: _difficultyLabel(recipe.difficulty),
                    ),
                  ),
                  if (recipe.isCustom)
                    const Positioned(
                      left: 10,
                      bottom: 10,
                      child: _MetaPill(
                        icon: Icons.person,
                        label: 'Personalizada',
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    recipe.title,
                    style: titleStyle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (matchScore != null && matchScore!.totalIngredients > 0) ...[
                    const SizedBox(height: 6),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _MatchBadge(matchScore: matchScore!),
                        if (matchScore!.expiringMatchCount > 0) ...[
                          const SizedBox(height: 4),
                          _ExpiringBadge(count: matchScore!.expiringMatchCount),
                        ],
                      ],
                    ),
                  ],
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: _MetaLine(
                          icon: Icons.access_time,
                          text: recipe.estimatedTime.isEmpty
                              ? '—'
                              : recipe.estimatedTime,
                        ),
                      ),
                      const SizedBox(width: 10),
                      _MetaLine(
                        icon: Icons.restaurant,
                        text: '${recipe.portions} ${recipe.portions == 1 ? 'porção' : 'porções'}',
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImage(BuildContext context) {
    final image = recipe.image;
    if (image == null || image.isEmpty) {
      return Container(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        child: Icon(
          Icons.fastfood,
          size: 44,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      );
    }
    if (image.startsWith('http')) {
      return Image.network(
        image,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => Container(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          alignment: Alignment.center,
          child: Icon(
            Icons.fastfood,
            size: 44,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      );
    }
    return Image.asset(
      image,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => Container(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        alignment: Alignment.center,
        child: Icon(
          Icons.fastfood,
          size: 44,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
  static String _difficultyLabel(String raw) {
    final v = raw.trim().toLowerCase();
    switch (v) {
      case 'facil':
      case 'fácil':
        return 'Fácil';
      case 'dificil':
      case 'difícil':
        return 'Difícil';
      case 'medio':
      case 'médio':
        return 'Médio';
      default:
        return raw.trim().isEmpty ? '—' : raw.trim();
    }
  }
}

class _MetaLine extends StatelessWidget {
  const _MetaLine({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final on = Theme.of(context).colorScheme.onSurfaceVariant;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: on),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: on, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}

class _MatchBadge extends StatelessWidget {
  const _MatchBadge({required this.matchScore});

  final RecipeMatchScore matchScore;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return _MetaPill(
      icon: Icons.inventory_2_outlined,
      label:
          '${matchScore.matchedCount}/${matchScore.totalIngredients} ing.',
      backgroundColor: cs.secondaryContainer,
      foregroundColor: cs.onSecondaryContainer,
      expandLabel: true,
    );
  }
}

class _ExpiringBadge extends StatelessWidget {
  const _ExpiringBadge({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final label = count == 1 ? 'A expirar' : '$count a expirar';
    return _MetaPill(
      icon: Icons.schedule,
      label: label,
      backgroundColor: cs.tertiaryContainer,
      foregroundColor: cs.onTertiaryContainer,
      expandLabel: true,
    );
  }
}

class _MetaPill extends StatelessWidget {
  const _MetaPill({
    required this.icon,
    required this.label,
    this.backgroundColor,
    this.foregroundColor,
    this.expandLabel = false,
  });

  final IconData icon;
  final String label;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final bool expandLabel;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final bg = backgroundColor ?? cs.surface.withValues(alpha: 0.92);
    final fg = foregroundColor ?? cs.onSurfaceVariant;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.6)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Row(
          mainAxisSize: expandLabel ? MainAxisSize.max : MainAxisSize.min,
          children: [
            Icon(icon, size: 13, color: fg),
            const SizedBox(width: 4),
            if (expandLabel)
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: fg,
                        height: 1.1,
                      ),
                ),
              )
            else
              Text(
                label,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: fg,
                      height: 1.1,
                    ),
              ),
          ],
        ),
      ),
    );
  }
}
