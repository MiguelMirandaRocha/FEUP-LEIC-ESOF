// Run: flutter test test/user_ratings_service_test.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'package:smart_byte/services/user_ratings_service.dart';

import 'user_ratings_service_test.mocks.dart';

@GenerateMocks([FirebaseAuth, User])
void main() {
  late FakeFirebaseFirestore fakeFirestore;
  late MockFirebaseAuth mockAuth;
  late MockUser mockUser;
  const uid = 'test-uid';
  const recipeId = 'recipe-1';
  const idSource = 'global';

  setUp(() {
    fakeFirestore = FakeFirebaseFirestore();
    mockAuth = MockFirebaseAuth();
    mockUser = MockUser();
    when(mockUser.uid).thenReturn(uid);
  });

  CollectionReference col() =>
      fakeFirestore.collection('users').doc(uid).collection('ratings');

  UserRatingsService svc({bool signedIn = true}) {
    when(mockAuth.currentUser).thenReturn(signedIn ? mockUser : null);
    return UserRatingsService(firestore: fakeFirestore, auth: mockAuth);
  }

  // ── isSignedIn ──────────────────────────────────────────────────────────────

  group('isSignedIn', () {
    test('returns true when signed in', () {
      expect(svc().isSignedIn, isTrue);
    });

    test('returns false when signed out', () {
      expect(svc(signedIn: false).isSignedIn, isFalse);
    });
  });

  // ── setRating ───────────────────────────────────────────────────────────────

  group('setRating', () {
    test('throws StateError when not signed in', () async {
      await expectLater(
        () => svc(signedIn: false).setRating(
          recipeId: recipeId,
          idSource: idSource,
          rating: 3,
        ),
        throwsStateError,
      );
    });

    test('throws ArgumentError for rating 0', () async {
      await expectLater(
        () => svc().setRating(
          recipeId: recipeId,
          idSource: idSource,
          rating: 0,
        ),
        throwsArgumentError,
      );
    });

    test('throws ArgumentError for rating 6', () async {
      await expectLater(
        () => svc().setRating(
          recipeId: recipeId,
          idSource: idSource,
          rating: 6,
        ),
        throwsArgumentError,
      );
    });

    test('accepts boundary rating of 1', () async {
      await svc().setRating(
        recipeId: recipeId,
        idSource: idSource,
        rating: 1,
      );
      final data =
          (await col().doc('global_$recipeId').get()).data() as Map<String, dynamic>;
      expect(data['rating'], 1);
    });

    test('accepts boundary rating of 5', () async {
      await svc().setRating(
        recipeId: recipeId,
        idSource: idSource,
        rating: 5,
      );
      final data =
          (await col().doc('global_$recipeId').get()).data() as Map<String, dynamic>;
      expect(data['rating'], 5);
    });

    test('writes document with correct recipeId, idSource and rating fields', () async {
      await svc().setRating(
        recipeId: recipeId,
        idSource: idSource,
        rating: 4,
      );

      final data =
          (await col().doc('global_$recipeId').get()).data() as Map<String, dynamic>;
      expect(data['recipeId'], recipeId);
      expect(data['idSource'], idSource);
      expect(data['rating'], 4);
    });

    test('overwrites an existing rating', () async {
      final s = svc();
      await s.setRating(recipeId: recipeId, idSource: idSource, rating: 2);
      await s.setRating(recipeId: recipeId, idSource: idSource, rating: 5);

      final data =
          (await col().doc('global_$recipeId').get()).data() as Map<String, dynamic>;
      expect(data['rating'], 5);
    });

    test('global and custom idSources use distinct document IDs', () async {
      final s = svc();
      await s.setRating(recipeId: recipeId, idSource: 'global', rating: 3);
      await s.setRating(recipeId: recipeId, idSource: 'custom', rating: 5);

      final globalData =
          (await col().doc('global_$recipeId').get()).data() as Map<String, dynamic>;
      final customData =
          (await col().doc('custom_$recipeId').get()).data() as Map<String, dynamic>;
      expect(globalData['rating'], 3);
      expect(customData['rating'], 5);
    });

    test('two different recipes do not overwrite each other', () async {
      final s = svc();
      await s.setRating(recipeId: 'r1', idSource: idSource, rating: 2);
      await s.setRating(recipeId: 'r2', idSource: idSource, rating: 4);

      final r1 = (await col().doc('global_r1').get()).data() as Map<String, dynamic>;
      final r2 = (await col().doc('global_r2').get()).data() as Map<String, dynamic>;
      expect(r1['rating'], 2);
      expect(r2['rating'], 4);
    });
  });

  // ── deleteRating ─────────────────────────────────────────────────────────────

  group('deleteRating', () {
    test('throws StateError when not signed in', () async {
      await expectLater(
        () => svc(signedIn: false).deleteRating(
          recipeId: recipeId,
          idSource: idSource,
        ),
        throwsStateError,
      );
    });

    test('removes an existing rating document', () async {
      final s = svc();
      await s.setRating(recipeId: recipeId, idSource: idSource, rating: 3);
      await s.deleteRating(recipeId: recipeId, idSource: idSource);

      expect(
        (await col().doc('global_$recipeId').get()).exists,
        isFalse,
      );
    });

    test('is a no-op when document does not exist', () async {
      // Should complete without throwing.
      await svc().deleteRating(recipeId: 'r-nonexistent', idSource: idSource);
    });

    test('does not affect other rating documents', () async {
      final s = svc();
      await s.setRating(recipeId: 'r1', idSource: idSource, rating: 3);
      await s.setRating(recipeId: 'r2', idSource: idSource, rating: 5);

      await s.deleteRating(recipeId: 'r1', idSource: idSource);

      expect((await col().doc('global_r2').get()).exists, isTrue);
    });
  });

  // ── watchRating ─────────────────────────────────────────────────────────────

  group('watchRating', () {
    test('returns empty stream when not signed in (does not throw)', () async {
      when(mockAuth.currentUser).thenReturn(null);
      final s = UserRatingsService(firestore: fakeFirestore, auth: mockAuth);
      final stream = s.watchRating(recipeId: recipeId, idSource: idSource);
      // Empty stream completes immediately with no events.
      final events = await stream.toList();
      expect(events, isEmpty);
    });

    test('emits null for an unrated recipe', () async {
      final stream = svc().watchRating(recipeId: recipeId, idSource: idSource);
      expect(await stream.first, isNull);
    });

    test('emits the saved rating', () async {
      final s = svc();
      await s.setRating(recipeId: recipeId, idSource: idSource, rating: 4);
      final value = await s.watchRating(recipeId: recipeId, idSource: idSource).first;
      expect(value, 4);
    });

    test('emits null after rating is deleted', () async {
      final s = svc();
      await s.setRating(recipeId: recipeId, idSource: idSource, rating: 2);
      await s.deleteRating(recipeId: recipeId, idSource: idSource);
      final value = await s.watchRating(recipeId: recipeId, idSource: idSource).first;
      expect(value, isNull);
    });
  });
}
