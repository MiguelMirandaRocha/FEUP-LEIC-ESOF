import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:smart_byte/services/local_notification_service.dart';
import 'package:smart_byte/utils/expiring_food_notification_service.dart';

import 'expiring_food_service_test.mocks.dart';

@GenerateMocks([FirebaseAuth, User, LocalNotificationService])
void main() {
  late MockFirebaseAuth mockAuth;
  late MockUser mockUser;
  late MockLocalNotificationService mockNotification;
  late FakeFirebaseFirestore fakeFirestore;

  // ── Helper ────────────────────────────────────────────────────────────────
  /// Adds a food document to fakeFirestore for the test user (uid = 'test-uid').
  Future<void> addFood({
    required String name,
    required String expiryDate,
    int quantity = 1,
  }) async {
    await fakeFirestore
        .collection('users')
        .doc('test-uid')
        .collection('foods')
        .add({
      'name': name,
      'expiryDate': expiryDate,
      'quantity': quantity,
    });
  }

  /// Returns a date string in ISO format offset by [days] from today.
  String isoDate(int days) {
    final d = DateTime.now().add(Duration(days: days));
    return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }

  setUp(() {
    mockAuth = MockFirebaseAuth();
    mockUser = MockUser();
    mockNotification = MockLocalNotificationService();
    fakeFirestore = FakeFirebaseFirestore();

    // Default: showExpandedNotification does nothing (void return)
    when(mockNotification.showExpandedNotification(
      id: anyNamed('id'),
      title: anyNamed('title'),
      shortBody: anyNamed('shortBody'),
      expandedBody: anyNamed('expandedBody'),
      summaryText: anyNamed('summaryText'),
      payload: anyNamed('payload'),
    )).thenAnswer((_) async {});
  });

  // ── U7 ─────────────────────────────────────────────────────────────────────
  test('U7 – no signed-in user returns true and fires no notification', () async {
    when(mockAuth.currentUser).thenReturn(null);

    final result = await notifyExpiringFoods(
      auth: mockAuth,
      firestore: fakeFirestore,
      notificationService: mockNotification,
    );

    expect(result, isTrue);
    verifyNever(mockNotification.showExpandedNotification(
      id: anyNamed('id'),
      title: anyNamed('title'),
      shortBody: anyNamed('shortBody'),
      expandedBody: anyNamed('expandedBody'),
    ));
  });

  // ── U8 ─────────────────────────────────────────────────────────────────────
  test('U8 – empty pantry returns true and fires no notification', () async {
    when(mockAuth.currentUser).thenReturn(mockUser);
    when(mockUser.uid).thenReturn('test-uid');

    final result = await notifyExpiringFoods(
      auth: mockAuth,
      firestore: fakeFirestore,
      notificationService: mockNotification,
    );

    expect(result, isTrue);
    verifyNever(mockNotification.showExpandedNotification(
      id: anyNamed('id'),
      title: anyNamed('title'),
      shortBody: anyNamed('shortBody'),
      expandedBody: anyNamed('expandedBody'),
    ));
  });

  // ── U9 ─────────────────────────────────────────────────────────────────────
  test('U9 – all items have no expiry date returns true without notification', () async {
    when(mockAuth.currentUser).thenReturn(mockUser);
    when(mockUser.uid).thenReturn('test-uid');

    await fakeFirestore.collection('users').doc('test-uid').collection('foods').add({
      'name': 'Apple',
      'expiryDate': null,
    });
    await fakeFirestore.collection('users').doc('test-uid').collection('foods').add({
      'name': 'Banana',
    });

    final result = await notifyExpiringFoods(
      auth: mockAuth,
      firestore: fakeFirestore,
      notificationService: mockNotification,
    );

    expect(result, isTrue);
    verifyNever(mockNotification.showExpandedNotification(
      id: anyNamed('id'),
      title: anyNamed('title'),
      shortBody: anyNamed('shortBody'),
      expandedBody: anyNamed('expandedBody'),
    ));
  });

  // ── U10 ────────────────────────────────────────────────────────────────────
  test('U10 – single item: shortBody equals bodyLines (no "X items" text)', () async {
    when(mockAuth.currentUser).thenReturn(mockUser);
    when(mockUser.uid).thenReturn('test-uid');

    await addFood(name: 'Apple', expiryDate: isoDate(2));

    String? capturedShortBody;
    when(mockNotification.showExpandedNotification(
      id: anyNamed('id'),
      title: anyNamed('title'),
      shortBody: anyNamed('shortBody'),
      expandedBody: anyNamed('expandedBody'),
      summaryText: anyNamed('summaryText'),
      payload: anyNamed('payload'),
    )).thenAnswer((inv) async {
      capturedShortBody = inv.namedArguments[const Symbol('shortBody')] as String;
    });

    final result = await notifyExpiringFoods(
      auth: mockAuth,
      firestore: fakeFirestore,
      notificationService: mockNotification,
    );

    expect(result, isTrue);
    expect(capturedShortBody, isNotNull);
    expect(capturedShortBody, isNot(contains('items expiring within 72 hours')));
    expect(capturedShortBody, contains('Apple'));
  });

  // ── U11 ────────────────────────────────────────────────────────────────────
  test('U11 – multiple items within 72h: shortBody contains "items expiring within 72 hours"', () async {
    when(mockAuth.currentUser).thenReturn(mockUser);
    when(mockUser.uid).thenReturn('test-uid');

    final foods = [
      ('Apple', 3), ('Banana', 1), ('Carrot', 0), ('Milk', 2), ('Eggs', 3),
    ];
    for (final (name, days) in foods) {
      await addFood(name: name, expiryDate: isoDate(days));
    }

    String? capturedShortBody;
    when(mockNotification.showExpandedNotification(
      id: anyNamed('id'),
      title: anyNamed('title'),
      shortBody: anyNamed('shortBody'),
      expandedBody: anyNamed('expandedBody'),
      summaryText: anyNamed('summaryText'),
      payload: anyNamed('payload'),
    )).thenAnswer((inv) async {
      capturedShortBody = inv.namedArguments[const Symbol('shortBody')] as String;
    });

    final result = await notifyExpiringFoods(
      auth: mockAuth,
      firestore: fakeFirestore,
      notificationService: mockNotification,
    );

    expect(result, isTrue);
    expect(capturedShortBody, contains('5 items expiring within 72 hours'));
  });

  // ── U12 ────────────────────────────────────────────────────────────────────
  test('U12 – same name + same date: grouped with count = 3', () async {
    when(mockAuth.currentUser).thenReturn(mockUser);
    when(mockUser.uid).thenReturn('test-uid');

    for (int i = 0; i < 3; i++) {
      await addFood(name: 'Apple', expiryDate: isoDate(3));
    }

    String? capturedExpandedBody;
    when(mockNotification.showExpandedNotification(
      id: anyNamed('id'),
      title: anyNamed('title'),
      shortBody: anyNamed('shortBody'),
      expandedBody: anyNamed('expandedBody'),
      summaryText: anyNamed('summaryText'),
      payload: anyNamed('payload'),
    )).thenAnswer((inv) async {
      capturedExpandedBody = inv.namedArguments[const Symbol('expandedBody')] as String;
    });

    final result = await notifyExpiringFoods(
      auth: mockAuth,
      firestore: fakeFirestore,
      notificationService: mockNotification,
    );

    expect(result, isTrue);
    expect(capturedExpandedBody, contains('3x Apple'));
  });

  // ── U13 ────────────────────────────────────────────────────────────────────
  test('U13 – partial grouping: 2 same + 1 different → 2 groups in output', () async {
    when(mockAuth.currentUser).thenReturn(mockUser);
    when(mockUser.uid).thenReturn('test-uid');

    await addFood(name: 'Apple', expiryDate: isoDate(3));
    await addFood(name: 'Apple', expiryDate: isoDate(3));
    await addFood(name: 'Banana', expiryDate: isoDate(2));

    String? capturedExpandedBody;
    when(mockNotification.showExpandedNotification(
      id: anyNamed('id'),
      title: anyNamed('title'),
      shortBody: anyNamed('shortBody'),
      expandedBody: anyNamed('expandedBody'),
      summaryText: anyNamed('summaryText'),
      payload: anyNamed('payload'),
    )).thenAnswer((inv) async {
      capturedExpandedBody = inv.namedArguments[const Symbol('expandedBody')] as String;
    });

    final result = await notifyExpiringFoods(
      auth: mockAuth,
      firestore: fakeFirestore,
      notificationService: mockNotification,
    );

    expect(result, isTrue);
    final lines = capturedExpandedBody!.split('\n').where((l) => l.isNotEmpty).toList();
    expect(lines.length, 2);
    expect(capturedExpandedBody, contains('2x Apple'));
    expect(capturedExpandedBody, contains('Banana'));
  });

  // ── U14 ────────────────────────────────────────────────────────────────────
  test('U14 – expired item is excluded from 72h notification', () async {
    when(mockAuth.currentUser).thenReturn(mockUser);
    when(mockUser.uid).thenReturn('test-uid');

    await addFood(name: 'OldMilk', expiryDate: isoDate(-1));

    final result = await notifyExpiringFoods(
      auth: mockAuth,
      firestore: fakeFirestore,
      notificationService: mockNotification,
    );

    expect(result, isTrue);
    verifyNever(mockNotification.showExpandedNotification(
      id: anyNamed('id'),
      title: anyNamed('title'),
      shortBody: anyNamed('shortBody'),
      expandedBody: anyNamed('expandedBody'),
      summaryText: anyNamed('summaryText'),
      payload: anyNamed('payload'),
    ));
  });

  // ── U15 ────────────────────────────────────────────────────────────────────
  test('U15 – item expiring today shows "expires today!"', () async {
    when(mockAuth.currentUser).thenReturn(mockUser);
    when(mockUser.uid).thenReturn('test-uid');

    await addFood(name: 'Yogurt', expiryDate: isoDate(0));

    String? capturedExpandedBody;
    when(mockNotification.showExpandedNotification(
      id: anyNamed('id'),
      title: anyNamed('title'),
      shortBody: anyNamed('shortBody'),
      expandedBody: anyNamed('expandedBody'),
      summaryText: anyNamed('summaryText'),
      payload: anyNamed('payload'),
    )).thenAnswer((inv) async {
      capturedExpandedBody = inv.namedArguments[const Symbol('expandedBody')] as String;
    });

    await notifyExpiringFoods(
      auth: mockAuth,
      firestore: fakeFirestore,
      notificationService: mockNotification,
    );

    expect(capturedExpandedBody, contains('expires today!'));
  });

  // ── U16 ────────────────────────────────────────────────────────────────────
  test('U16 – item expiring tomorrow shows "expires tomorrow!"', () async {
    when(mockAuth.currentUser).thenReturn(mockUser);
    when(mockUser.uid).thenReturn('test-uid');

    await addFood(name: 'Cheese', expiryDate: isoDate(1));

    String? capturedExpandedBody;
    when(mockNotification.showExpandedNotification(
      id: anyNamed('id'),
      title: anyNamed('title'),
      shortBody: anyNamed('shortBody'),
      expandedBody: anyNamed('expandedBody'),
      summaryText: anyNamed('summaryText'),
      payload: anyNamed('payload'),
    )).thenAnswer((inv) async {
      capturedExpandedBody = inv.namedArguments[const Symbol('expandedBody')] as String;
    });

    await notifyExpiringFoods(
      auth: mockAuth,
      firestore: fakeFirestore,
      notificationService: mockNotification,
    );

    expect(capturedExpandedBody, contains('expires tomorrow!'));
  });

  // ── U17 ────────────────────────────────────────────────────────────────────
  test('U17 – more than 7 items within 72h: notification body has exactly 7 lines', () async {
    when(mockAuth.currentUser).thenReturn(mockUser);
    when(mockUser.uid).thenReturn('test-uid');

    // All 10 items within 72h (days 0–3), so all qualify and top 7 are taken
    final days = [0, 0, 1, 1, 2, 2, 3, 3, 0, 1];
    for (int i = 0; i < 10; i++) {
      await addFood(name: 'Item${i + 1}', expiryDate: isoDate(days[i]));
    }

    String? capturedExpandedBody;
    when(mockNotification.showExpandedNotification(
      id: anyNamed('id'),
      title: anyNamed('title'),
      shortBody: anyNamed('shortBody'),
      expandedBody: anyNamed('expandedBody'),
      summaryText: anyNamed('summaryText'),
      payload: anyNamed('payload'),
    )).thenAnswer((inv) async {
      capturedExpandedBody = inv.namedArguments[const Symbol('expandedBody')] as String;
    });

    final result = await notifyExpiringFoods(
      auth: mockAuth,
      firestore: fakeFirestore,
      notificationService: mockNotification,
    );

    expect(result, isTrue);
    final lines = capturedExpandedBody!.split('\n').where((l) => l.isNotEmpty).toList();
    expect(lines.length, 7);
  });

  // ── U18 ────────────────────────────────────────────────────────────────────
  test('U18 – Firestore exception returns false', () async {
    when(mockAuth.currentUser).thenReturn(mockUser);
    when(mockUser.uid).thenReturn('test-uid');

    // Use a stub that throws on any collection access
    final throwingFirestore = _ThrowingFirestore();

    final result = await notifyExpiringFoods(
      auth: mockAuth,
      firestore: throwingFirestore,
      notificationService: mockNotification,
    );

    expect(result, isFalse);
  });
}

// ─── Stub Firestore that always throws ───────────────────────────────────────
class _ThrowingFirestore extends Fake implements FirebaseFirestore {
  @override
  CollectionReference<Map<String, dynamic>> collection(String collectionPath) {
    throw Exception('Simulated Firestore error for U18');
  }
}
