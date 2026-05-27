import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../models/ingredient_type.dart';
import '../services/ingredient_types_service.dart';
import '../models/ingredient.dart';
import '../services/user_foods_service.dart';
import '../widgets/ingredient_card.dart';
import '../widgets/create_custom_ingredient_dialog.dart' show kOtherTagId;
import '../widgets/catalog_center_dialog.dart';
import '../theme/app_theme.dart';
import '../utils/food_expiry_date.dart';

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

  /// Short hint under the sort option title (pantry catalog dialog).
  String? get sortDialogSubtitle => switch (this) {
        PantrySortMode.expiry => 'Primeiro a expirar',
        PantrySortMode.alphabetical => 'Nome A–Z',
        PantrySortMode.dateAdded => 'Mais recentes primeiro',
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
  IconData get icon => switch (this) {
        PantryExpiryFilter.all => Icons.filter_alt_off_outlined,
        PantryExpiryFilter.within24h => Icons.timer_outlined,
        PantryExpiryFilter.within48h => Icons.timer_outlined,
        PantryExpiryFilter.within72h => Icons.timer_outlined,
        PantryExpiryFilter.within7d => Icons.date_range_outlined,
        PantryExpiryFilter.within14d => Icons.date_range_outlined,
        PantryExpiryFilter.expired => Icons.warning_amber_outlined,
        PantryExpiryFilter.noExpiry => Icons.event_busy_outlined,
      };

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

/// How pantry items are grouped (same interaction pattern as [RecipeGroupMode] on recipes).
enum PantryGroupMode {
  none,
  category,
  validity,
}

extension PantryGroupModeExt on PantryGroupMode {
  String get label => switch (this) {
        PantryGroupMode.none => 'Sem agrupamento',
        PantryGroupMode.category => 'Por categoria',
        PantryGroupMode.validity => 'Por validade',
      };

  IconData get dialogIcon => switch (this) {
        PantryGroupMode.none => Icons.grid_view,
        PantryGroupMode.category => Icons.category_outlined,
        PantryGroupMode.validity => Icons.calendar_today_outlined,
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
  Map<String, IngredientType> _ingredientTypeById = const {};

  final TextEditingController _searchController = TextEditingController();
  bool _isSearching = false;
  PantryGroupMode _groupMode = PantryGroupMode.none;
  /// When [PantryGroupMode] is not [none]: `null` = browsing group cards; non-null = drilled into a bucket.
  /// Keys: `c:<tagId>` (int), `c:other`, or `e:<PantryExpiryFilter.name>` / `e:far` (expiry > 14 days).
  String? _openPantryGroupKey;

  bool _normalizing = false;
  DateTime? _lastNormalizeAttempt;

  @override
  void initState() {
    super.initState();
    if (widget.initialExpiryFilter != PantryExpiryFilter.all) {
      _groupMode = PantryGroupMode.validity;
      _openPantryGroupKey = 'e:${widget.initialExpiryFilter.name}';
    }
    _loadTagCatalog();
    _loadIngredientTypesIndex();
  }

  @override
  void didUpdateWidget(PantryTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    // When HomeScreen is replaced via pushAndRemoveUntil (e.g. notification tap),
    // AutomaticKeepAliveClientMixin may reuse this State object with a new widget
    // that carries a different initialExpiryFilter. Apply the new filter here so
    // the pantry drills into the right bucket without requiring a full rebuild.
    if (oldWidget.initialExpiryFilter != widget.initialExpiryFilter) {
      if (widget.initialExpiryFilter != PantryExpiryFilter.all) {
        setState(() {
          _groupMode = PantryGroupMode.validity;
          _openPantryGroupKey = 'e:${widget.initialExpiryFilter.name}';
        });
      } else {
        setState(() {
          _groupMode = PantryGroupMode.none;
          _openPantryGroupKey = null;
        });
      }
    }
  }

  void _performSearch(String query) {
    final q = query.trim();
    setState(() {
      _isSearching = q.isNotEmpty;
      if (q.isNotEmpty) _openPantryGroupKey = null;
    });
  }

  Future<void> _loadTagCatalog() async {
    try {
      final tags = await widget._ingredientTypesService.fetchIngredientTags();
      if (!mounted) return;
      setState(() {
        _tagNameById = {for (final t in tags) t.id: t.name};
      });
    } catch (_) {
      // Silent fallback: category will render as "Other" when unknown.
      if (!mounted) return;
      setState(() {
        _tagNameById = const {};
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

  Future<void> _showSortDialog(BuildContext context) async {
    final picked = await showDialog<PantrySortMode>(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => CatalogCenterDialog<PantrySortMode>(
        title: 'Ordenar',
        options: PantrySortMode.values,
        isSelected: (m) => m == _sortMode,
        icon: (m) => m.icon,
        label: (m) => m.label,
        subtitle: (m) => m.sortDialogSubtitle,
        optionKey: (m) => Key('pantrySortOption_${m.name}'),
      ),
    );
    if (picked == null || !mounted) return;
    setState(() => _sortMode = picked);
  }

  Future<void> _showPantryGroupDialog(BuildContext context) async {
    final picked = await showDialog<PantryGroupMode>(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => CatalogCenterDialog<PantryGroupMode>(
        title: 'Agrupar',
        options: PantryGroupMode.values,
        isSelected: (m) => m == _groupMode,
        icon: (m) => m.dialogIcon,
        label: (m) => m.label,
        subtitle: (_) => null,
        optionKey: (m) => Key('pantryGroupOption_${m.name}'),
      ),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _groupMode = picked;
      _openPantryGroupKey = null;
    });
  }

  int? _docTagId(Map<String, dynamic> d) {
    final raw = d['tag_id'];
    final tagId =
        (raw is num) ? raw.toInt() : int.tryParse(raw?.toString() ?? '');
    if (tagId == null || tagId <= 0) return null;
    return tagId;
  }

  int? _daysLeft(Map<String, dynamic> d) {
    final expiry = parseFoodExpiryDate(d['expiryDate'] as String?);
    if (expiry == null) return null;
    final now = DateTime.now();
    final todayOnly = DateTime(now.year, now.month, now.day);
    final expiryOnly = DateTime(expiry.year, expiry.month, expiry.day);
    return expiryOnly.difference(todayOnly).inDays;
  }

  bool _matchesExpiryFilter(Map<String, dynamic> d, PantryExpiryFilter filter) {
    final dl = _daysLeft(d);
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

  /// First matching validity bucket (same ordering as filter chips) plus `e:far` for dated items beyond 14d.
  String _validityGroupKeyForDoc(Map<String, dynamic> d) {
    const order = <PantryExpiryFilter>[
      PantryExpiryFilter.expired,
      PantryExpiryFilter.within24h,
      PantryExpiryFilter.within48h,
      PantryExpiryFilter.within72h,
      PantryExpiryFilter.within7d,
      PantryExpiryFilter.within14d,
    ];
    for (final f in order) {
      if (_matchesExpiryFilter(d, f)) return 'e:${f.name}';
    }
    if (_daysLeft(d) == null) return 'e:${PantryExpiryFilter.noExpiry.name}';
    return 'e:far';
  }

  String _categoryGroupKeyForDoc(Map<String, dynamic> d) {
    final id = _docTagId(d);
    if (id == null) return 'c:other';
    return 'c:$id';
  }

  String _titleForPantryGroupKey(String key) {
    if (key.startsWith('c:other')) return 'Sem categoria';
    if (key.startsWith('c:')) {
      final id = int.tryParse(key.substring(2));
      if (id != null) return _tagNameById[id] ?? 'Tag $id';
    }
    if (key.startsWith('e:far')) return '15+ dias';
    if (key.startsWith('e:')) {
      final name = key.substring(2);
      for (final f in PantryExpiryFilter.values) {
        if (f.name == name) return f.label;
      }
    }
    return key;
  }

  IconData _iconForPantryGroupKey(String key) {
    if (key.startsWith('c:')) return PantryGroupMode.category.dialogIcon;
    if (key.startsWith('e:far')) return Icons.event_outlined;
    if (key.startsWith('e:')) {
      final name = key.substring(2);
      for (final f in PantryExpiryFilter.values) {
        if (f.name == name) return f.icon;
      }
    }
    return PantryGroupMode.validity.dialogIcon;
  }

  List<QueryDocumentSnapshot<Map<String, dynamic>>> _searchOnlyDocs(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  ) {
    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) return List.of(docs);
    return docs
        .where((doc) => Ingredient.fromMap(doc.data()).name.toLowerCase().contains(query))
        .toList(growable: false);
  }

  List<QueryDocumentSnapshot<Map<String, dynamic>>> _docsForOpenGroup(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> searched,
    String openKey,
  ) {
    return searched.where((doc) {
      final d = doc.data();
      if (openKey.startsWith('c:')) {
        if (openKey == 'c:other') return _categoryGroupKeyForDoc(d) == 'c:other';
        final want = int.tryParse(openKey.substring(2));
        return _docTagId(d) == want;
      }
      if (openKey.startsWith('e:')) {
        return _validityGroupKeyForDoc(d) == openKey;
      }
      return false;
    }).toList(growable: false);
  }

  Map<String, List<QueryDocumentSnapshot<Map<String, dynamic>>>> _groupDocsByKey(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> searched,
    String Function(Map<String, dynamic> d) keyFn,
  ) {
    final map = <String, List<QueryDocumentSnapshot<Map<String, dynamic>>>>{};
    for (final doc in searched) {
      final k = keyFn(doc.data());
      map.putIfAbsent(k, () => []).add(doc);
    }
    return map;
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
          final ea = parseFoodExpiryDate(a.data()['expiryDate'] as String?);
          final eb = parseFoodExpiryDate(b.data()['expiryDate'] as String?);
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
    final expiry = parseFoodExpiryDate(d['expiryDate'] as String?);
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
      parseFoodExpiryDate(d['expiryDate'] as String?) != null;

  List<QueryDocumentSnapshot<Map<String, dynamic>>> _sortedWithNoExpiryLast(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  ) {
    if (_sortMode != PantrySortMode.expiry) return _sorted(docs);
    final copy = List.of(docs);
    copy.sort((a, b) {
      final da = a.data();
      final db = b.data();
      final ea = parseFoodExpiryDate(da['expiryDate'] as String?);
      final eb = parseFoodExpiryDate(db['expiryDate'] as String?);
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

      final expiry = parseFoodExpiryDate(d['expiryDate'] as String?);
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

        final expiry = parseFoodExpiryDate(d['expiryDate'] as String?);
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
        if (mounted) {
          setState(() {
            _groupMode = PantryGroupMode.none;
            _openPantryGroupKey = null;
          });
        }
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
        // Deep-link (e.g. notification) into an expiry bucket with an empty pantry
        // must still render the main shell (summary + list) — not the standalone
        // empty illustration, or integration/UI tests cannot see [pantryExpiryFilterSummary].
        final initialExpiryDeepLinkEmpty = rawAll.isEmpty &&
            widget.initialExpiryFilter != PantryExpiryFilter.all &&
            _groupMode == PantryGroupMode.validity &&
            _openPantryGroupKey ==
                'e:${widget.initialExpiryFilter.name}';
        if (rawAll.isEmpty && !initialExpiryDeepLinkEmpty) {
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
          final expiry = parseFoodExpiryDate(doc.data()['expiryDate'] as String?);
          if (expiry == null) return false;
          final expiryOnly = DateTime(expiry.year, expiry.month, expiry.day);
          final todayOnly = DateTime.now();
          return DateTime(todayOnly.year, todayOnly.month, todayOnly.day)
              .isAfter(expiryOnly);
        }).toList();

        final searched = _searchOnlyDocs(rawAll);
        final grouped = _groupMode != PantryGroupMode.none;
        final groupPicker = grouped && _openPantryGroupKey == null;
        final groupDrill = grouped && _openPantryGroupKey != null;

        List<QueryDocumentSnapshot<Map<String, dynamic>>> docs;
        if (!grouped) {
          docs = _sortedWithNoExpiryLast(searched);
        } else if (groupDrill) {
          docs = _sortedWithNoExpiryLast(
            _docsForOpenGroup(searched, _openPantryGroupKey!),
          );
        } else {
          docs = const [];
        }

        final headerItemCount = groupPicker ? searched.length : docs.length;

        // Bounce out of an empty bucket when the user picked that bucket from the
        // group grid — but keep the drill when we arrived via [initialExpiryFilter]
        // (e.g. notification tap) so the summary label stays visible even with 0 items.
        final drillFromInitialExpiry = widget.initialExpiryFilter !=
                PantryExpiryFilter.all &&
            _openPantryGroupKey ==
                'e:${widget.initialExpiryFilter.name}';
        if (groupDrill &&
            _openPantryGroupKey != null &&
            _docsForOpenGroup(searched, _openPantryGroupKey!).isEmpty &&
            !drillFromInitialExpiry) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) setState(() => _openPantryGroupKey = null);
          });
        }

        List<MapEntry<String, List<QueryDocumentSnapshot<Map<String, dynamic>>>>> orderedGroupEntries() {
          final map = _groupMode == PantryGroupMode.category
              ? _groupDocsByKey(searched, _categoryGroupKeyForDoc)
              : _groupDocsByKey(searched, _validityGroupKeyForDoc);
          final keys = map.keys.toList();
          if (_groupMode == PantryGroupMode.validity) {
            const order = <String>[
              'e:expired',
              'e:within24h',
              'e:within48h',
              'e:within72h',
              'e:within7d',
              'e:within14d',
              'e:noExpiry',
              'e:far',
            ];
            keys.sort((a, b) {
              final ia = order.indexOf(a);
              final ib = order.indexOf(b);
              if (ia >= 0 && ib >= 0) return ia.compareTo(ib);
              if (ia >= 0) return -1;
              if (ib >= 0) return 1;
              return a.compareTo(b);
            });
          } else {
            keys.sort((a, b) {
              if (a == 'c:other') return 1;
              if (b == 'c:other') return -1;
              return _titleForPantryGroupKey(a).toLowerCase().compareTo(
                    _titleForPantryGroupKey(b).toLowerCase(),
                  );
            });
          }
          return [for (final k in keys) MapEntry(k, map[k]!)];
        }

        final visibleGroupEntries = groupPicker
            ? orderedGroupEntries().where((e) => e.value.isNotEmpty).toList(growable: false)
            : const <MapEntry<String, List<QueryDocumentSnapshot<Map<String, dynamic>>>>>[];

        Widget ingredientTile(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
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
        }

        return CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: SearchBar(
                  controller: _searchController,
                  leading: const Icon(Icons.search),
                  hintText: 'Procurar ingrediente…',
                  onChanged: _performSearch,
                  onSubmitted: _performSearch,
                  trailing: [
                    if (_isSearching)
                      IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _isSearching = false);
                        },
                      ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Despensa',
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '$headerItemCount item${headerItemCount == 1 ? '' : 's'}',
                            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                          if (groupDrill &&
                              _openPantryGroupKey != null &&
                              _openPantryGroupKey!.startsWith('e:'))
                            Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Text(
                                _titleForPantryGroupKey(_openPantryGroupKey!),
                                key: const Key('pantryExpiryFilterSummary'),
                                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                                      color: Theme.of(context).colorScheme.primary,
                                      fontWeight: FontWeight.w600,
                                    ),
                              ),
                            ),
                          if (groupDrill &&
                              _openPantryGroupKey != null &&
                              _openPantryGroupKey!.startsWith('c:'))
                            Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Text(
                                _titleForPantryGroupKey(_openPantryGroupKey!),
                                key: const Key('pantryCategoryFilterSummary'),
                                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                                      color: Theme.of(context).colorScheme.primary,
                                      fontWeight: FontWeight.w600,
                                    ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    IconButton(
                      key: const Key('pantrySortButton'),
                      tooltip: 'Ordenar',
                      onPressed: () => _showSortDialog(context),
                      icon: Icon(
                        Icons.sort,
                        color: _sortMode == PantrySortMode.expiry
                            ? null
                            : Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    IconButton(
                      key: const Key('pantryGroupButton'),
                      tooltip: 'Agrupar',
                      onPressed: () => _showPantryGroupDialog(context),
                      icon: Icon(
                        Icons.dashboard_customize_outlined,
                        color: _groupMode == PantryGroupMode.none
                            ? null
                            : Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (_isSearching)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        child: Text(
                          'a pesquisar: "${_searchController.text.trim()}"',
                          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                                color: Theme.of(context).colorScheme.onSurfaceVariant,
                                fontWeight: FontWeight.w600,
                              ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            if (expiredDocs.isNotEmpty)
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                sliver: SliverToBoxAdapter(
                  child: _ExpiredBanner(
                    count: expiredDocs.length,
                    onView: () => setState(() {
                      _groupMode = PantryGroupMode.validity;
                      _openPantryGroupKey = 'e:${PantryExpiryFilter.expired.name}';
                    }),
                    onRemove: () => _deleteExpiredDocs(context, expiredDocs),
                  ),
                ),
              ),
            if (groupDrill && _openPantryGroupKey != null)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(4, 0, 16, 8),
                  child: Row(
                    children: [
                      IconButton(
                        tooltip: 'Voltar aos grupos',
                        onPressed: () => setState(() => _openPantryGroupKey = null),
                        icon: const Icon(Icons.arrow_back),
                      ),
                      Expanded(
                        child: Text(
                          _titleForPantryGroupKey(_openPantryGroupKey!),
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                      ),
                      Text(
                        '${docs.length}',
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ],
                  ),
                ),
              ),
            if (groupPicker)
              SliverPadding(
                padding: EdgeInsets.fromLTRB(16, 0, 16, 24 + MediaQuery.of(context).padding.bottom),
                sliver: SliverGrid(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: MediaQuery.sizeOf(context).width >= 900 ? 3 : 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio:
                        MediaQuery.sizeOf(context).width >= 900 ? 1.35 : 1.25,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final e = visibleGroupEntries[index];
                      final preview = _ingredientFromDoc(e.value.first.data());
                      final cardKey = e.key.replaceAll(':', '_');
                      return _PantryGroupCard(
                        key: Key('pantryGroupCard_$cardKey'),
                        title: _titleForPantryGroupKey(e.key),
                        itemCount: e.value.length,
                        groupIcon: _iconForPantryGroupKey(e.key),
                        previewName: preview.name,
                        onTap: () => setState(() => _openPantryGroupKey = e.key),
                      );
                    },
                    childCount: visibleGroupEntries.length,
                  ),
                ),
              )
            else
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
                  itemBuilder: (context, index) => ingredientTile(docs[index]),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _PantryGroupCard extends StatelessWidget {
  const _PantryGroupCard({
    super.key,
    required this.title,
    required this.itemCount,
    required this.groupIcon,
    required this.previewName,
    required this.onTap,
  });

  final String title;
  final int itemCount;
  final IconData groupIcon;
  final String previewName;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final countLabel =
        itemCount == 1 ? '1 item' : '$itemCount items';

    return Material(
      color: cs.surfaceContainerLow,
      elevation: 1,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(groupIcon, size: 22, color: cs.primary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      title,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            height: 1.15,
                          ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Icon(Icons.chevron_right, color: cs.onSurfaceVariant),
                ],
              ),
              const Spacer(),
              Text(
                countLabel,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: cs.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: 6),
              Text(
                previewName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: cs.onSurfaceVariant,
                    ),
              ),
            ],
          ),
        ),
      ),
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

    final daysText = describePantryExpiryDaysLeftPt(daysLeft);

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