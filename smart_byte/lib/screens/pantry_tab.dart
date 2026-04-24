import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../models/ingredient_type.dart';
import '../services/ingredient_types_service.dart';
import '../services/user_foods_service.dart';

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

enum PantryExpiryFilter {
  all,
  within24h,
  within48h,
  within7d,
  within14d,
  expired,
  noExpiry,
}

extension PantryExpiryFilterExt on PantryExpiryFilter {
  String get label => switch (this) {
        PantryExpiryFilter.all => 'All',
        PantryExpiryFilter.within24h => '24h',
        PantryExpiryFilter.within48h => '48h',
        PantryExpiryFilter.within7d => '7 days',
        PantryExpiryFilter.within14d => '14 days',
        PantryExpiryFilter.expired => 'Expired',
        PantryExpiryFilter.noExpiry => 'No expiry',
      };
}

class PantryTab extends StatefulWidget {
  PantryTab({
    super.key,
    UserFoodsService? userFoodsService,
    IngredientTypesService? ingredientTypesService,
  })  : _userFoodsService = userFoodsService ?? UserFoodsService(),
        _ingredientTypesService = ingredientTypesService ?? IngredientTypesService();

  final UserFoodsService _userFoodsService;
  final IngredientTypesService _ingredientTypesService;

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
          final na = _docName(a.data()).toLowerCase();
          final nb = _docName(b.data()).toLowerCase();
          return na.compareTo(nb);
        });
      case PantrySortMode.dateAdded:
        copy.sort((a, b) {
          final ta = _docTimestamp(a.data());
          final tb = _docTimestamp(b.data());
          if (ta == null && tb == null) return 0;
          if (ta == null) return 1;
          if (tb == null) return -1;
          return tb.compareTo(ta); // newest first
        });
    }
    return copy;
  }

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
      return _docName(d).toLowerCase().contains(query);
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

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: widget._userFoodsService.watchFoods(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: Text('Erro: ${snapshot.error}'));
        }

        // Só bloqueia o ecrã no primeiro carregamento; com dados em cache mostra já a grelha.
        final waitingFirstPaint =
            snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData;
        if (waitingFirstPaint) {
          return const Center(child: CircularProgressIndicator());
        }

        final rawAll = snapshot.data?.docs ?? const [];
        if (rawAll.isEmpty) {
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

        // Best-effort normalization of legacy docs (missing tag_id/expiryDate).
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _normalizeLegacyDocs(rawAll);
        });

        final filtered = _applyFilters(rawAll);
        final docs = _sortedWithNoExpiryLast(filtered);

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
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: 'Search ingredient...',
                        prefixIcon: const Icon(Icons.search),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        isDense: true,
                        suffixIcon: _searchQuery.trim().isEmpty
                            ? null
                            : IconButton(
                                tooltip: 'Clear',
                                onPressed: () => _searchController.clear(),
                                icon: const Icon(Icons.close),
                              ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    _CategoryFilterRow(
                      tagIds: _tagIdsSorted,
                      tagNameById: _tagNameById,
                      selectedTagId: _selectedTagId,
                      onSelected: (id) => setState(() => _selectedTagId = id),
                    ),
                    const SizedBox(height: 10),
                    _ExpiryFilterRow(
                      value: _expiryFilter,
                      onSelected: (v) => setState(() => _expiryFilter = v),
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
                  final d = doc.data();
                  final vm = PantryItemVm.fromDoc(
                    d,
                    tagNameById: _tagNameById,
                  );
                  return _PantryCard(vm: vm);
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
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Category',
          style: Theme.of(context)
              .textTheme
              .labelMedium
              ?.copyWith(color: Colors.grey[700], fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 6),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              ChoiceChip(
                label: const Text('All'),
                selected: selectedTagId == null,
                onSelected: (_) => onSelected(null),
              ),
              const SizedBox(width: 8),
              for (final id in tagIds)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(tagNameById[id] ?? 'Tag $id'),
                    selected: selectedTagId == id,
                    onSelected: (selected) {
                      if (selected) onSelected(id);
                    },
                    side: BorderSide(color: scheme.outlineVariant),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ExpiryFilterRow extends StatelessWidget {
  const _ExpiryFilterRow({
    required this.value,
    required this.onSelected,
  });

  final PantryExpiryFilter value;
  final ValueChanged<PantryExpiryFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final filters = PantryExpiryFilter.values;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Expires in',
          style: Theme.of(context)
              .textTheme
              .labelMedium
              ?.copyWith(color: Colors.grey[700], fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 6),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final f in filters)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(f.label),
                    selected: value == f,
                    onSelected: (selected) {
                      if (selected) onSelected(f);
                    },
                    side: BorderSide(color: scheme.outlineVariant),
                  ),
                ),
            ],
          ),
        ),
      ],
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

class _PantryCard extends StatelessWidget {
  const _PantryCard({required this.vm});

  final PantryItemVm vm;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final expiry = vm.expiry;
    final now = DateTime.now();
    final daysLeft = expiry == null
        ? null
        : DateTime(expiry.year, expiry.month, expiry.day)
            .difference(DateTime(now.year, now.month, now.day))
            .inDays;

    final (chipLabel, chipColor) = _expiryChip(context, daysLeft);
    final barColor = _expiryBarColor(daysLeft);
    final barValue = _expiryBarValue(daysLeft);

    return Card(
      clipBehavior: Clip.antiAlias,
      elevation: 1,
      child: InkWell(
        onTap: () {
          showModalBottomSheet<void>(
            context: context,
            showDragHandle: true,
            builder: (context) => _PantryItemSheet(vm: vm, daysLeft: daysLeft),
          );
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (vm.imageUrl != null && vm.imageUrl!.isNotEmpty)
                    Image.network(
                      vm.imageUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        color: scheme.surfaceContainerHighest,
                        child: const Icon(Icons.fastfood, size: 40),
                      ),
                    )
                  else
                    Container(
                      color: scheme.surfaceContainerHighest,
                      child: const Icon(Icons.fastfood, size: 40),
                    ),
                  Positioned(
                    left: 8,
                    top: 8,
                    child: chipLabel == null
                        ? const SizedBox.shrink()
                        : Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: chipColor,
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: Colors.black.withOpacity(0.08),
                              ),
                            ),
                            child: Text(
                              chipLabel,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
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
                    vm.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context)
                        .textTheme
                        .titleSmall
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 4),
                  if (vm.categoryLabel != null) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: scheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: Colors.black.withOpacity(0.06)),
                      ),
                      child: Text(
                        vm.categoryLabel!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: Colors.grey[800],
                            ),
                      ),
                    ),
                    const SizedBox(height: 6),
                  ],
                  if (vm.brand != null && vm.brand!.trim().isNotEmpty)
                    Text(
                      vm.brand!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: Colors.grey[700]),
                    )
                  else
                    Text(
                      'Sem marca',
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(
                            color: Colors.grey[600],
                            fontStyle: FontStyle.italic,
                          ),
                    ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.calendar_today,
                          size: 14, color: Colors.grey[700]),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          vm.expiryLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(color: Colors.grey[700]),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _ExpiryProgressBar(value: barValue, color: barColor),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  (String?, Color) _expiryChip(BuildContext context, int? daysLeft) {
    final scheme = Theme.of(context).colorScheme;
    if (daysLeft == null) {
      return (null, scheme.surfaceContainerHighest);
    }
    if (daysLeft < 0) {
      return ('Expirado', Colors.red.shade200);
    }
    if (daysLeft == 0) {
      return ('Hoje', Colors.orange.shade200);
    }
    if (daysLeft <= 3) {
      return ('$daysLeft dias', Colors.orange.shade200);
    }
    return ('$daysLeft dias', Colors.green.shade200);
  }

  Color _expiryBarColor(int? daysLeft) {
    if (daysLeft == null) return Colors.grey.shade400;
    if (daysLeft < 0) return Colors.red.shade400;
    if (daysLeft <= 2) return Colors.red.shade400;
    if (daysLeft <= 7) return Colors.amber.shade500;
    return Colors.green.shade500;
  }

  double _expiryBarValue(int? daysLeft) {
    if (daysLeft == null) return 0.0;
    if (daysLeft <= 0) return 0.0;
    const maxDays = 30;
    if (daysLeft >= maxDays) return 1.0;
    return daysLeft / maxDays;
  }
}

class _ExpiryProgressBar extends StatelessWidget {
  const _ExpiryProgressBar({required this.value, required this.color});

  final double value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final clamped = value.clamp(0.0, 1.0);
    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: SizedBox(
        height: 8,
        child: LinearProgressIndicator(
          value: clamped,
          backgroundColor: Colors.black.withOpacity(0.08),
          valueColor: AlwaysStoppedAnimation<Color>(color),
        ),
      ),
    );
  }
}

class _PantryItemSheet extends StatelessWidget {
  const _PantryItemSheet({required this.vm, required this.daysLeft});

  final PantryItemVm vm;
  final int? daysLeft;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final title = vm.name;
    final subtitle = (vm.brand != null && vm.brand!.trim().isNotEmpty)
        ? vm.brand!.trim()
        : 'Sem marca';

    final expiryText = vm.expiryLabel;
    final daysText = daysLeft == null
        ? null
        : (daysLeft! < 0)
            ? 'Expirado há ${-daysLeft!} dia(s)'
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
                    child: (vm.imageUrl != null && vm.imageUrl!.isNotEmpty)
                        ? Image.network(
                            vm.imageUrl!,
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
                        title,
                        style: theme.textTheme.titleLarge
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 2),
                      if (vm.categoryLabel != null) ...[
                        Text(
                          vm.categoryLabel!,
                          style: theme.textTheme.labelMedium
                              ?.copyWith(color: Colors.grey[700]),
                        ),
                        const SizedBox(height: 2),
                      ],
                      Text(subtitle, style: theme.textTheme.bodyMedium),
                      if (vm.amountLabel != null) ...[
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            const Icon(Icons.scale_outlined, size: 16),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                vm.amountLabel!,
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
                            child: Text(expiryText,
                                style: theme.textTheme.bodyMedium),
                          ),
                        ],
                      ),
                      if (daysText != null) ...[
                        const SizedBox(height: 6),
                        Text(
                          daysText,
                          style: theme.textTheme.bodySmall
                              ?.copyWith(color: Colors.grey[700]),
                        ),
                      ],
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

class PantryItemVm {
  PantryItemVm({
    required this.name,
    required this.brand,
    required this.expiryLabel,
    required this.expiry,
    required this.imageUrl,
    required this.tags,
    required this.amount,
    required this.units,
    required this.tagId,
    required this.categoryLabel,
  });

  final String name;
  final String? brand;
  final String expiryLabel;
  final DateTime? expiry;
  final String? imageUrl;
  final List<String> tags;
  final double? amount;
  final String? units;
  final int? tagId;
  final String? categoryLabel;

  String? get amountLabel {
    final a = amount;
    final u = units?.trim();
    if (a == null) return null;
    if (u == null || u.isEmpty) return null;
    return 'Quantidade: ${_formatAmount(a)} $u';
  }

  static PantryItemVm fromDoc(
    Map<String, dynamic> d, {
    required Map<int, String> tagNameById,
  }) {
    final nameEn = d['name_en'] as String?;
    final name = (d['name_pt'] as String?) ??
        (d['name'] as String?) ??
        (d['genericName'] as String?) ??
        (d['productName'] as String?) ??
        'Sem nome';
    final displayName =
        (nameEn != null && nameEn.trim().isNotEmpty && nameEn.trim() != name.trim())
            ? '$name ($nameEn)'
            : name;
    final brand = (d['brand'] as String?) ?? (d['brands'] as String?);
    final expiryRaw = d['expiryDate'] as String?;
    final expiry = _tryParseExpiry(expiryRaw);
    final expiryLabel = (expiryRaw != null && expiryRaw.trim().isNotEmpty)
        ? 'Validade: ${expiryRaw.trim()}'
        : 'Validade: não definida';
    final imageUrl = d['imageFrontUrl'] as String?;
    final amountRaw = d['amount'];
    final amount = (amountRaw is num) ? amountRaw.toDouble() : null;
    final units = d['units'] as String?;
    final rawTags = d['tags'];
    final List<String> tags;
    if (rawTags is List && rawTags.isNotEmpty) {
      tags = rawTags
          .map((e) => e.toString())
          .where((e) => e.trim().isNotEmpty)
          .toList();
    } else {
      tags = const <String>[];
    }

    final rawTagId = d['tag_id'];
    final tagId = (rawTagId is num) ? rawTagId.toInt() : int.tryParse('$rawTagId');
    final resolvedCategory = (tagId != null && tagId > 0)
        ? (tagNameById[tagId] ?? (tagId == 9 ? 'Other' : null))
        : null;

    return PantryItemVm(
      name: displayName,
      brand: brand,
      expiryLabel: expiryLabel,
      expiry: expiry,
      imageUrl: imageUrl,
      tags: tags,
      amount: amount,
      units: units,
      tagId: tagId,
      categoryLabel: resolvedCategory,
    );
  }
}

String _formatAmount(double v) {
  if (v.isNaN || v.isInfinite) return v.toString();
  final i = v.roundToDouble();
  if ((v - i).abs() < 1e-9) return i.toStringAsFixed(0);
  return v.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');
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