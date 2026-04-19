import 'package:flutter/material.dart';

/// Bottom sheet with quick expiry macros and optional product-based suggestion.
class ExpiryPickerSheet extends StatelessWidget {
  const ExpiryPickerSheet({
    super.key,
    required this.now,
    required this.suggestedDays,
    required this.formatExpiry,
  });

  final DateTime now;
  final int? suggestedDays;
  final String Function(DateTime) formatExpiry;

  static const List<({String label, int days, IconData icon})> macros = [
    (label: '1 semana', days: 7, icon: Icons.today),
    (label: '2 semanas', days: 14, icon: Icons.date_range),
    (label: '1 mês', days: 30, icon: Icons.calendar_month),
    (label: '3 meses', days: 90, icon: Icons.event),
    (label: '6 meses', days: 180, icon: Icons.calendar_today),
  ];

  Future<void> _openCalendar(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: suggestedDays != null ? now.add(Duration(days: suggestedDays!)) : now.add(const Duration(days: 7)),
      firstDate: DateTime(now.year - 10), // Permite seleccionar fechas pasadas
      lastDate: now.add(const Duration(days: 365 * 10)),
      helpText: 'Data de validade',
    );

    if (picked != null && context.mounted) {
      final nowOnlyDate = DateTime(now.year, now.month, now.day);
      final pickedOnlyDate = DateTime(picked.year, picked.month, picked.day);

      if (pickedOnlyDate.isBefore(nowOnlyDate)) {
        // Show warning dialog for expired date
        final bool? confirm = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Produto Expirado'),
            content: const Text('A data selecionada já passou. Tens a certeza que queres continuar?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancelar'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Confirmar'),
              ),
            ],
          ),
        );
        if (confirm != true) return;
      }
      if (context.mounted) Navigator.of(context).pop(picked);
    }
  }

  static String daysToLabel(int days) {
    if (days == 7) return '1 semana';
    if (days == 14) return '2 semanas';
    if (days == 21) return '3 semanas';
    if (days == 30 || days == 45) return '1 mês';
    if (days == 60) return '2 meses';
    if (days == 90) return '3 meses';
    if (days == 180) return '6 meses';
    if (days >= 365) return '1 ano';
    return '$days dias';
  }

  @override
  Widget build(BuildContext context) {
    final suggestedDate = suggestedDays != null ? now.add(Duration(days: suggestedDays!)) : null;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Data de validade',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            if (suggestedDate != null) ...[
              Text(
                'Sugerido para este produto:',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey),
              ),
              const SizedBox(height: 6),
              Material(
                color: Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(12),
                child: InkWell(
                  onTap: () => Navigator.of(context).pop(suggestedDate),
                  borderRadius: BorderRadius.circular(12),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    child: Row(
                      children: [
                        Icon(Icons.auto_awesome, color: Theme.of(context).colorScheme.primary),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Daqui ${daysToLabel(suggestedDays!)}',
                                style: const TextStyle(fontWeight: FontWeight.w600),
                              ),
                              Text(formatExpiry(suggestedDate), style: Theme.of(context).textTheme.bodySmall),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
            Text(
              'Ou escolhe um prazo:',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final m in macros)
                  FilterChip(
                    avatar: Icon(m.icon, size: 20, color: Theme.of(context).colorScheme.primary),
                    label: Text(m.label),
                    onSelected: (_) => Navigator.of(context).pop(now.add(Duration(days: m.days))),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: () => _openCalendar(context),
              icon: const Icon(Icons.edit_calendar),
              label: const Text('Escolher outra data'),
            ),
          ],
        ),
      ),
    );
  }
}
