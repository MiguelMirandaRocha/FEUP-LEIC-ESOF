import 'package:flutter/material.dart';

import '../services/user_ratings_service.dart';

/// An interactive 5-star rating widget backed by [UserRatingsService].
///
/// Behaviour:
/// - Tapping star N sets the rating to N.
/// - Tapping star 1 when the current rating is **already 1** resets the rating
///   to 0 by calling [UserRatingsService.deleteRating].  This is the only way
///   to clear the rating from the UI.
/// - Only full, filled stars are shown — no half-stars.
///
/// Each star `GestureDetector` carries a [ValueKey] of the form `'star_N'`
/// (where N is 1–5) so widget and integration tests can locate them reliably.
class StarRatingWidget extends StatefulWidget {
  const StarRatingWidget({
    super.key,
    required this.recipeId,
    required this.idSource,
    required this.ratingsService,
    this.starSize = 32.0,
    this.filledColor = Colors.amber,
    this.emptyColor = Colors.grey,
    this.onRatingChanged,
  });

  final String recipeId;

  /// Source collection of the recipe: `'global'` or `'custom'`.
  final String idSource;

  final UserRatingsService ratingsService;

  final double starSize;
  final Color filledColor;
  final Color emptyColor;

  /// Called after a successful save/delete with the new rating value.
  /// A value of `0` means the rating was cleared.
  final void Function(int newRating)? onRatingChanged;

  @override
  State<StarRatingWidget> createState() => _StarRatingWidgetState();
}

class _StarRatingWidgetState extends State<StarRatingWidget> {
  bool _saving = false;

  Future<void> _handleTap(int tappedStar, int currentRating) async {
    if (_saving) return;

    // Tapping the only filled star (star 1, rating == 1) clears the rating.
    // Any other tap just sets the rating to the tapped star number.
    final newRating = (tappedStar == 1 && currentRating == 1) ? 0 : tappedStar;

    setState(() => _saving = true);
    try {
      if (newRating == 0) {
        await widget.ratingsService.deleteRating(
          recipeId: widget.recipeId,
          idSource: widget.idSource,
        );
      } else {
        await widget.ratingsService.setRating(
          recipeId: widget.recipeId,
          idSource: widget.idSource,
          rating: newRating,
        );
      }
      widget.onRatingChanged?.call(newRating);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to save rating. Try again.')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<int?>(
      stream: widget.ratingsService.watchRating(
        recipeId: widget.recipeId,
        idSource: widget.idSource,
      ),
      builder: (context, snapshot) {
        final currentRating = snapshot.data ?? 0;

        return Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(5, (index) {
            final starNumber = index + 1; // 1-indexed
            final isFilled = starNumber <= currentRating;

            return GestureDetector(
              key: ValueKey('star_$starNumber'),
              onTap: _saving
                  ? null
                  : () => _handleTap(starNumber, currentRating),
              child: Icon(
                isFilled ? Icons.star : Icons.star_border,
                size: widget.starSize,
                color: isFilled ? widget.filledColor : widget.emptyColor,
              ),
            );
          }),
        );
      },
    );
  }
}
