import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'package:smart_byte/models/ingredient_type.dart';
import 'package:smart_byte/services/user_custom_ingredient_types_service.dart';

import 'user_custom_ingredient_types_service_test.mocks.dart';

@GenerateMocks([FirebaseAuth, User])
void main() {
  late FakeFirebaseFirestore fakeFirestore;
  late MockFirebaseAuth mockAuth;
  late MockUser mockUser;

  const uid = 'test-uid';

  IngredientType _type(String id, String namePt, String nameEn) => IngredientType(
        id: id,
        namePt: namePt,
        nameEn: nameEn,
        tagId: 1,
        units: 'g',
      );

  setUp(() {
    fakeFirestore = FakeFirebaseFirestore();
    mockAuth = MockFirebaseAuth();
    mockUser = MockUser();
    when(mockUser.uid).thenReturn(uid);
    when(mockUser.getIdToken(any)).thenAnswer((_) async => 'token');
  });

  CollectionReference col() =>
      fakeFirestore.collection('users').doc(uid).collection('custom_ingredient_types');

  group('addCustomIngredientType', () {
    test('throws StateError when not signed in', () async {
      when(mockAuth.currentUser).thenReturn(null);
      final svc = UserCustomIngredientTypesService(
          firestore: fakeFirestore, auth: mockAuth);

      await expectLater(
        () => svc.addCustomIngredientType(
          fullCatalog: [],
          namePt: 'Tofu',
          nameEn: 'Tofu',
          tagId: 9,
          units: 'g',
        ),
        throwsStateError,
      );
    });

    test('throws StateError on PT name conflict with catalog', () async {
      when(mockAuth.currentUser).thenReturn(mockUser);
      final catalog = [_type('1', 'Leite', 'Milk')];
      final svc = UserCustomIngredientTypesService(
          firestore: fakeFirestore, auth: mockAuth);

      await expectLater(
        () => svc.addCustomIngredientType(
          fullCatalog: catalog,
          namePt: 'leite',
          nameEn: 'Something',
          tagId: 9,
          units: 'g',
        ),
        throwsStateError,
      );
    });

    test('throws StateError on EN name conflict with catalog', () async {
      when(mockAuth.currentUser).thenReturn(mockUser);
      final catalog = [_type('1', 'Leite', 'Milk')];
      final svc = UserCustomIngredientTypesService(
          firestore: fakeFirestore, auth: mockAuth);

      await expectLater(
        () => svc.addCustomIngredientType(
          fullCatalog: catalog,
          namePt: 'NewPt',
          nameEn: 'MILK',
          tagId: 9,
          units: 'g',
        ),
        throwsStateError,
      );
    });

    test('throws StateError when both names are empty', () async {
      when(mockAuth.currentUser).thenReturn(mockUser);
      final svc = UserCustomIngredientTypesService(
          firestore: fakeFirestore, auth: mockAuth);

      await expectLater(
        () => svc.addCustomIngredientType(
          fullCatalog: [],
          namePt: '',
          nameEn: '',
          tagId: 9,
          units: 'g',
        ),
        throwsStateError,
      );
    });

    test('throws StateError when units are blank', () async {
      when(mockAuth.currentUser).thenReturn(mockUser);
      final svc = UserCustomIngredientTypesService(
          firestore: fakeFirestore, auth: mockAuth);

      await expectLater(
        () => svc.addCustomIngredientType(
          fullCatalog: [],
          namePt: 'Tofu',
          nameEn: 'Tofu',
          tagId: 9,
          units: '   ',
        ),
        throwsStateError,
      );
    });

    test('creates a document with correct core fields', () async {
      when(mockAuth.currentUser).thenReturn(mockUser);
      final svc = UserCustomIngredientTypesService(
          firestore: fakeFirestore, auth: mockAuth);

      await svc.addCustomIngredientType(
        fullCatalog: [],
        namePt: 'Tofu',
        nameEn: 'Tofu',
        tagId: 9,
        units: 'g',
      );

      final snap = await col().get();
      expect(snap.docs, hasLength(1));
      final data = snap.docs.first.data() as Map<String, dynamic>;
      expect(data['name_pt'], 'Tofu');
      expect(data['name_en'], 'Tofu');
      expect(data['tag_id'], 9);
      expect(data['units'], 'g');
      expect(data['source'], 'custom');
    });

    test('includes suggestedShelfLifeDays when provided', () async {
      when(mockAuth.currentUser).thenReturn(mockUser);
      final svc = UserCustomIngredientTypesService(
          firestore: fakeFirestore, auth: mockAuth);

      await svc.addCustomIngredientType(
        fullCatalog: [],
        namePt: 'Tofu',
        nameEn: 'Tofu',
        tagId: 9,
        units: 'g',
        suggestedShelfLifeDays: 7,
      );

      final data =
          (await col().get()).docs.first.data() as Map<String, dynamic>;
      expect(data['suggestedShelfLifeDays'], 7);
    });

    test('omits suggestedShelfLifeDays when not provided', () async {
      when(mockAuth.currentUser).thenReturn(mockUser);
      final svc = UserCustomIngredientTypesService(
          firestore: fakeFirestore, auth: mockAuth);

      await svc.addCustomIngredientType(
        fullCatalog: [],
        namePt: 'Tofu',
        nameEn: 'Tofu',
        tagId: 9,
        units: 'g',
      );

      final data =
          (await col().get()).docs.first.data() as Map<String, dynamic>;
      expect(data.containsKey('suggestedShelfLifeDays'), isFalse);
    });

    test('includes imageUrl when provided', () async {
      when(mockAuth.currentUser).thenReturn(mockUser);
      final svc = UserCustomIngredientTypesService(
          firestore: fakeFirestore, auth: mockAuth);

      await svc.addCustomIngredientType(
        fullCatalog: [],
        namePt: 'Tofu',
        nameEn: 'Tofu',
        tagId: 9,
        units: 'g',
        imageUrl: 'https://example.com/tofu.png',
      );

      final data =
          (await col().get()).docs.first.data() as Map<String, dynamic>;
      expect(data['image'], 'https://example.com/tofu.png');
    });

    test('omits image when imageUrl is blank', () async {
      when(mockAuth.currentUser).thenReturn(mockUser);
      final svc = UserCustomIngredientTypesService(
          firestore: fakeFirestore, auth: mockAuth);

      await svc.addCustomIngredientType(
        fullCatalog: [],
        namePt: 'Tofu',
        nameEn: 'Tofu',
        tagId: 9,
        units: 'g',
        imageUrl: '   ',
      );

      final data =
          (await col().get()).docs.first.data() as Map<String, dynamic>;
      expect(data.containsKey('image'), isFalse);
    });
  });
}
