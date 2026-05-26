import 'package:flutter_test/flutter_test.dart';
import 'package:smart_byte/utils/pantry_status_label.dart';

void main() {
  group('isExpiringSoon', () {
    test('true for 0 to 3 days', () {
      expect(isExpiringSoon(0), isTrue);
      expect(isExpiringSoon(3), isTrue);
    });

    test('false for 4+ days and null', () {
      expect(isExpiringSoon(4), isFalse);
      expect(isExpiringSoon(null), isFalse);
    });
  });

  group('pantryStatusLabel', () {
    test('missing ingredient', () {
      expect(
        pantryStatusLabel(inPantry: false, daysLeft: null),
        'Em falta',
      );
    });

    test('in pantry without expiry', () {
      expect(
        pantryStatusLabel(inPantry: true, daysLeft: null),
        'Na despensa',
      );
    });

    test('expires today and tomorrow', () {
      expect(pantryStatusLabel(inPantry: true, daysLeft: 0), 'Expira hoje');
      expect(pantryStatusLabel(inPantry: true, daysLeft: 1), 'Expira amanhã');
    });

    test('urgent and normal windows', () {
      expect(pantryStatusLabel(inPantry: true, daysLeft: 3), 'Expira em 3 dias');
      expect(pantryStatusLabel(inPantry: true, daysLeft: 10), 'Faltam 10 dias');
    });
  });
}
