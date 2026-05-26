import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'package:smart_byte/models/ingredient_tag.dart';
import 'package:smart_byte/models/ingredient_type.dart';
import 'package:smart_byte/screens/pantry_tab.dart';
import 'package:smart_byte/widgets/ingredient_card.dart';
import 'package:smart_byte/services/ingredient_types_service.dart';
import 'package:smart_byte/services/user_foods_service.dart';
import 'package:smart_byte/theme/app_theme.dart';

import 'pantry_removal_widget_test.mocks.dart';

@GenerateMocks([FirebaseAuth, User, IngredientTypesService])

/// Subclass that keeps the real watchFoods() stream but forces deletes to throw.
class _ThrowingUserFoodsService extends UserFoodsService {
  _ThrowingUserFoodsService({required super.firestore, required super.auth});

  final FirebaseException _error = FirebaseException(
    plugin: 'cloud_firestore',
    code: 'permission-denied',
    message: 'Missing or insufficient permissions.',
  );

  @override
  Future<void> deleteFood(String foodId) async => throw _error;

  @override
  Future<void> deleteFoods(List<String> foodIds) async => throw _error;
}

void main() {
  late FakeFirebaseFirestore fakeFirestore;
  late MockFirebaseAuth mockAuth;
  late MockUser mockUser;
  late MockIngredientTypesService mockIngredientTypesService;
  late UserFoodsService svc;

  const userId = 'test-uid';

  setUp(() {
    fakeFirestore = FakeFirebaseFirestore();
    mockAuth = MockFirebaseAuth();
    mockUser = MockUser();
    when(mockUser.uid).thenReturn(userId);
    when(mockAuth.currentUser).thenReturn(mockUser);
    svc = UserFoodsService(firestore: fakeFirestore, auth: mockAuth);

    mockIngredientTypesService = MockIngredientTypesService();
    when(mockIngredientTypesService.fetchIngredientTags())
        .thenAnswer((_) async => <IngredientTag>[]);
    when(mockIngredientTypesService.fetchIngredientTypes())
        .thenAnswer((_) async => <IngredientType>[]);
    when(mockIngredientTypesService.loadBundledCatalog())
        .thenAnswer((_) async => <IngredientType>[]);
  });

  CollectionReference foods() =>
      fakeFirestore.collection('users').doc(userId).collection('foods');

  Future<void> seedFood({
    required String namePt,
    required String expiryDate,
    String id = '1',
    int tagId = 1,
  }) =>
      foods().add({
        'ingredientTypeId': id,
        'name_pt': namePt,
        'name_en': namePt,
        'tag_id': tagId,
        'units': 'g',
        'expiryDate': expiryDate,
        'source': 'manual',
        'addedAt': Timestamp.now(),
        'tags': [],
      });

  String yesterdayStr() {
    final d = DateTime.now().subtract(const Duration(days: 1));
    return '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
  }

  String todayStr() {
    final d = DateTime.now();
    return '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
  }

  String tomorrowStr() {
    final d = DateTime.now().add(const Duration(days: 1));
    return '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
  }

  Widget buildPantryTab() => MaterialApp(
        theme: buildLightTheme(),
        home: Scaffold(
          body: PantryTab(
            userFoodsService: svc,
            ingredientTypesService: mockIngredientTypesService,
          ),
        ),
      );

  Future<void> setPhoneViewport(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);
  }

  // ── Expired banner visibility ───────────────────────────────────────────────

  group('expired banner visibility', () {
    testWidgets('banner not shown when pantry is empty', (tester) async {
      await tester.pumpWidget(buildPantryTab());
      await tester.pumpAndSettle();

      expect(find.text('Há items fora do prazo de validade!'), findsNothing);
    });

    testWidgets('banner not shown when all items are fresh', (tester) async {
      await seedFood(namePt: 'Leite', expiryDate: '01/01/2099');
      await tester.pumpWidget(buildPantryTab());
      await tester.pumpAndSettle();

      expect(find.text('Há items fora do prazo de validade!'), findsNothing);
    });

    testWidgets('banner shown when one item is expired', (tester) async {
      await seedFood(namePt: 'Leite', expiryDate: yesterdayStr());
      await tester.pumpWidget(buildPantryTab());
      await tester.pumpAndSettle();

      expect(find.text('Há items fora do prazo de validade!'), findsOneWidget);
    });

    testWidgets('banner shown when multiple items are expired', (tester) async {
      await seedFood(namePt: 'Leite', expiryDate: yesterdayStr());
      await seedFood(namePt: 'Arroz', expiryDate: '01/01/2000');
      await seedFood(namePt: 'Frango', expiryDate: '01/01/2099');
      await tester.pumpWidget(buildPantryTab());
      await tester.pumpAndSettle();

      expect(find.text('Há items fora do prazo de validade!'), findsOneWidget);
    });

    testWidgets('item expiring today is NOT counted as expired', (tester) async {
      await seedFood(namePt: 'Leite', expiryDate: todayStr());
      await tester.pumpWidget(buildPantryTab());
      await tester.pumpAndSettle();

      expect(find.text('Há items fora do prazo de validade!'), findsNothing);
    });

    testWidgets('item expiring tomorrow is not counted as expired', (tester) async {
      await seedFood(namePt: 'Leite', expiryDate: tomorrowStr());
      await tester.pumpWidget(buildPantryTab());
      await tester.pumpAndSettle();

      expect(find.text('Há items fora do prazo de validade!'), findsNothing);
    });

    testWidgets('item with no expiry date is not counted', (tester) async {
      await foods().add({
        'name_pt': 'Sal',
        'tag_id': 9,
        'units': 'g',
        'source': 'manual',
        'addedAt': Timestamp.now(),
        'tags': [],
      });
      await tester.pumpWidget(buildPantryTab());
      await tester.pumpAndSettle();

      expect(find.text('Há items fora do prazo de validade!'), findsNothing);
    });

    testWidgets('banner disappears after all expired items are removed', (tester) async {
      await seedFood(namePt: 'Leite', expiryDate: yesterdayStr());
      await tester.pumpWidget(buildPantryTab());
      await tester.pumpAndSettle();

      expect(find.text('Há items fora do prazo de validade!'), findsOneWidget);

      await tester.tap(find.text('Remover').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Remover').last);
      await tester.pumpAndSettle();

      expect(find.text('Há items fora do prazo de validade!'), findsNothing);
    });
  });

  // ── Expired banner actions ──────────────────────────────────────────────────

  group('expired banner actions', () {
    testWidgets('"Ver items" opens validity grouping on Expirado', (tester) async {
      await seedFood(namePt: 'Leite', expiryDate: yesterdayStr());
      await seedFood(namePt: 'Arroz', expiryDate: '01/01/2099');
      await tester.pumpWidget(buildPantryTab());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Ver items'));
      await tester.pumpAndSettle();

      expect(find.text('Leite'), findsOneWidget);
      expect(find.text('Arroz'), findsNothing);
    });

    testWidgets('"Remover" shows confirmation dialog', (tester) async {
      await seedFood(namePt: 'Leite', expiryDate: yesterdayStr());
      await tester.pumpWidget(buildPantryTab());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Remover').first);
      await tester.pumpAndSettle();

      expect(find.text('Remover items expirados?'), findsOneWidget);
    });

    testWidgets('confirmation dialog shows correct singular count', (tester) async {
      await seedFood(namePt: 'Leite', expiryDate: yesterdayStr());
      await tester.pumpWidget(buildPantryTab());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Remover').first);
      await tester.pumpAndSettle();

      expect(
        find.textContaining('1 item expirado'),
        findsOneWidget,
      );
    });

    testWidgets('confirmation dialog shows correct plural count', (tester) async {
      await seedFood(namePt: 'Leite', expiryDate: yesterdayStr());
      await seedFood(namePt: 'Arroz', expiryDate: '01/01/2000');
      await seedFood(namePt: 'Frango', expiryDate: '01/01/2000');
      await tester.pumpWidget(buildPantryTab());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Remover').first);
      await tester.pumpAndSettle();

      expect(find.textContaining('3 items expirados'), findsOneWidget);
    });

    testWidgets('cancelling dialog keeps expired items', (tester) async {
      await seedFood(namePt: 'Leite', expiryDate: yesterdayStr());
      await tester.pumpWidget(buildPantryTab());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Remover').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();

      expect((await foods().get()).docs, hasLength(1));
      expect(find.text('Há items fora do prazo de validade!'), findsOneWidget);
    });

    testWidgets('confirming dialog deletes all expired items', (tester) async {
      await seedFood(namePt: 'Leite', expiryDate: yesterdayStr());
      await seedFood(namePt: 'Arroz', expiryDate: '01/01/2000');
      await seedFood(namePt: 'Frango', expiryDate: '01/01/2099');
      await tester.pumpWidget(buildPantryTab());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Remover').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Remover').last);
      await tester.pumpAndSettle();

      final remaining = (await foods().get()).docs;
      expect(remaining, hasLength(1));
      expect((remaining.first.data() as Map)['name_pt'], 'Frango');
    });

    testWidgets('confirming dialog clears grouping and shows all items', (tester) async {
      await seedFood(namePt: 'Leite', expiryDate: yesterdayStr());
      await seedFood(namePt: 'Arroz', expiryDate: '01/01/2099');
      await tester.pumpWidget(buildPantryTab());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Ver items'));
      await tester.pumpAndSettle();
      expect(find.text('Arroz'), findsNothing);

      await tester.tap(find.text('Remover').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Remover').last);
      await tester.pumpAndSettle();

      expect(find.text('Arroz'), findsOneWidget);
    });
  });

  // ── Ingredient sheet removal ────────────────────────────────────────────────

  group('ingredient sheet removal', () {
    testWidgets('tapping a card opens the detail sheet', (tester) async {
      await setPhoneViewport(tester);
      await seedFood(namePt: 'Leite', expiryDate: tomorrowStr());
      await tester.pumpWidget(buildPantryTab());
      await tester.pumpAndSettle();

      await tester.tap(find.byType(IngredientCard).first);
      await tester.pumpAndSettle();

      expect(find.text('Remover'), findsOneWidget);
      expect(find.text('Concluído'), findsOneWidget);
    });

    testWidgets('"Remover" in sheet shows confirmation dialog', (tester) async {
      await setPhoneViewport(tester);
      await seedFood(namePt: 'Leite', expiryDate: tomorrowStr());
      await tester.pumpWidget(buildPantryTab());
      await tester.pumpAndSettle();

      await tester.tap(find.byType(IngredientCard).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Remover'));
      await tester.pumpAndSettle();

      expect(find.text('Remover ingrediente?'), findsOneWidget);
    });

    testWidgets('dialog shows ingredient name', (tester) async {
      await setPhoneViewport(tester);
      await seedFood(namePt: 'Costeleta', expiryDate: tomorrowStr());
      await tester.pumpWidget(buildPantryTab());
      await tester.pumpAndSettle();

      await tester.tap(find.byType(IngredientCard).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Remover'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Costeleta'), findsWidgets);
      expect(find.textContaining('será removido da tua'), findsOneWidget);
    });

    testWidgets('cancelling dialog keeps item and sheet open', (tester) async {
      await setPhoneViewport(tester);
      await seedFood(namePt: 'Leite', expiryDate: tomorrowStr());
      await tester.pumpWidget(buildPantryTab());
      await tester.pumpAndSettle();

      await tester.tap(find.byType(IngredientCard).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Remover'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();

      expect((await foods().get()).docs, hasLength(1));
      expect(find.text('Concluído'), findsOneWidget);
    });

    testWidgets('confirming dialog deletes item and closes sheet', (tester) async {
      await setPhoneViewport(tester);
      await seedFood(namePt: 'Leite', expiryDate: tomorrowStr());
      await tester.pumpWidget(buildPantryTab());
      await tester.pumpAndSettle();

      await tester.tap(find.byType(IngredientCard).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Remover'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Remover').last);
      await tester.pumpAndSettle();

      expect((await foods().get()).docs, isEmpty);
      expect(find.text('Concluído'), findsNothing);
    });

    testWidgets('deleting only removes the tapped item, not others', (tester) async {
      await setPhoneViewport(tester);
      await seedFood(namePt: 'Leite', expiryDate: tomorrowStr());
      await seedFood(namePt: 'Arroz', expiryDate: '01/01/2099');
      await tester.pumpWidget(buildPantryTab());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Leite'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Remover'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Remover').last);
      await tester.pumpAndSettle();

      final remaining = (await foods().get()).docs;
      expect(remaining, hasLength(1));
      expect((remaining.first.data() as Map)['name_pt'], 'Arroz');
    });

    testWidgets('"Concluído" closes sheet without deleting', (tester) async {
      await setPhoneViewport(tester);
      await seedFood(namePt: 'Leite', expiryDate: tomorrowStr());
      await tester.pumpWidget(buildPantryTab());
      await tester.pumpAndSettle();

      await tester.tap(find.byType(IngredientCard).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Concluído'));
      await tester.pumpAndSettle();

      expect((await foods().get()).docs, hasLength(1));
      expect(find.text('Concluído'), findsNothing);
    });
  });

  // ── Expiry grouping (Agrupar + cards) ─────────────────────────────────────

  group('expiry grouping via Agrupar + group cards', () {
    testWidgets('selecting Expirado group hides non-expired items', (tester) async {
      await seedFood(namePt: 'Leite', expiryDate: yesterdayStr());
      await tester.pumpWidget(buildPantryTab());
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('pantryGroupButton')));
      await tester.pumpAndSettle();
      expect(find.byType(Dialog), findsOneWidget);
      await tester.tap(find.byKey(const Key('pantryGroupOption_validity')));
      await tester.pumpAndSettle();
      expect(find.byType(Dialog), findsNothing);

      final expiredCard = find.byKey(const Key('pantryGroupCard_e_expired'), skipOffstage: false);
      await tester.ensureVisible(expiredCard);
      await tester.pumpAndSettle();
      await tester.tap(expiredCard);
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('pantryExpiryFilterSummary')), findsOneWidget);
      expect(find.text('Expirado'), findsWidgets);
      expect(find.text('Leite'), findsOneWidget);
    });

    testWidgets('Sem agrupamento shows all items again', (tester) async {
      await seedFood(namePt: 'Leite', expiryDate: yesterdayStr());
      await seedFood(namePt: 'Arroz', expiryDate: '01/01/2099');
      await tester.pumpWidget(buildPantryTab());
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('pantryGroupButton')));
      await tester.pumpAndSettle();
      expect(find.byType(Dialog), findsOneWidget);
      await tester.tap(find.byKey(const Key('pantryGroupOption_validity')));
      await tester.pumpAndSettle();
      expect(find.byType(Dialog), findsNothing);

      final expiredCard = find.byKey(const Key('pantryGroupCard_e_expired'), skipOffstage: false);
      await tester.ensureVisible(expiredCard);
      await tester.pumpAndSettle();
      await tester.tap(expiredCard);
      await tester.pumpAndSettle();
      expect(find.text('Arroz'), findsNothing);

      await tester.tap(find.byKey(const Key('pantryGroupButton')));
      await tester.pumpAndSettle();
      final noneOption = find.byKey(const Key('pantryGroupOption_none'), skipOffstage: false);
      await tester.ensureVisible(noneOption);
      await tester.pumpAndSettle();
      await tester.tap(noneOption);
      await tester.pumpAndSettle();
      expect(find.text('Arroz'), findsOneWidget);
      expect(find.text('Leite'), findsOneWidget);
      expect(find.byKey(const Key('pantryExpiryFilterSummary')), findsNothing);
    });
  });

  // ── Network / permission error paths ───────────────────────────────────────

  group('error handling (network / permission failures)', () {
    late _ThrowingUserFoodsService throwingSvc;

    setUp(() {
      throwingSvc = _ThrowingUserFoodsService(
        firestore: fakeFirestore,
        auth: mockAuth,
      );
    });

    Widget buildThrowingPantryTab() => MaterialApp(
          theme: buildLightTheme(),
          home: Scaffold(
            body: PantryTab(
              userFoodsService: throwingSvc,
              ingredientTypesService: mockIngredientTypesService,
            ),
          ),
        );

    testWidgets('single delete failure shows error snackbar', (tester) async {
      await setPhoneViewport(tester);
      await seedFood(namePt: 'Leite', expiryDate: tomorrowStr());
      await tester.pumpWidget(buildThrowingPantryTab());
      await tester.pumpAndSettle();

      await tester.tap(find.byType(IngredientCard).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Remover'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Remover').last);
      await tester.pumpAndSettle();

      expect(
        find.text('Erro ao remover ingrediente. Tenta novamente.'),
        findsOneWidget,
      );
    });

    testWidgets('single delete failure closes sheet before showing snackbar', (tester) async {
      await setPhoneViewport(tester);
      await seedFood(namePt: 'Leite', expiryDate: tomorrowStr());
      await tester.pumpWidget(buildThrowingPantryTab());
      await tester.pumpAndSettle();

      await tester.tap(find.byType(IngredientCard).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Remover'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Remover').last);
      await tester.pumpAndSettle();

      expect(find.text('Concluído'), findsNothing);
      expect(find.text('Erro ao remover ingrediente. Tenta novamente.'), findsOneWidget);
    });

    testWidgets('single delete failure does not remove item from Firestore', (tester) async {
      await setPhoneViewport(tester);
      await seedFood(namePt: 'Leite', expiryDate: tomorrowStr());
      await tester.pumpWidget(buildThrowingPantryTab());
      await tester.pumpAndSettle();

      await tester.tap(find.byType(IngredientCard).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Remover'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Remover').last);
      await tester.pumpAndSettle();

      expect((await foods().get()).docs, hasLength(1));
    });

    testWidgets('bulk delete failure shows error snackbar', (tester) async {
      await seedFood(namePt: 'Leite', expiryDate: yesterdayStr());
      await tester.pumpWidget(buildThrowingPantryTab());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Remover').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Remover').last);
      await tester.pumpAndSettle();

      expect(
        find.text('Erro ao remover items. Tenta novamente.'),
        findsOneWidget,
      );
    });

    testWidgets('bulk delete failure does not remove items from Firestore', (tester) async {
      await seedFood(namePt: 'Leite', expiryDate: yesterdayStr());
      await seedFood(namePt: 'Arroz', expiryDate: '01/01/2000');
      await tester.pumpWidget(buildThrowingPantryTab());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Remover').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Remover').last);
      await tester.pumpAndSettle();

      expect((await foods().get()).docs, hasLength(2));
    });

    testWidgets('bulk delete failure does not reset grouping', (tester) async {
      await seedFood(namePt: 'Leite', expiryDate: yesterdayStr());
      await seedFood(namePt: 'Arroz', expiryDate: '01/01/2099');
      await tester.pumpWidget(buildThrowingPantryTab());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Ver items'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Remover').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Remover').last);
      await tester.pumpAndSettle();

      // Still drilled into Expirado — Arroz (fresh) stays hidden
      expect(find.text('Arroz'), findsNothing);
    });

    testWidgets('UI is not frozen after a failed delete', (tester) async {
      await setPhoneViewport(tester);
      await seedFood(namePt: 'Leite', expiryDate: tomorrowStr());
      await tester.pumpWidget(buildThrowingPantryTab());
      await tester.pumpAndSettle();

      await tester.tap(find.byType(IngredientCard).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Remover'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Remover').last);
      await tester.pumpAndSettle();

      // App is still interactive — pantry is visible and responsive
      expect(find.text('Despensa'), findsOneWidget);
      expect(find.byType(IngredientCard), findsOneWidget);
    });
  });
}
