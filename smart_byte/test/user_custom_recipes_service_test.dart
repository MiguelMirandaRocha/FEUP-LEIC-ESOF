import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'package:smart_byte/services/user_custom_recipes_service.dart';

import 'user_custom_recipes_service_test.mocks.dart';

@GenerateMocks([FirebaseAuth, User])
void main() {
  late FakeFirebaseFirestore fakeFirestore;
  late MockFirebaseAuth mockAuth;
  late MockUser mockUser;

  const uid = 'test-uid';

  setUp(() {
    fakeFirestore = FakeFirebaseFirestore();
    mockAuth = MockFirebaseAuth();
    mockUser = MockUser();
    when(mockUser.uid).thenReturn(uid);
  });

  CollectionReference col() =>
      fakeFirestore.collection('users').doc(uid).collection('custom_recipes');

  // ── isSignedIn ───────────────────────────────────────────────────────────────

  group('isSignedIn', () {
    test('returns true when signed in', () {
      when(mockAuth.currentUser).thenReturn(mockUser);
      final svc = UserCustomRecipesService(firestore: fakeFirestore, auth: mockAuth);
      expect(svc.isSignedIn, isTrue);
    });

    test('returns false when signed out', () {
      when(mockAuth.currentUser).thenReturn(null);
      final svc = UserCustomRecipesService(firestore: fakeFirestore, auth: mockAuth);
      expect(svc.isSignedIn, isFalse);
    });
  });

  // ── watchMyCustomRecipes ────────────────────────────────────────────────────

  group('watchMyCustomRecipes', () {
    test('throws StateError when not signed in', () {
      when(mockAuth.currentUser).thenReturn(null);
      final svc = UserCustomRecipesService(firestore: fakeFirestore, auth: mockAuth);
      expect(svc.watchMyCustomRecipes, throwsStateError);
    });

    test('emits recipes sorted by title', () async {
      when(mockAuth.currentUser).thenReturn(mockUser);
      await col().add(_recipe('Sopa'));
      await col().add(_recipe('Arroz'));

      final svc = UserCustomRecipesService(firestore: fakeFirestore, auth: mockAuth);
      final list = await svc.watchMyCustomRecipes().first;

      expect(list.map((r) => r.title), ['Arroz', 'Sopa']);
    });

    test('emits empty list when no recipes exist', () async {
      when(mockAuth.currentUser).thenReturn(mockUser);
      final svc = UserCustomRecipesService(firestore: fakeFirestore, auth: mockAuth);
      final list = await svc.watchMyCustomRecipes().first;
      expect(list, isEmpty);
    });
  });

  // ── addCustomRecipe ─────────────────────────────────────────────────────────

  group('addCustomRecipe', () {
    test('throws StateError when not signed in', () async {
      when(mockAuth.currentUser).thenReturn(null);
      final svc = UserCustomRecipesService(firestore: fakeFirestore, auth: mockAuth);
      await expectLater(
        () => svc.addCustomRecipe(recipeJson: _recipe('Bolo')),
        throwsStateError,
      );
    });

    test('creates a document in the user custom_recipes collection', () async {
      when(mockAuth.currentUser).thenReturn(mockUser);
      final svc = UserCustomRecipesService(firestore: fakeFirestore, auth: mockAuth);

      await svc.addCustomRecipe(recipeJson: _recipe('Bolo'));

      final snap = await col().get();
      expect(snap.docs, hasLength(1));
    });

    test('document contains title, source=custom and ownerId', () async {
      when(mockAuth.currentUser).thenReturn(mockUser);
      final svc = UserCustomRecipesService(firestore: fakeFirestore, auth: mockAuth);

      await svc.addCustomRecipe(recipeJson: _recipe('Bolo'));

      final data = (await col().get()).docs.first.data() as Map<String, dynamic>;
      expect(data['title'], 'Bolo');
      expect(data['source'], 'custom');
      expect(data['ownerId'], uid);
    });
  });

  // ── updateCustomRecipe ──────────────────────────────────────────────────────

  group('updateCustomRecipe', () {
    test('throws StateError when not signed in', () async {
      when(mockAuth.currentUser).thenReturn(null);
      final svc = UserCustomRecipesService(firestore: fakeFirestore, auth: mockAuth);
      await expectLater(
        () => svc.updateCustomRecipe(recipeId: 'r1', patch: {'title': 'X'}),
        throwsStateError,
      );
    });

    test('updates the specified field in the document', () async {
      when(mockAuth.currentUser).thenReturn(mockUser);
      final ref = await col().add(_recipe('Old Title'));
      final svc = UserCustomRecipesService(firestore: fakeFirestore, auth: mockAuth);

      await svc.updateCustomRecipe(recipeId: ref.id, patch: {'title': 'New Title'});

      final data = (await col().doc(ref.id).get()).data() as Map<String, dynamic>;
      expect(data['title'], 'New Title');
    });
  });

  // ── deleteCustomRecipe ──────────────────────────────────────────────────────

  group('deleteCustomRecipe', () {
    test('throws StateError when not signed in', () async {
      when(mockAuth.currentUser).thenReturn(null);
      final svc = UserCustomRecipesService(firestore: fakeFirestore, auth: mockAuth);
      await expectLater(
        () => svc.deleteCustomRecipe('r1'),
        throwsStateError,
      );
    });

    test('removes the document from Firestore', () async {
      when(mockAuth.currentUser).thenReturn(mockUser);
      final ref = await col().add(_recipe('Bolo'));
      final svc = UserCustomRecipesService(firestore: fakeFirestore, auth: mockAuth);

      await svc.deleteCustomRecipe(ref.id);

      expect((await col().doc(ref.id).get()).exists, isFalse);
    });

    test('other documents are not affected by delete', () async {
      when(mockAuth.currentUser).thenReturn(mockUser);
      final ref1 = await col().add(_recipe('Bolo'));
      final ref2 = await col().add(_recipe('Sopa'));
      final svc = UserCustomRecipesService(firestore: fakeFirestore, auth: mockAuth);

      await svc.deleteCustomRecipe(ref1.id);

      expect((await col().doc(ref2.id).get()).exists, isTrue);
    });
  });
}

Map<String, dynamic> _recipe(String title) => {
      'title': title,
      'description': '',
      'difficulty': 'medio',
      'estimatedTime': '20 min',
      'portions': 2,
      'ingredients': [],
      'steps': [],
    };
