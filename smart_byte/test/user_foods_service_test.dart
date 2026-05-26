import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'package:smart_byte/models/ingredient_type.dart';
import 'package:smart_byte/services/user_foods_service.dart';

import 'user_foods_service_test.mocks.dart';

@GenerateMocks([FirebaseAuth, User])
void main() {
  late FakeFirebaseFirestore fakeFirestore;
  late MockFirebaseAuth mockAuth;
  late MockUser mockUser;
  late UserFoodsService svc;

  const userId = 'test-uid';

  IngredientType _type({
    String id = '1',
    String namePt = 'Leite',
    String nameEn = 'Milk',
    int tagId = 1,
    String units = 'ml',
    int? suggestedShelfLifeDays,
    String? image,
  }) =>
      IngredientType(
        id: id,
        namePt: namePt,
        nameEn: nameEn,
        tagId: tagId,
        units: units,
        suggestedShelfLifeDays: suggestedShelfLifeDays,
        image: image,
      );

  CollectionReference foods() =>
      fakeFirestore.collection('users').doc(userId).collection('foods');

  setUp(() {
    fakeFirestore = FakeFirebaseFirestore();
    mockAuth = MockFirebaseAuth();
    mockUser = MockUser();
    when(mockUser.uid).thenReturn(userId);
    when(mockAuth.currentUser).thenReturn(mockUser);
    svc = UserFoodsService(firestore: fakeFirestore, auth: mockAuth);
  });

  // ── addIngredientTypeFood ───────────────────────────────────────────────────

  group('addIngredientTypeFood – quantity batching', () {
    test('creates one document for quantity = 1', () async {
      await svc.addIngredientTypeFood(
          type: _type(), expiryDate: '01/12/2099', source: 'manual');

      expect((await foods().get()).docs, hasLength(1));
    });

    test('creates multiple documents for quantity > 1', () async {
      await svc.addIngredientTypeFood(
          type: _type(), expiryDate: '01/12/2099', quantity: 3, source: 'manual');

      expect((await foods().get()).docs, hasLength(3));
    });

    test('quantity 0 is clamped to 1', () async {
      await svc.addIngredientTypeFood(
          type: _type(), expiryDate: '01/12/2099', quantity: 0, source: 'manual');

      expect((await foods().get()).docs, hasLength(1));
    });

    test('negative quantity is clamped to 1', () async {
      await svc.addIngredientTypeFood(
          type: _type(), expiryDate: '01/12/2099', quantity: -5, source: 'manual');

      expect((await foods().get()).docs, hasLength(1));
    });
  });

  group('addIngredientTypeFood – document fields', () {
    test('stores ingredient type fields correctly', () async {
      final type = _type(
          id: '42', namePt: 'Arroz', nameEn: 'Rice', tagId: 3, units: 'g');

      await svc.addIngredientTypeFood(
          type: type, expiryDate: '15/06/2025', source: 'scan');

      final data = (await foods().get()).docs.first.data() as Map<String, dynamic>;
      expect(data['ingredientTypeId'], '42');
      expect(data['name_pt'], 'Arroz');
      expect(data['name_en'], 'Rice');
      expect(data['tag_id'], 3);
      expect(data['units'], 'g');
      expect(data['expiryDate'], '15/06/2025');
      expect(data['source'], 'scan');
    });

    test('stores non-empty brand', () async {
      await svc.addIngredientTypeFood(
          type: _type(), expiryDate: '01/01/2099', brand: 'Mimosa', source: 'manual');

      final data = (await foods().get()).docs.first.data() as Map<String, dynamic>;
      expect(data['brand'], 'Mimosa');
    });

    test('omits blank brand (stores null)', () async {
      await svc.addIngredientTypeFood(
          type: _type(), expiryDate: '01/01/2099', brand: '  ', source: 'manual');

      final data = (await foods().get()).docs.first.data() as Map<String, dynamic>;
      expect(data['brand'], isNull);
    });

    test('includes suggestedShelfLifeDays when type has it', () async {
      await svc.addIngredientTypeFood(
          type: _type(suggestedShelfLifeDays: 14),
          expiryDate: '01/01/2099',
          source: 'manual');

      final data = (await foods().get()).docs.first.data() as Map<String, dynamic>;
      expect(data['suggestedShelfLifeDays'], 14);
    });

    test('omits suggestedShelfLifeDays when type has none', () async {
      await svc.addIngredientTypeFood(
          type: _type(), expiryDate: '01/01/2099', source: 'manual');

      final data = (await foods().get()).docs.first.data() as Map<String, dynamic>;
      expect(data.containsKey('suggestedShelfLifeDays'), isFalse);
    });

    test('stores imageFrontUrl from curated ingredient type image only', () async {
      await svc.addIngredientTypeFood(
        type: _type(image: 'https://cdn.example.com/milk.png'),
        expiryDate: '01/01/2099',
        source: 'scan',
      );

      final data = (await foods().get()).docs.first.data() as Map<String, dynamic>;
      expect(data['imageFrontUrl'], 'https://cdn.example.com/milk.png');
    });

    test('omits imageFrontUrl when type has no curated image', () async {
      await svc.addIngredientTypeFood(
        type: _type(),
        expiryDate: '01/01/2099',
        source: 'manual',
      );

      final data = (await foods().get()).docs.first.data() as Map<String, dynamic>;
      expect(data.containsKey('imageFrontUrl'), isFalse);
    });

    test('strips image fields from sourceProductData', () async {
      await svc.addIngredientTypeFood(
        type: _type(),
        expiryDate: '01/01/2099',
        source: 'scan',
        sourceProductData: {
          'product_name': 'X',
          'imageFrontUrl': 'https://off.example/pack.jpg',
          'images': {'1': {}},
        },
      );

      final data = (await foods().get()).docs.first.data() as Map<String, dynamic>;
      final meta = data['sourceProductData'] as Map<String, dynamic>?;
      expect(meta, isNotNull);
      expect(meta!['product_name'], 'X');
      expect(meta.containsKey('imageFrontUrl'), isFalse);
      expect(meta.containsKey('images'), isFalse);
    });
  });

  group('addIngredientTypeFood – expiry and tags', () {
    test('does not tag as Expired for a future date', () async {
      await svc.addIngredientTypeFood(
          type: _type(), expiryDate: '01/01/2099', source: 'manual');

      final data = (await foods().get()).docs.first.data() as Map<String, dynamic>;
      expect(data['tags'], isEmpty);
    });

    test('tags as Expired for a past date', () async {
      await svc.addIngredientTypeFood(
          type: _type(), expiryDate: '01/01/2000', source: 'scan');

      final data = (await foods().get()).docs.first.data() as Map<String, dynamic>;
      expect(data['tags'], contains('Expired'));
    });

    test('invalid date format does not mark as Expired', () async {
      await svc.addIngredientTypeFood(
          type: _type(), expiryDate: 'not-a-date', source: 'manual');

      final data = (await foods().get()).docs.first.data() as Map<String, dynamic>;
      expect(data['tags'], isEmpty);
    });

    test('date with only 2 parts is not parsed, so not Expired', () async {
      await svc.addIngredientTypeFood(
          type: _type(), expiryDate: '01/2000', source: 'manual');

      final data = (await foods().get()).docs.first.data() as Map<String, dynamic>;
      expect(data['tags'], isEmpty);
    });
  });

  // ── watchFoods ──────────────────────────────────────────────────────────────

  group('watchFoods', () {
    test('emits empty snapshot when pantry is empty', () async {
      final snap = await svc.watchFoods().first;
      expect(snap.docs, isEmpty);
    });

    test('emits snapshot containing added documents', () async {
      await svc.addIngredientTypeFood(
          type: _type(), expiryDate: '01/01/2099', source: 'manual');

      final snap = await svc.watchFoods().first;
      expect(snap.docs, hasLength(1));
    });
  });

  // ── deleteFood ──────────────────────────────────────────────────────────────

  group('deleteFood', () {
    test('removes the document from Firestore', () async {
      await svc.addIngredientTypeFood(
          type: _type(), expiryDate: '01/01/2099', source: 'manual');

      final id = (await foods().get()).docs.first.id;
      await svc.deleteFood(id);

      expect((await foods().get()).docs, isEmpty);
    });

    test('does not remove other documents', () async {
      await svc.addIngredientTypeFood(
          type: _type(id: '1', namePt: 'Leite'), expiryDate: '01/01/2099', source: 'manual');
      await svc.addIngredientTypeFood(
          type: _type(id: '2', namePt: 'Arroz'), expiryDate: '01/01/2099', source: 'manual');

      final docs = (await foods().get()).docs;
      await svc.deleteFood(docs.first.id);

      final remaining = (await foods().get()).docs;
      expect(remaining, hasLength(1));
      expect((remaining.first.data() as Map)['name_pt'], 'Arroz');
    });

    test('pantry is empty after deleting the only item', () async {
      await svc.addIngredientTypeFood(
          type: _type(), expiryDate: '01/01/2099', source: 'manual');

      final id = (await foods().get()).docs.first.id;
      await svc.deleteFood(id);

      final snap = await svc.watchFoods().first;
      expect(snap.docs, isEmpty);
    });

    test('deleting a non-existent id does not throw', () async {
      await expectLater(svc.deleteFood('non-existent-id'), completes);
    });

    test('stream reflects deletion in real time', () async {
      await svc.addIngredientTypeFood(
          type: _type(), expiryDate: '01/01/2099', source: 'manual');

      final id = (await foods().get()).docs.first.id;

      final snapsBefore = await svc.watchFoods().first;
      expect(snapsBefore.docs, hasLength(1));

      await svc.deleteFood(id);

      final snapsAfter = await svc.watchFoods().first;
      expect(snapsAfter.docs, isEmpty);
    });
  });

  // ── deleteFoods ─────────────────────────────────────────────────────────────

  group('deleteFoods', () {
    test('empty list is a no-op', () async {
      await svc.addIngredientTypeFood(
          type: _type(), expiryDate: '01/01/2099', source: 'manual');

      await svc.deleteFoods([]);

      expect((await foods().get()).docs, hasLength(1));
    });

    test('deletes a single item', () async {
      await svc.addIngredientTypeFood(
          type: _type(), expiryDate: '01/01/2099', source: 'manual');

      final id = (await foods().get()).docs.first.id;
      await svc.deleteFoods([id]);

      expect((await foods().get()).docs, isEmpty);
    });

    test('deletes multiple items in one batch', () async {
      await svc.addIngredientTypeFood(
          type: _type(), expiryDate: '01/01/2000', quantity: 3, source: 'manual');

      final ids = (await foods().get()).docs.map((d) => d.id).toList();
      await svc.deleteFoods(ids);

      expect((await foods().get()).docs, isEmpty);
    });

    test('deletes only the specified items, not others', () async {
      await svc.addIngredientTypeFood(
          type: _type(id: '1', namePt: 'Leite'), expiryDate: '01/01/2000', source: 'manual');
      await svc.addIngredientTypeFood(
          type: _type(id: '2', namePt: 'Arroz'), expiryDate: '01/01/2000', source: 'manual');
      await svc.addIngredientTypeFood(
          type: _type(id: '3', namePt: 'Frango'), expiryDate: '01/01/2099', source: 'manual');

      final allDocs = (await foods().get()).docs;
      final expiredIds = allDocs
          .where((d) => (d.data() as Map)['expiryDate'] == '01/01/2000')
          .map((d) => d.id)
          .toList();

      await svc.deleteFoods(expiredIds);

      final remaining = (await foods().get()).docs;
      expect(remaining, hasLength(1));
      expect((remaining.first.data() as Map)['name_pt'], 'Frango');
    });

    test('stream reflects batch deletion', () async {
      await svc.addIngredientTypeFood(
          type: _type(), expiryDate: '01/01/2000', quantity: 5, source: 'manual');

      final ids = (await foods().get()).docs.map((d) => d.id).toList();
      await svc.deleteFoods(ids);

      final snap = await svc.watchFoods().first;
      expect(snap.docs, isEmpty);
    });

    test('deleting with a mix of valid and non-existent ids does not throw', () async {
      await svc.addIngredientTypeFood(
          type: _type(), expiryDate: '01/01/2099', source: 'manual');

      final id = (await foods().get()).docs.first.id;
      await expectLater(svc.deleteFoods([id, 'ghost-id-1', 'ghost-id-2']), completes);
      expect((await foods().get()).docs, isEmpty);
    });
  });
}
