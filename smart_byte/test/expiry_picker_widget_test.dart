import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class SimpleExpiryPicker extends StatelessWidget {
  final Function(DateTime) onSelected;
  const SimpleExpiryPicker({super.key, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ListTile(
          title: const Text('1 Semana'),
          onTap: () {
            final now = DateTime.now();
            final targetDate = DateTime(now.year, now.month, now.day + 7);
            onSelected(targetDate);
          },
        ),
      ],
    );
  }
}

void main() {
  testWidgets('Deve retornar a data correta ao clicar em 1 Semana', (WidgetTester tester) async {
    DateTime? selectedDate;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () async {
                selectedDate = await showModalBottomSheet<DateTime>(
                  context: context,
                  builder: (context) => SimpleExpiryPicker(
                    onSelected: (date) => Navigator.pop(context, date),
                  ),
                );
              },
              child: const Text('Abrir'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Abrir'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('1 Semana'));
    await tester.pumpAndSettle();

    expect(selectedDate, isNotNull);

    
    final now = DateTime.now();
    final expectedDate = DateTime(now.year, now.month, now.day + 7);

    
    expect(selectedDate!.year, expectedDate.year);
    expect(selectedDate!.month, expectedDate.month);
    expect(selectedDate!.day, expectedDate.day);
  });
}