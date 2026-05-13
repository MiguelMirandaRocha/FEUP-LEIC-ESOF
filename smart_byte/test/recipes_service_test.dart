import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'package:smart_byte/models/recipe.dart';
import 'package:smart_byte/services/recipes_service.dart';

import 'recipes_service_test.mocks.dart';

@GenerateMocks([FirebaseAuth, User])
void main() {
  late FakeFirebaseFirestore fakeFirestore;
  late MockFirebaseAuth mockAuth;
  late MockUser mockUser;

  setUp(() {
    fakeFirestore = FakeFirebaseFirestore();
    mockAuth = MockFirebaseAuth();
    mockUser = MockUser();
    when(mockUser.uid).thenReturn('user-1');
  });

  Future<void> addGlobal(String id, String title) => fakeFirestore
      .collection('recipes')
      .doc(id)
      .set(_recipeData(title));

  Future<void> addCustom(String uid, String id, String title) => fakeFirestore
      .collection('users')
      .doc(uid)
      .collection('custom_recipes')
      .doc(id)
      .set(_recipeData(title, source: 'custom'));

  // ── watchRecipes ────────────────────────────────────────────────────────────

  group('watchRecipes – no userId', () {
    test('emits global recipes sorted by title', () async {
      await addGlobal('r1', 'Sopa');
      await addGlobal('r2', 'Arroz');

      final svc = RecipesService(firestore: fakeFirestore, auth: mockAuth);
      final list = await svc.watchRecipes().first;

      expect(list.map((r) => r.title), ['Arroz', 'Sopa']);
    });

    test('emits empty list when no global recipes exist', () async {
      final svc = RecipesService(firestore: fakeFirestore, auth: mockAuth);
      final list = await svc.watchRecipes().first;
      expect(list, isEmpty);
    });

    test('empty-string userId is treated as no userId', () async {
      await addGlobal('r1', 'Sopa');
      await addCustom('user-1', 'c1', 'Bolo');

      final svc = RecipesService(firestore: fakeFirestore, auth: mockAuth);
      final list = await svc.watchRecipes(userId: '').first;

      expect(list.map((r) => r.title), ['Sopa']);
    });

    test('sorting is case-insensitive', () async {
      await addGlobal('r1', 'zebra cake');
      await addGlobal('r2', 'Apple pie');
      await addGlobal('r3', 'Mango sorbet');

      final svc = RecipesService(firestore: fakeFirestore, auth: mockAuth);
      final list = await svc.watchRecipes().first;

      expect(list.map((r) => r.title), ['Apple pie', 'Mango sorbet', 'zebra cake']);
    });
  });

  group('watchRecipes – with userId', () {
    test('eventually emits both global and custom recipes merged and sorted', () async {
      await addGlobal('r1', 'Massa');
      await addCustom('user-1', 'c1', 'Bolo');

      final svc = RecipesService(firestore: fakeFirestore, auth: mockAuth);

      await expectLater(
        svc.watchRecipes(userId: 'user-1'),
        emitsThrough(predicate<List<Recipe>>(
          (list) =>
              list.map((r) => r.title).contains('Massa') &&
              list.map((r) => r.title).contains('Bolo'),
        )),
      );
    });

    test('merged result is sorted alphabetically', () async {
      await addGlobal('r1', 'Sopa');
      await addCustom('user-1', 'c1', 'Arroz');

      final svc = RecipesService(firestore: fakeFirestore, auth: mockAuth);

      await expectLater(
        svc.watchRecipes(userId: 'user-1'),
        emitsThrough(predicate<List<Recipe>>(
          (list) =>
              list.length == 2 &&
              list[0].title == 'Arroz' &&
              list[1].title == 'Sopa',
        )),
      );
    });
  });

  // ── fetchRecipes ────────────────────────────────────────────────────────────

  group('fetchRecipes', () {
    test('returns sorted list of global recipes', () async {
      await addGlobal('r1', 'Sopa');
      await addGlobal('r2', 'Arroz');

      final svc = RecipesService(firestore: fakeFirestore, auth: mockAuth);
      final list = await svc.fetchRecipes();

      expect(list.map((r) => r.title), ['Arroz', 'Sopa']);
    });

    test('returns empty list when collection is empty', () async {
      final svc = RecipesService(firestore: fakeFirestore, auth: mockAuth);
      expect(await svc.fetchRecipes(), isEmpty);
    });
  });

  // ── isSignedIn ───────────────────────────────────────────────────────────────

  group('isSignedIn', () {
    test('returns true when a user is signed in', () {
      when(mockAuth.currentUser).thenReturn(mockUser);
      final svc = RecipesService(firestore: fakeFirestore, auth: mockAuth);
      expect(svc.isSignedIn, isTrue);
    });

    test('returns false when no user is signed in', () {
      when(mockAuth.currentUser).thenReturn(null);
      final svc = RecipesService(firestore: fakeFirestore, auth: mockAuth);
      expect(svc.isSignedIn, isFalse);
    });
  });
}

Map<String, dynamic> _recipeData(String title, {String source = 'global'}) => {
      'title': title,
      'description': '',
      'difficulty': 'medio',
      'estimatedTime': '10 min',
      'portions': 2,
      'ingredients': [],
      'steps': [],
      'source': source,
    };
