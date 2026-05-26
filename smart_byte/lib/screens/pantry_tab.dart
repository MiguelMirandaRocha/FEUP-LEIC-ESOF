import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../models/ingredient_type.dart';
import '../services/ingredient_types_service.dart';
import '../models/ingredient.dart';
import '../services/user_foods_service.dart';
import '../widgets/ingredient_card.dart';
import '../widgets/create_custom_ingredient_dialog.dart' show kOtherTagId;
import '../theme/app_theme.dart';

enum PantrySortMode { expiry, alphabetical, dateAdded }

extension PantrySortModeExt on PantrySortMode {
  PantrySortMode get next => switch (this) {
        PantrySortMode.expiry => PantrySortMode.alphabetical,
        PantrySortMode.alphabetical => PantrySortMode.dateAdded,
        PantrySortMode.dateAdded => PantrySortMode.expiry,
      };

  String get label => switch (this) {
        PantrySortMode.expiry => 'Validade',
        PantrySortMode.alphabetical => 'A–Z',
        PantrySortMode.dateAdded => 'Recentes',
      };

  IconData get icon => switch (this) {
        PantrySortMode.expiry => Icons.calendar_today_outlined,
        PantrySortMode.alphabetical => Icons.sort_by_alpha,
        PantrySortMode.dateAdded => Icons.access_time,
      };
}

enum PantryExpiryFilter {
  all,
  within24h,
  within48h,
  within72h,
  within7d,
  within14d,
  expired,
  noExpiry,
}

extension PantryExpiryFilterExt on PantryExpiryFilter {
  String get label => switch (this) {
        PantryExpiryFilter.all => 'Tudo',
        PantryExpiryFilter.within24h => '24h',
        PantryExpiryFilter.within48h => '48h',
        PantryExpiryFilter.within72h => '72h',
        PantryExpiryFilter.within7d => '7 dias',
        PantryExpiryFilter.within14d => '14 dias',
        PantryExpiryFilter.expired => 'Expirado',
        PantryExpiryFilter.noExpiry => 'Sem validade',
      };
}

class PantryTab extends StatefulWidget {
  PantryTab({
    super.key,
    UserFoodsService? userFoodsService,
    IngredientTypesService? ingredientTypesService,
    this.initialExpiryFilter = PantryExpiryFilter.all,
  })  : _userFoodsService = userFoodsService ?? UserFoodsService(),
        _ingredientTypesService = ingredientTypesService ?? IngredientTypesService();

  final UserFoodsService _userFoodsService;
  final IngredientTypesService _ingredientTypesService;

  /// If set, the Pantry will start with this expiry filter pre-activated.
  /// Used when navigating from a notification tap.
  final PantryExpiryFilter initialExpiryFilter;

  @override
  State<PantryTab> createState() => _PantryTabState();
}

class _PantryTabState extends State<PantryTab> with AutomaticKeepAliveClientMixin {
  PantrySortMode _sortMode = PantrySortMode.expiry;
  Map<int, String> _tagNameById = const {};
  List<int> _tagIdsSorted = const [];
  Map<String, IngredientType> _ingredientTypeById = const {};

  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  int? _selectedTagId; // null => all categories
  PantryExpiryFilter _expiryFilter = PantryExpiryFilter.all;

  bool _normalizing = false;
  DateTime? _lastNormalizeAttempt;

  @override
  void initState() {
    super.initState();
    _expiryFilter = widget.initialExpiryFilter;
    _loadTagCatalog();
    _loadIngredientTypesIndex();
    _searchController.addListener(() {
      final next = _searchController.text;
      if (next == _searchQuery) return;
      setState(() => _searchQuery = next);
    });
  }

  Future<void> _loadTagCatalog() async {
    try {
      final tags = await widget._ingredientTypesService.fetchIngredientTags();
      if (!mounted) return;
      setState(() {
        _tagNameById = {for (final t in tags) t.id: t.name};
        _tagIdsSorted = tags.map((t) => t.id).toList()..sort();
      });
    } catch (_) {
      // Silent fallback: category will render as "Other" when unknown.
      if (!mounted) return;
      setState(() {
        _tagNameById = const {};
        _tagIdsSorted = const [];
      });
    }
  }

  Future<void> _loadIngredientTypesIndex() async {
    try {
      final list = await widget._ingredientTypesService.fetchIngredientTypes();
      if (!mounted) return;
      setState(() {
        _ingredientTypeById = {for (final t in list) t.id: t};
      });
    } catch (_) {
      try {
        final list = await widget._ingredientTypesService.loadBundledCatalog();
        if (!mounted) return;
        setState(() {
          _ingredientTypeById = {for (final t in list) t.id: t};
        });
      } catch (_) {
        if (!mounted) return;
        setState(() => _ingredientTypeById = const {});
      }
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  bool get wantKeepAlive => true;

  List<QueryDocumentSnapshot<Map<String, dynamic>>> _sorted(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  ) {
    final copy = List.of(docs);
    switch (_sortMode) {
      case PantrySortMode.expiry:
        copy.sort((a, b) {
          final ea = _tryParseExpiry(a.data()['expiryDate'] as String?);
          final eb = _tryParseExpiry(b.data()['expiryDate'] as String?);
          if (ea == null && eb == null) return 0;
          if (ea == null) return 1;
          if (eb == null) return -1;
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

  Ingredient _ingredientFromDoc(Map<String, dynamic> d) {
    final merged = Map<String, dynamic>.from(d);
    final id = merged['ingredientTypeId']?.toString().trim();
    if (id != null && id.isNotEmpty) {
      final t = _ingredientTypeById[id];
      if (t != null) {
        merged['imageFrontUrl'] = t.displayImage;
      } else {
        merged.remove('imageFrontUrl');
      }
    } else {
      merged.remove('imageFrontUrl');
    }
    final base = Ingredient.fromMap(merged);
    final expiry = _tryParseExpiry(d['expiryDate'] as String?);
    if (expiry != null) return base;

    // Preserve the "no expiry" state for filtering/sorting by using a far-future date,
    // while still letting IngredientCard show a consistent progress UI.
    return Ingredient(
      name: base.name,
      brand: base.brand,
      quantity: base.quantity,
      amount: base.amount,
      units: base.units,
      addedDate: base.addedDate,
      expirationDate: DateTime(9999, 12, 31),
      imageUrl: base.imageUrl,
      tags: base.tags,
    );
  }

  bool _hasExpiry(Map<String, dynamic> d) =>
      _tryParseExpiry(d['expiryDate'] as String?) != null;

  List<QueryDocumentSnapshot<Map<String, dynamic>>> _applyFilters(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  ) {
    final query = _searchQuery.trim().toLowerCase();
    final selectedTag = _selectedTagId;
    final filter = _expiryFilter;

    final now = DateTime.now();
    final todayOnly = DateTime(now.year, now.month, now.day);

    bool matchesName(Map<String, dynamic> d) {
      if (query.isEmpty) return true;
      return Ingredient.fromMap(d).name.toLowerCase().contains(query);
    }

    bool matchesCategory(Map<String, dynamic> d) {
      if (selectedTag == null) return true;
      final raw = d['tag_id'];
      final tagId =
          (raw is num) ? raw.toInt() : int.tryParse(raw?.toString() ?? '');
      return tagId == selectedTag;
    }

    int? daysLeft(Map<String, dynamic> d) {
      final expiry = _tryParseExpiry(d['expiryDate'] as String?);
      if (expiry == null) return null;
      final expiryOnly = DateTime(expiry.year, expiry.month, expiry.day);
      return expiryOnly.difference(todayOnly).inDays;
    }

    bool matchesExpiry(Map<String, dynamic> d) {
      final dl = daysLeft(d);
      switch (filter) {
        case PantryExpiryFilter.all:
          return true;
        case PantryExpiryFilter.noExpiry:
          return dl == null;
        case PantryExpiryFilter.expired:
          return dl != null && dl < 0;
        case PantryExpiryFilter.within24h:
          return dl != null && dl >= 0 && dl <= 1;
        case PantryExpiryFilter.within48h:
          return dl != null && dl >= 0 && dl <= 2;
        case PantryExpiryFilter.within72h:
          return dl != null && dl >= 0 && dl <= 3;
        case PantryExpiryFilter.within7d:
          return dl != null && dl >= 0 && dl <= 7;
        case PantryExpiryFilter.within14d:
          return dl != null && dl >= 0 && dl <= 14;
      }
    }

    final out = <QueryDocumentSnapshot<Map<String, dynamic>>>[];
    for (final doc in docs) {
      final d = doc.data();
      if (!matchesName(d)) continue;
      if (!matchesCategory(d)) continue;
      if (!matchesExpiry(d)) continue;
      out.add(doc);
    }
    return out;
  }

  List<QueryDocumentSnapshot<Map<String, dynamic>>> _sortedWithNoExpiryLast(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  ) {
    if (_sortMode != PantrySortMode.expiry) return _sorted(docs);
    final copy = List.of(docs);
    copy.sort((a, b) {
      final da = a.data();
      final db = b.data();
      final ea = _tryParseExpiry(da['expiryDate'] as String?);
      final eb = _tryParseExpiry(db['expiryDate'] as String?);
      if (ea == null && eb == null) return 0;
      if (ea == null) return 1; // no expiry last
      if (eb == null) return -1;
      final aOnly = DateTime(ea.year, ea.month, ea.day);
      final bOnly = DateTime(eb.year, eb.month, eb.day);
      return aOnly.compareTo(bOnly);
    });
    return copy;
  }

  String _docName(Map<String, dynamic> d) =>
      (d['name_pt'] as String?) ??
      (d['name'] as String?) ??
      (d['genericName'] as String?) ??
      (d['productName'] as String?) ??
      '';

  DateTime? _docTimestamp(Map<String, dynamic> d) {
    final raw = d['addedAt'] ?? d['createdAt'];
    if (raw is Timestamp) return raw.toDate();
    if (raw is String) return DateTime.tryParse(raw);
    return null;
  }

  String _formatDdMmYyyy(DateTime d) {
    final dd = d.day.toString().padLeft(2, '0');
    final mm = d.month.toString().padLeft(2, '0');
    return '$dd/$mm/${d.year}';
  }

  IngredientType? _matchIngredientTypeFromText(String text) {
    final t = text.trim().toLowerCase();
    if (t.isEmpty) return null;

    IngredientType? best;
    var bestScore = 0;
    for (final it in _ingredientTypeById.values) {
      var score = 0;
      for (final candidate in [it.namePt, it.nameEn]) {
        final n = candidate.toLowerCase().trim();
        if (n.length < 3) continue;
        if (t.contains(n)) score += n.length;
      }
      if (score > bestScore) {
        bestScore = score;
        best = it;
      }
    }
    const minScore = 4;
    if (best != null && bestScore >= minScore) return best;
    return null;
  }

  Future<void> _normalizeLegacyDocs(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  ) async {
    if (_normalizing) return;
    if (_ingredientTypeById.isEmpty) return;

    final last = _lastNormalizeAttempt;
    final now = DateTime.now();
    if (last != null && now.difference(last) < const Duration(seconds: 20)) {
      return;
    }
    _lastNormalizeAttempt = now;

    final toUpdate =
        <QueryDocumentSnapshot<Map<String, dynamic>>>[];
    for (final doc in docs) {
      final d = doc.data();
      if (d['normalizedAt'] != null) continue;

      final rawTag = d['tag_id'];
      final tagId = (rawTag is num)
          ? rawTag.toInt()
          : int.tryParse(rawTag?.toString() ?? '');

      final expiry = _tryParseExpiry(d['expiryDate'] as String?);
      final needsTag = tagId == null || tagId <= 0;
      final needsExpiry = expiry == null;

      if (!needsTag && !needsExpiry) continue;
      toUpdate.add(doc);
      if (toUpdate.length >= 20) break; // throttle per attempt
    }

    if (toUpdate.isEmpty) return;

    _normalizing = true;
    try {
      final batch = FirebaseFirestore.instance.batch();

      for (final doc in toUpdate) {
        final d = doc.data();
        final updates = <String, dynamic>{};

        final rawTag = d['tag_id'];
        final tagId = (rawTag is num)
            ? rawTag.toInt()
            : int.tryParse(rawTag?.toString() ?? '');
        final hasValidTag = tagId != null && tagId > 0;

        final expiry = _tryParseExpiry(d['expiryDate'] as String?);
        final hasValidExpiry = expiry != null;

        IngredientType? type;
        final ingredientTypeId = d['ingredientTypeId']?.toString().trim();
        if (ingredientTypeId != null && ingredientTypeId.isNotEmpty) {
          type = _ingredientTypeById[ingredientTypeId];
        }
        type ??= _matchIngredientTypeFromText(_docName(d));

        if (!hasValidTag) {
          final resolved = type?.tagId;
          updates['tag_id'] = (resolved != null && resolved > 0) ? resolved : 9;
        }

        if (!hasValidExpiry) {
          final addedAt = _docTimestamp(d);
          final shelf = type?.suggestedShelfLifeDays;
          if (addedAt != null && shelf != null && shelf > 0) {
            final onlyAdded = DateTime(addedAt.year, addedAt.month, addedAt.day);
            final computed = onlyAdded.add(Duration(days: shelf));
            updates['expiryDate'] = _formatDdMmYyyy(computed);
            updates['expiryAuto'] = true;
          }
        }

        if (updates.isNotEmpty) {
          updates['normalizedAt'] = FieldValue.serverTimestamp();
          updates['normalizedBy'] = 'client';
          batch.update(doc.reference, updates);
        }
      }

      await batch.commit();
    } catch (_) {
      // Fail silently: normalization is best-effort and should never block Pantry.
    } finally {
      _normalizing = false;
    }
  }

  Future<void> _deleteExpiredDocs(
    BuildContext context,
    List<QueryDocumentSnapshot<Map<String, dynamic>>> expiredDocs,
  ) async {
    final count = expiredDocs.length;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remover items expirados?'),
        content: Text(
          'Tem a certeza que quer remover os $count item${count == 1 ? '' : 's'} expirado${count == 1 ? '' : 's'} da sua despensa?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Theme.of(context).colorScheme.error),
            child: const Text('Remover'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      try {
        await widget._userFoodsService.deleteFoods(
          expiredDocs.map((d) => d.id).toList(),
        );
        if (mounted) setState(() => _expiryFilter = PantryExpiryFilter.all);
      } catch (_) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Erro ao remover items. Tenta novamente.',
                style: TextStyle(color: Theme.of(context).colorScheme.onError),
              ),
              backgroundColor: Theme.of(context).colorScheme.error,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    }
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

        final rawAll = snapshot.data?.docs ?? const [];
        if (rawAll.isEmpty) {
          final emptyBody = Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.kitchen_outlined,
                  size: 80,
                  color: Theme.of(context).colorScheme.primary.withOpacity(0.5),
                ),
                const SizedBox(height: 24),
                Text(
                  'Despensa vazia',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Ainda não tens alimentos.\nUsa o Scanner ou Pesquisar para adicionar.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          );
          if (MediaQuery.disableAnimationsOf(context)) {
            return Center(child: emptyBody);
          }
          return Center(
            child: TweenAnimationBuilder<double>(
              key: const ValueKey<String>('pantry_empty'),
              tween: Tween(begin: 0, end: 1),
              duration: AppMotion.listReveal,
              curve: Curves.easeOutCubic,
              builder: (context, t, child) {
                return Opacity(
                  opacity: t,
                  child: Transform.translate(
                    offset: Offset(0, 12 * (1 - t)),
                    child: child,
                  ),
                );
              },
              child: emptyBody,
            ),
          );
        }

        // Best-effort normalization of legacy docs (missing tag_id/expiryDate).
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _normalizeLegacyDocs(rawAll);
        });

        final expiredDocs = rawAll.where((doc) {
          final expiry = _tryParseExpiry(doc.data()['expiryDate'] as String?);
          if (expiry == null) return false;
          final expiryOnly = DateTime(expiry.year, expiry.month, expiry.day);
          final todayOnly = DateTime.now();
          return DateTime(todayOnly.year, todayOnly.month, todayOnly.day)
              .isAfter(expiryOnly);
        }).toList();

        final filtered = _applyFilters(rawAll);
        final docs = _sortedWithNoExpiryLast(filtered);

        return CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
              sliver: SliverToBoxAdapter(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Flexible(
                            child: Text(
                              'Despensa',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: -1,
                                    color: Theme.of(context).colorScheme.onSurface,
                                  ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Text(
                              '${docs.length} item${docs.length == 1 ? '' : 's'}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    _SortChip(
                      mode: _sortMode,
                      onTap: () => setState(() => _sortMode = _sortMode.next),
                    ),
                  ],
                ),
              ),
            ),
            if (expiredDocs.isNotEmpty)
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                sliver: SliverToBoxAdapter(
                  child: _ExpiredBanner(
                    count: expiredDocs.length,
                    onView: () => setState(() => _expiryFilter = PantryExpiryFilter.expired),
                    onRemove: () => _deleteExpiredDocs(context, expiredDocs),
                  ),
                ),
              ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surface,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Theme.of(context).colorScheme.shadow.withOpacity(0.08),
                            blurRadius: 10,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: TextField(
                        controller: _searchController,
                        decoration: InputDecoration(
                          hintText: 'Procurar ingrediente…',
                          hintStyle: TextStyle(
                            color: Theme.of(context).colorScheme.onSurfaceVariant.withOpacity(0.7),
                          ),
                          prefixIcon: Icon(
                            Icons.search,
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide.none,
                          ),
                          filled: true,
                          fillColor: Theme.of(context).colorScheme.surface,
                          contentPadding: const EdgeInsets.symmetric(vertical: 14),
                          suffixIcon: _searchQuery.trim().isEmpty
                              ? null
                              : IconButton(
                                  tooltip: 'Limpar',
                                  onPressed: () => _searchController.clear(),
                                  icon: const Icon(Icons.close),
                                ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    _CategoryFilterRow(
                      tagIds: _tagIdsSorted,
                      tagNameById: _tagNameById,
                      selectedTagId: _selectedTagId,
                      onSelected: (id) => setState(() => _selectedTagId = id == _selectedTagId ? null : id),
                    ),
                    const SizedBox(height: 10),
                    _ExpiryFilterRow(
                      key: const ValueKey('expiryFilterRow'),
                      value: _expiryFilter,
                      onSelected: (v) => setState(() => _expiryFilter = v == _expiryFilter ? PantryExpiryFilter.all : v),
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: EdgeInsets.fromLTRB(16, 0, 16, 24 + MediaQuery.of(context).padding.bottom),
              sliver: SliverGrid.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                  childAspectRatio: 0.65,
                ),
                itemCount: docs.length,
                itemBuilder: (context, index) {
                  final doc = docs[index];
                  final d = doc.data();
                  final ingredient = _ingredientFromDoc(d);
                  final rawTagId = d['tag_id'];
                  final tagId =
                      (rawTagId is num) ? rawTagId.toInt() : int.tryParse('$rawTagId');
                  final categoryLabel = (tagId != null && tagId > 0)
                      ? (_tagNameById[tagId] ?? (tagId == kOtherTagId ? 'Other' : null))
                      : null;
                  final hasExpiry = _hasExpiry(d);
                  return IngredientCard(
                    ingredient: ingredient,
                    onTap: () {
                      showModalBottomSheet<void>(
                        context: context,
                        isScrollControlled: true,
                        showDragHandle: true,
                        builder: (sheetContext) => _IngredientSheet(
                          ingredient: ingredient,
                          hasExpiry: hasExpiry,
                          categoryLabel: categoryLabel,
                          foodId: doc.id,
                          userFoodsService: widget._userFoodsService,
                          onDeleteError: () {
                            final cs = Theme.of(context).colorScheme;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Erro ao remover ingrediente. Tenta novamente.',
                                  style: TextStyle(color: cs.onError),
                                ),
                                backgroundColor: cs.error,
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          },
                        ),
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

class _CategoryFilterRow extends StatelessWidget {
  const _CategoryFilterRow({
    required this.tagIds,
    required this.tagNameById,
    required this.selectedTagId,
    required this.onSelected,
  });

  final List<int> tagIds;
  final Map<int, String> tagNameById;
  final int? selectedTagId;
  final ValueChanged<int?> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Categoria',
          style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          child: Row(
            children: [
              if (selectedTagId == null)
                _buildModernChip(context, 'Tudo', true, () => onSelected(null))
              else ...[
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: _buildModernChip(context, tagNameById[selectedTagId] ?? 'Tag $selectedTagId', true, () => onSelected(selectedTagId)),
                ),
                _buildModernChip(context, 'Tudo', false, () => onSelected(null)),
              ],
              const SizedBox(width: 8),
              for (final id in tagIds.where((id) => id != selectedTagId))
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: _buildModernChip(context, tagNameById[id] ?? 'Tag $id', false, () => onSelected(id)),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildModernChip(BuildContext context, String label, bool isSelected, VoidCallback onTap) {
    final theme = Theme.of(context);
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? theme.colorScheme.primary : theme.colorScheme.surfaceContainerHighest.withOpacity(0.5),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.transparent),
        ),
        child: Text(
          label,
          style: theme.textTheme.labelLarge?.copyWith(
            color: isSelected ? theme.colorScheme.onPrimary : theme.colorScheme.onSurfaceVariant,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

class _ExpiryFilterRow extends StatelessWidget {
  const _ExpiryFilterRow({
    super.key,
    required this.value,
    required this.onSelected,
  });

  final PantryExpiryFilter value;
  final ValueChanged<PantryExpiryFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final filters = [
      value,
      ...PantryExpiryFilter.values.where((f) => f != value),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Validade',
          style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          child: Row(
            children: [
              for (final f in filters)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: _buildModernChip(context, f.label, value == f, () => onSelected(f)),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildModernChip(BuildContext context, String label, bool isSelected, VoidCallback onTap) {
    final theme = Theme.of(context);
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? theme.colorScheme.primary : theme.colorScheme.surfaceContainerHighest.withOpacity(0.5),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.transparent),
        ),
        child: Text(
          label,
          style: theme.textTheme.labelLarge?.copyWith(
            color: isSelected ? theme.colorScheme.onPrimary : theme.colorScheme.onSurfaceVariant,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
          ),
        ),
      ),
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
  const _IngredientSheet({
    required this.ingredient,
    required this.hasExpiry,
    required this.categoryLabel,
    required this.foodId,
    required this.userFoodsService,
    required this.onDeleteError,
  });

  final Ingredient ingredient;
  final bool hasExpiry;
  final String? categoryLabel;
  final String foodId;
  final VoidCallback onDeleteError;
  final UserFoodsService userFoodsService;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final daysLeft = ingredient.daysLeft;

    final daysText = (daysLeft < 0)
        ? 'Expirado há ${-daysLeft} dia(s)'
        : daysLeft == 0
            ? 'Expira hoje'
            : 'Faltam $daysLeft dia(s)';

    final expiryText = hasExpiry
        ? 'Validade: ${ingredient.expirationDate.day.toString().padLeft(2, '0')}/${ingredient.expirationDate.month.toString().padLeft(2, '0')}/${ingredient.expirationDate.year}'
        : 'Validade: não definida';

    return SafeArea(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(28),
                child: SizedBox(
                  width: 140,
                  height: 140,
                  child: (ingredient.imageUrl != null &&
                          ingredient.imageUrl!.isNotEmpty)
                      ? Image.network(
                          ingredient.imageUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              Container(
                            color: theme.colorScheme.surfaceContainerHighest,
                            child: const Icon(Icons.fastfood, size: 64),
                          ),
                        )
                      : Container(
                          color: theme.colorScheme.surfaceContainerHighest,
                          child: const Icon(Icons.fastfood, size: 64),
                        ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              ingredient.name,
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w900,
                letterSpacing: -0.5,
              ),
            ),
            if (categoryLabel != null) ...[
              const SizedBox(height: 4),
              Text(
                categoryLabel!,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
            const SizedBox(height: 8),
            Text(
              ingredient.brand ?? 'Sem marca',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontStyle: FontStyle.italic,
              ),
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest.withOpacity(0.3),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  if (ingredient.quantity != null) ...[
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primary.withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.scale_outlined, size: 22, color: theme.colorScheme.primary),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Text(
                            ingredient.quantity!,
                            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 24),
                  ],
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: daysLeft < 0
                              ? theme.colorScheme.error.withOpacity(0.12)
                              : theme.colorScheme.primary.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.calendar_today,
                          size: 22,
                          color: daysLeft < 0 ? theme.colorScheme.error : theme.colorScheme.primary,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              expiryText,
                              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              daysText,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: daysLeft < 0
                                    ? theme.colorScheme.error
                                    : theme.colorScheme.onSurfaceVariant,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            FilledButton(
              onPressed: () async {
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Remover ingrediente?'),
                    content: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: ingredient.name,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const TextSpan(text: ' será removido da tua despensa.'),
                        ],
                      ),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Cancelar'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context, true),
                        style: TextButton.styleFrom(
                          foregroundColor: Theme.of(context).colorScheme.error,
                        ),
                        child: const Text('Remover'),
                      ),
                    ],
                  ),
                );
                if (confirmed == true) {
                  try {
                    await userFoodsService.deleteFood(foodId);
                    if (context.mounted) Navigator.pop(context);
                  } catch (_) {
                    if (context.mounted) {
                      Navigator.pop(context);
                      onDeleteError();
                    }
                  }
                }
              },
              style: FilledButton.styleFrom(
                backgroundColor: theme.colorScheme.error,
                foregroundColor: theme.colorScheme.onError,
                padding: const EdgeInsets.symmetric(vertical: 18),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: const Text('Remover', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () => Navigator.pop(context),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 18),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: const Text('Concluído', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    ));
  }
}

class _ExpiredBanner extends StatelessWidget {
  const _ExpiredBanner({
    required this.count,
    required this.onView,
    required this.onRemove,
  });

  final int count;
  final VoidCallback onView;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: cs.errorContainer,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cs.error.withOpacity(0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: cs.onErrorContainer, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Há items fora do prazo de validade!',
                  style: TextStyle(
                    color: cs.onErrorContainer,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: onView,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: cs.error,
                    side: BorderSide(color: cs.error.withOpacity(0.5)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                  child: const Text('Ver items', style: TextStyle(fontWeight: FontWeight.w600)),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton(
                  onPressed: onRemove,
                  style: FilledButton.styleFrom(
                    backgroundColor: cs.error,
                    foregroundColor: cs.onError,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                  child: const Text('Remover', style: TextStyle(fontWeight: FontWeight.w600)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

DateTime? _tryParseExpiry(String? raw) {
  if (raw == null) return null;
  final s = raw.trim();
  if (s.isEmpty) return null;

  final parts = s.split('/');
  if (parts.length == 3) {
    final d = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    final y = int.tryParse(parts[2]);
    if (d != null && m != null && y != null) {
      return DateTime(y, m, d);
    }
  }

  return DateTime.tryParse(s);
}