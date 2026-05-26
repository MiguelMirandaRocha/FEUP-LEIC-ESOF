import 'package:flutter/material.dart';

/// Centered catalog-style picker: title + scrollable list of [ListTile] rows.
///
/// Used by recipe catalog (sort/group) and pantry (sort) for consistent UX.
class CatalogCenterDialog<T> extends StatelessWidget {
  const CatalogCenterDialog({
    super.key,
    required this.title,
    required this.options,
    required this.isSelected,
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.optionKey,
  });

  final String title;
  final List<T> options;
  final bool Function(T) isSelected;
  final IconData Function(T) icon;
  final String Function(T) label;
  final String? Function(T) subtitle;
  final Key Function(T) optionKey;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360, maxHeight: 520),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 12),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: options.length,
                  separatorBuilder: (context, index) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final option = options[index];
                    final selected = isSelected(option);
                    final hint = subtitle(option);
                    return ListTile(
                      key: optionKey(option),
                      leading: Icon(icon(option)),
                      title: Text(label(option)),
                      subtitle: hint == null
                          ? null
                          : Text(
                              hint,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(color: cs.onSurfaceVariant),
                            ),
                      trailing: selected
                          ? Icon(Icons.check, color: cs.primary)
                          : null,
                      onTap: () => Navigator.of(context).pop(option),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
