import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../services/user_foods_service.dart';

class PantryTab extends StatelessWidget {
  PantryTab({super.key, UserFoodsService? userFoodsService})
      : _userFoodsService = userFoodsService ?? UserFoodsService();

  final UserFoodsService _userFoodsService;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: _userFoodsService.watchFoods(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: Text('Erro: ${snapshot.error}'));
        }
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final docs = snapshot.data?.docs ?? const [];
        if (docs.isEmpty) {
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
                  final vm = PantryItemVm.fromDoc(d);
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
    // Rules requested:
    // - green: still far from expiring
    // - yellow: expires within a week
    // - red: expires in 2 days (or less)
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
                      Text(subtitle, style: theme.textTheme.bodyMedium),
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
            if (vm.tags.isNotEmpty) ...[
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: vm.tags
                    .take(10)
                    .map((t) => Chip(
                          visualDensity: VisualDensity.compact,
                          label: Text(t, overflow: TextOverflow.ellipsis),
                        ))
                    .toList(),
              ),
            ],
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
  });

  final String name;
  final String? brand;
  final String expiryLabel;
  final DateTime? expiry;
  final String? imageUrl;
  final List<String> tags;

  static PantryItemVm fromDoc(Map<String, dynamic> d) {
    final name = (d['name'] as String?) ??
        (d['genericName'] as String?) ??
        (d['productName'] as String?) ??
        'Sem nome';
    final brand = (d['brand'] as String?) ?? (d['brands'] as String?);
    final expiryRaw = d['expiryDate'] as String?;
    final expiry = _tryParseExpiry(expiryRaw);
    final expiryLabel = (expiryRaw != null && expiryRaw.trim().isNotEmpty)
        ? 'Validade: ${expiryRaw.trim()}'
        : 'Validade: não definida';
    final imageUrl = d['imageFrontUrl'] as String?;
    final tags = (d['tags'] as List?)
            ?.map((e) => e.toString())
            .where((e) => e.trim().isNotEmpty)
            .toList() ??
        const <String>[];
    return PantryItemVm(
      name: name,
      brand: brand,
      expiryLabel: expiryLabel,
      expiry: expiry,
      imageUrl: imageUrl,
      tags: tags,
    );
  }
}

DateTime? _tryParseExpiry(String? raw) {
  if (raw == null) return null;
  final s = raw.trim();
  if (s.isEmpty) return null;

  // Most of the app uses dd/MM/yyyy
  final parts = s.split('/');
  if (parts.length == 3) {
    final d = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    final y = int.tryParse(parts[2]);
    if (d != null && m != null && y != null) {
      return DateTime(y, m, d);
    }
  }

  // Fallback to DateTime.parse for ISO-like formats.
  return DateTime.tryParse(s);
}
