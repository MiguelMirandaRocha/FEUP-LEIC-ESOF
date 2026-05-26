import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:smart_byte/utils/food_expiry_date.dart';
import 'package:smart_byte/widgets/next_expiring_foods_home_card.dart';

void main() {
  group('selectSoonestExpiringWithKnownDate', () {
    test('orders by expiry and caps at 3', () async {
      final fs = FakeFirebaseFirestore();
      final col = fs.collection('users').doc('u').collection('foods');
      await col.add({'name_pt': 'Late', 'expiryDate': '01/12/2099'});
      await col.add({'name_pt': 'Early', 'expiryDate': '01/01/2026'});
      await col.add({'name_pt': 'Mid', 'expiryDate': '15/06/2026'});
      await col.add({'name_pt': 'Fourth', 'expiryDate': '20/06/2026'});
      await col.add({'name_pt': 'No date', 'expiryDate': ''});

      final snap = await col.get();
      final picked = selectSoonestExpiringWithKnownDate(snap.docs);
      expect(picked, hasLength(3));
      expect(picked.map((e) => e.name), ['Early', 'Mid', 'Fourth']);
    });
  });

  group('describePantryExpiryDaysLeftPt', () {
    test('matches pantry phrasing', () {
      expect(describePantryExpiryDaysLeftPt(-2), 'Expirado há 2 dia(s)');
      expect(describePantryExpiryDaysLeftPt(0), 'Expira hoje');
      expect(describePantryExpiryDaysLeftPt(3), 'Faltam 3 dia(s)');
    });
  });
}
