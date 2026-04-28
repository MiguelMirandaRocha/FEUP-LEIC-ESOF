import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../models/ingredient.dart';
import '../services/user_foods_service.dart';
import '../widgets/ingredient_card.dart';

enum PantrySortMode { expiry, alphabetical, dateAdded }

extension PantrySortModeExt on PantrySortMode {
  PantrySortMode get next => switch (this) {
        PantrySortMode.expiry => PantrySortMode.alphabetical,
        PantrySortMode.alphabetical => PantrySortMode.dateAdded,
        PantrySortMode.dateAdded => PantrySortMode.expiry,
      };

  String get label => switch (this) {
        PantrySortMode.expiry => 'Expiry Date',
        PantrySortMode.alphabetical => 'A–Z',
        PantrySortMode.dateAdded => 'Recent',
      };

  IconData get icon => switch (this) {
        PantrySortMode.expiry => Icons.calendar_today_outlined,
        PantrySortMode.alphabetical => Icons.sort_by_alpha,
        PantrySortMode.dateAdded => Icons.access_time,
      };
}

class PantryTab extends StatefulWidget {
  PantryTab({super.key, UserFoodsService? userFoodsService})
      : _userFoodsService = userFoodsService ?? UserFoodsService();

  final UserFoodsService _userFoodsService;

  @override
  State<PantryTab> createState() => _PantryTabState();
}

class _PantryTabState extends State<PantryTab> with AutomaticKeepAliveClientMixin {
  PantrySortMode _sortMode = PantrySortMode.expiry;

  @override
  bool get wantKeepAlive => true;

  List<QueryDocumentSnapshot<Map<String, dynamic>>> _sorted(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  ) {
    final copy = List.of(docs);
    switch (_sortMode) {
      case PantrySortMode.expiry:
        copy.sort((a, b) {
          final ea = Ingredient.fromMap(a.data()).expirationDate;
          final eb = Ingredient.fromMap(b.data()).expirationDate;
          return ea.compareTo(eb);
        });
      case PantrySortMode.alphabetical:
        copy.sort((a, b) {
          final na = Ingredient.fromMap(a.data()).name.toLowerCase();
          final nb = Ingredient.fromMap(b.data()).name.toLowerCase();
          return na.compareTo(nb);
        });
      case PantrySortMode.dateAdded:
        copy.sort((a, b) {
          final ta = Ingredient.fromMap(a.data()).addedDate;
          final tb = Ingredient.fromMap(b.data()).addedDate;
          return tb.compareTo(ta); // newest first
        });
    }
    return copy;
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: widget._userFoodsService.watchFoods(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: Text('Erro: ${snapshot.error}'));
        }

        final waitingFirstPaint =
            snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData;
        if (waitingFirstPaint) {
          return const Center(child: CircularProgressIndicator());
        }

        final raw = snapshot.data?.docs ?? const [];
        if (raw.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'Ainda não tens alimentos.\nUsa o Scanner ou Pesquisar para adicionar.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),
            ),
          );
        }

        final docs = _sorted(raw);

        return CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              sliver: SliverToBoxAdapter(
                child: Row(
                  children: [
                    Text(
                      'Pantry',
                      style: Theme.of(context)
                          .textTheme
                          .titleLarge
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const Spacer(),
                    Text(
                      '${docs.length} item${docs.length == 1 ? '' : 's'}',
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: Colors.grey[600]),
                    ),
                    const SizedBox(width: 8),
                    _SortChip(
                      mode: _sortMode,
                      onTap: () =>
                          setState(() => _sortMode = _sortMode.next),
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              sliver: SliverGrid.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.78,
                ),
                itemCount: docs.length,
                itemBuilder: (context, index) {
                  final doc = docs[index];
                  final ingredient = Ingredient.fromMap(doc.data());
                  return IngredientCard(
                    ingredient: ingredient,
                    onTap: () {
                      showModalBottomSheet<void>(
                        context: context,
                        showDragHandle: true,
                        builder: (context) => _IngredientSheet(ingredient: ingredient),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

class _SortChip extends StatelessWidget {
  const _SortChip({required this.mode, required this.onTap});

  final PantrySortMode mode;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      avatar: Icon(mode.icon, size: 16),
      label: Text(mode.label),
      onPressed: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      visualDensity: VisualDensity.compact,
      labelStyle: Theme.of(context).textTheme.labelSmall,
    );
  }
}

class _IngredientSheet extends StatelessWidget {
  const _IngredientSheet({required this.ingredient});

  final Ingredient ingredient;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final daysLeft = ingredient.daysLeft;

    final daysText = (daysLeft < 0)
        ? 'Expirado há ${-daysLeft} dia(s)'
        : daysLeft == 0
            ? 'Expira hoje'
            : 'Faltam $daysLeft dia(s)';

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: SizedBox(
                    width: 72,
                    height: 72,
                    child: (ingredient.imageUrl != null &&
                            ingredient.imageUrl!.isNotEmpty)
                        ? Image.network(
                            ingredient.imageUrl!,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                Container(
                              color: theme.colorScheme.surfaceContainerHighest,
                              child: const Icon(Icons.fastfood, size: 32),
                            ),
                          )
                        : Container(
                            color: theme.colorScheme.surfaceContainerHighest,
                            child: const Icon(Icons.fastfood, size: 32),
                          ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        ingredient.name,
                        style: theme.textTheme.titleLarge
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        ingredient.brand ?? 'Sem marca',
                        style: theme.textTheme.bodyMedium,
                      ),
                      if (ingredient.quantity != null) ...[
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            const Icon(Icons.scale_outlined, size: 16),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                ingredient.quantity!,
                                style: theme.textTheme.bodyMedium,
                              ),
                            ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          const Icon(Icons.calendar_today, size: 16),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Validade: ${ingredient.expirationDate.day.toString().padLeft(2, '0')}/${ingredient.expirationDate.month.toString().padLeft(2, '0')}/${ingredient.expirationDate.year}',
                              style: theme.textTheme.bodyMedium,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        daysText,
                        style: theme.textTheme.bodySmall
                            ?.copyWith(color: Colors.grey[700]),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            FilledButton.tonalIcon(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.close),
              label: const Text('Fechar'),
            ),
          ],
        ),
      ),
    );
  }
}