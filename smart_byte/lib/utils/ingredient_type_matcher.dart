import 'package:openfoodfacts/openfoodfacts.dart';

import '../models/ingredient_type.dart';
import 'string_utils.dart';

/// Calculates the similarity score between an ingredient name and product tokens.
double _calculateFuzzyScore(String ingredientName, Set<String> productTokens) {
  final ingredientTokens = normalizeAndTokenize(ingredientName);
  if (ingredientTokens.isEmpty) return 0.0;

  int matched = 0;

  for (final iToken in ingredientTokens) {
    bool bestWordMatch = false;

    for (final pToken in productTokens) {
      // Allow 0 typos for words <= 3 chars, 1 typo for longer words.
      final int maxTypos = iToken.length <= 3 ? 0 : 1;
      
      if (levenshteinDistance(iToken, pToken) <= maxTypos) {
        bestWordMatch = true;
        break; // Match found for this ingredient token
      }
    }

    if (bestWordMatch) {
      matched++;
    }
  }

  // The score factors in the absolute number of matches and penalizes missing words.
  // We use (matched * matched) / total to favor ingredients where more words match
  // but heavily penalize if a large portion of the ingredient name is missing.
  return (matched * matched) / ingredientTokens.length;
}

/// Picks the best [IngredientType] for an Open Food Facts product using fuzzy token matching.
IngredientType? matchIngredientTypeFromProduct(
  Product product,
  List<IngredientType> catalog,
) {
  // Pool product name and generic name.
  // We include categories and brands as a secondary pool if no good match is found.
  final primaryText = '${product.productName ?? ''} ${product.genericName ?? ''}';
  final secondaryText = '${product.brands ?? ''} ${product.categoriesTags?.join(' ') ?? ''}';
  
  Set<String> productTokens = normalizeAndTokenize(primaryText);
  
  if (productTokens.isEmpty) {
    productTokens = normalizeAndTokenize(secondaryText);
  } else {
    // If we have primary tokens, we add secondary tokens as well to give them a chance
    productTokens.addAll(normalizeAndTokenize(secondaryText));
  }

  if (productTokens.isEmpty) return null;

  IngredientType? bestMatch;
  double bestScore = 0.0;

  for (final type in catalog) {
    // Compute score for both Portuguese and English names
    final scorePt = _calculateFuzzyScore(type.namePt, productTokens);
    final scoreEn = _calculateFuzzyScore(type.nameEn, productTokens);

    final maxScore = scorePt > scoreEn ? scorePt : scoreEn;

    if (maxScore > bestScore) {
      bestScore = maxScore;
      bestMatch = type;
    }
  }

  // Determine a threshold:
  // For a 1-word ingredient to match, we need a score of 1.0 (matched=1, total=1 => 1*1/1 = 1.0)
  // For a 2-word ingredient, 1 word matched => 1*1/2 = 0.5 (rejected below)
  // For a 2-word ingredient, 2 words matched => 2*2/2 = 2.0 (accepted)
  // For a 3-word ingredient, 2 words matched => 2*2/3 ≈ 1.33 (accepted)
  // Thus, setting minScore to 1.0 ensures we get solid matches.
  // However, we relax it slightly to 0.6 to catch partial matches where it makes sense.
  const double minScoreThreshold = 0.6;

  if (bestMatch != null && bestScore >= minScoreThreshold) {
    return bestMatch;
  }

  return null;
}
