import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../models/ingredient.dart';
import '../services/user_foods_service.dart';
import '../theme/app_theme.dart';
import '../utils/food_expiry_date.dart';

const int _kMaxExpiringHomeItems = 3;

List<Ingredient> selectSoonestExpiringWithKnownDate(
  List<QueryDocumentSnapshot<Map<String, dynamic>>> docs, {
  int limit = _kMaxExpiringHomeItems,
}) {
  final scored = <({DateTime expiryDay, Ingredient ingredient})>[];
  for (final doc in docs) {
    final d = doc.data();
    final exp = parseFoodExpiryDate(d['expiryDate'] as String?);
    if (exp == null) continue;
    scored.add((expiryDay: DateTime(exp.year, exp.month, exp.day), ingredient: Ingredient.fromMap(d)));
  }
  scored.sort((a, b) {
    final c = a.expiryDay.compareTo(b.expiryDay);
    if (c != 0) return c;
    return a.ingredient.name.toLowerCase().compareTo(b.ingredient.name.toLowerCase());
  });
  return [for (var i = 0; i < scored.length && i < limit; i++) scored[i].ingredient];
}

/// Home / scanner tab: up to three pantry items with the nearest expiry dates.
class NextExpiringFoodsHomeCard extends StatelessWidget {
  const NextExpiringFoodsHomeCard({
    super.key,
    this.userFoodsService,
    this.firebaseAuth,
    this.onOpenPantry,
  });

  final UserFoodsService? userFoodsService;
  final FirebaseAuth? firebaseAuth;
  final VoidCallback? onOpenPantry;

  @override
  Widget build(BuildContext context) {
    final auth = firebaseAuth ?? FirebaseAuth.instance;
    final uid = auth.currentUser?.uid;
    if (uid == null) {
      return const SizedBox.shrink();
    }

    final foodsSvc = userFoodsService ?? UserFoodsService();

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: foodsSvc.watchFoods(),
      builder: (context, snap) {
        if (snap.hasError) {
          return _ExpiringFoodsCardFrame(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Não foi possível carregar a despensa.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.error,
                      ),
                ),
                if (onOpenPantry != null) ...[
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: onOpenPantry,
                    child: const Text('Abrir despensa'),
                  ),
                ],
              ],
            ),
          );
        }

        if (snap.connectionState == ConnectionState.waiting && !snap.hasData) {
          return const _ExpiringFoodsCardFrame(
            child: SizedBox(
              height: 28,
              child: Align(
                alignment: Alignment.centerLeft,
                child: SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            ),
          );
        }

        final docs = snap.data?.docs ?? const <QueryDocumentSnapshot<Map<String, dynamic>>>[];
        final soonest = selectSoonestExpiringWithKnownDate(docs);

        if (soonest.isEmpty) {
          return _ExpiringFoodsCardFrame(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.event_available_outlined,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      size: 22,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'A expirar em breve',
                            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                  color: Theme.of(context).colorScheme.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Sem itens com validade registada.',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                                ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Adiciona produtos na despensa para veres o que expira primeiro.',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (onOpenPantry != null) ...[
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: onOpenPantry,
                      icon: const Icon(Icons.kitchen_outlined, size: 18),
                      label: const Text('Ir para a despensa'),
                    ),
                  ),
                ],
              ],
            ),
          );
        }

        return Material(
          key: const ValueKey<String>('home_expiring_foods_ink'),
          color: Theme.of(context).colorScheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(AppRadii.lg),
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadii.lg),
            onTap: onOpenPantry,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.hourglass_top_outlined,
                        color: Theme.of(context).colorScheme.primary,
                        size: 26,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'A expirar em breve',
                              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                    color: Theme.of(context).colorScheme.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                            const SizedBox(height: 8),
                            ..._buildRows(context, soonest),
                          ],
                        ),
                      ),
                      if (onOpenPantry != null)
                        Icon(
                          Icons.chevron_right,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  List<Widget> _buildRows(BuildContext context, List<Ingredient> items) {
    final children = <Widget>[];
    for (var i = 0; i < items.length; i++) {
      final ing = items[i];
      if (i > 0) {
        children.add(
          Divider(
            height: 14,
            thickness: 1,
            color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.55),
          ),
        );
      }
      final brand = (ing.brand ?? '').trim();
      children.add(
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              ing.name,
              key: i == 0 ? const ValueKey<String>('home_expiring_first_name') : null,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            if (brand.isNotEmpty) ...[
              const SizedBox(height: 2),
              Text(
                brand,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      fontStyle: FontStyle.italic,
                    ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
            const SizedBox(height: 2),
            Text(
              describePantryExpiryDaysLeftPt(ing.daysLeft),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: ing.daysLeft < 0
                        ? Theme.of(context).colorScheme.error
                        : Theme.of(context).colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ],
        ),
      );
    }
    return children;
  }
}

class _ExpiringFoodsCardFrame extends StatelessWidget {
  const _ExpiringFoodsCardFrame({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey<String>('home_expiring_foods_frame'),
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppRadii.lg),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: child,
    );
  }
}
