// Run: flutter test test/star_rating_widget_test.dart

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

import 'package:smart_byte/services/user_ratings_service.dart';
import 'package:smart_byte/widgets/star_rating_widget.dart';

// Reuse the mocks generated from the service test.
import 'user_ratings_service_test.mocks.dart';

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

Widget _wrap(Widget child) =>
    MaterialApp(home: Scaffold(body: Center(child: child)));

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
    when(mockAuth.currentUser).thenReturn(mockUser);
  });

  UserRatingsService svc() =>
      UserRatingsService(firestore: fakeFirestore, auth: mockAuth);

  // Build the widget under test; optional [onRatingChanged] callback.
  StarRatingWidget buildWidget(
    UserRatingsService service, {
    void Function(int)? onRatingChanged,
  }) =>
      StarRatingWidget(
        recipeId: recipeId,
        idSource: idSource,
        ratingsService: service,
        onRatingChanged: onRatingChanged,
      );

  // ---------------------------------------------------------------------------
  // Initial render
  // ---------------------------------------------------------------------------

  group('initial render', () {
    testWidgets('renders 5 empty stars when there is no saved rating',
        (tester) async {
      await tester.pumpWidget(_wrap(buildWidget(svc())));
      await tester.pump(); // let StreamBuilder settle

      expect(find.byIcon(Icons.star_border), findsNWidgets(5));
      expect(find.byIcon(Icons.star), findsNothing);
    });

    testWidgets('renders 3 filled and 2 empty stars for a saved rating of 3',
        (tester) async {
      final s = svc();
      await s.setRating(recipeId: recipeId, idSource: idSource, rating: 3);

      await tester.pumpWidget(_wrap(buildWidget(s)));
      await tester.pump();

      expect(find.byIcon(Icons.star), findsNWidgets(3));
      expect(find.byIcon(Icons.star_border), findsNWidgets(2));
    });

    testWidgets('renders 5 filled stars for a saved rating of 5',
        (tester) async {
      final s = svc();
      await s.setRating(recipeId: recipeId, idSource: idSource, rating: 5);

      await tester.pumpWidget(_wrap(buildWidget(s)));
      await tester.pump();

      expect(find.byIcon(Icons.star), findsNWidgets(5));
      expect(find.byIcon(Icons.star_border), findsNothing);
    });

    testWidgets('renders 1 filled star for a saved rating of 1',
        (tester) async {
      final s = svc();
      await s.setRating(recipeId: recipeId, idSource: idSource, rating: 1);

      await tester.pumpWidget(_wrap(buildWidget(s)));
      await tester.pump();

      expect(find.byIcon(Icons.star), findsOneWidget);
      expect(find.byIcon(Icons.star_border), findsNWidgets(4));
    });
  });

  // ---------------------------------------------------------------------------
  // Tapping stars — normal rating
  // ---------------------------------------------------------------------------

  group('tapping stars', () {
    testWidgets('tapping star 4 on an unrated recipe sets rating to 4',
        (tester) async {
      int? reported;
      await tester.pumpWidget(
        _wrap(buildWidget(svc(), onRatingChanged: (r) => reported = r)),
      );
      await tester.pump();

      await tester.tap(find.byKey(const ValueKey('star_4')));
      await tester.pumpAndSettle();

      expect(reported, 4);
      expect(find.byIcon(Icons.star), findsNWidgets(4));
      expect(find.byIcon(Icons.star_border), findsOneWidget);
    });

    testWidgets('tapping star 5 from unrated state sets rating to 5',
        (tester) async {
      int? reported;
      await tester.pumpWidget(
        _wrap(buildWidget(svc(), onRatingChanged: (r) => reported = r)),
      );
      await tester.pump();

      await tester.tap(find.byKey(const ValueKey('star_5')));
      await tester.pumpAndSettle();

      expect(reported, 5);
      expect(find.byIcon(Icons.star), findsNWidgets(5));
    });

    testWidgets('tapping star 2 when rating is 4 changes rating to 2',
        (tester) async {
      final s = svc();
      await s.setRating(recipeId: recipeId, idSource: idSource, rating: 4);

      int? reported;
      await tester.pumpWidget(
        _wrap(buildWidget(s, onRatingChanged: (r) => reported = r)),
      );
      await tester.pump();

      await tester.tap(find.byKey(const ValueKey('star_2')));
      await tester.pumpAndSettle();

      expect(reported, 2);
      expect(find.byIcon(Icons.star), findsNWidgets(2));
    });
  });

  // ---------------------------------------------------------------------------
  // The clear mechanic — tapping star 1 when rating == 1
  // ---------------------------------------------------------------------------

  group('clear mechanic', () {
    testWidgets(
        'tapping star 1 when rating is 1 resets to 0 — all stars become empty',
        (tester) async {
      final s = svc();
      await s.setRating(recipeId: recipeId, idSource: idSource, rating: 1);

      int? reported;
      await tester.pumpWidget(
        _wrap(buildWidget(s, onRatingChanged: (r) => reported = r)),
      );
      await tester.pump();

      // Confirm single filled star before tap.
      expect(find.byIcon(Icons.star), findsOneWidget);

      // Tap the single filled star.
      await tester.tap(find.byKey(const ValueKey('star_1')));
      await tester.pumpAndSettle();

      expect(reported, 0);
      expect(find.byIcon(Icons.star), findsNothing);
      expect(find.byIcon(Icons.star_border), findsNWidgets(5));
    });

    testWidgets(
        'tapping star 1 when rating is 3 sets rating to 1 — no clear',
        (tester) async {
      final s = svc();
      await s.setRating(recipeId: recipeId, idSource: idSource, rating: 3);

      int? reported;
      await tester.pumpWidget(
        _wrap(buildWidget(s, onRatingChanged: (r) => reported = r)),
      );
      await tester.pump();

      await tester.tap(find.byKey(const ValueKey('star_1')));
      await tester.pumpAndSettle();

      expect(reported, 1);
      expect(find.byIcon(Icons.star), findsOneWidget);
      expect(find.byIcon(Icons.star_border), findsNWidgets(4));
    });

    testWidgets(
        'tapping star 1 when rating is 5 sets rating to 1 — no clear',
        (tester) async {
      final s = svc();
      await s.setRating(recipeId: recipeId, idSource: idSource, rating: 5);

      int? reported;
      await tester.pumpWidget(
        _wrap(buildWidget(s, onRatingChanged: (r) => reported = r)),
      );
      await tester.pump();

      await tester.tap(find.byKey(const ValueKey('star_1')));
      await tester.pumpAndSettle();

      expect(reported, 1);
      expect(find.byIcon(Icons.star), findsOneWidget);
    });

    testWidgets(
        'clearing then tapping star 3 correctly sets rating to 3',
        (tester) async {
      final s = svc();
      await s.setRating(recipeId: recipeId, idSource: idSource, rating: 1);

      final reported = <int>[];
      await tester.pumpWidget(
        _wrap(buildWidget(s, onRatingChanged: reported.add)),
      );
      await tester.pump();

      // Clear.
      await tester.tap(find.byKey(const ValueKey('star_1')));
      await tester.pumpAndSettle();

      // Rate again.
      await tester.tap(find.byKey(const ValueKey('star_3')));
      await tester.pumpAndSettle();

      expect(reported, [0, 3]);
      expect(find.byIcon(Icons.star), findsNWidgets(3));
    });
  });

  // ---------------------------------------------------------------------------
  // ValueKey presence
  // ---------------------------------------------------------------------------

  group('ValueKey accessibility', () {
    testWidgets('all 5 stars have unique ValueKeys star_1 through star_5',
        (tester) async {
      await tester.pumpWidget(_wrap(buildWidget(svc())));
      await tester.pump();

      for (var i = 1; i <= 5; i++) {
        expect(find.byKey(ValueKey('star_$i')), findsOneWidget);
      }
    });
  });
}
