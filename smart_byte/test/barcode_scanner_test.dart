import 'dart:async';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:openfoodfacts/openfoodfacts.dart' hide User;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:smart_byte/components/barCodeScanner.dart';
import 'package:smart_byte/models/ingredient_type.dart';
import 'package:smart_byte/services/barcode_api_service.dart';
import 'package:smart_byte/services/ingredient_types_service.dart';
import 'package:smart_byte/services/recipes_service.dart';
import 'package:smart_byte/services/scheduled_meals_service.dart';
import 'package:smart_byte/services/user_foods_service.dart';
import 'package:smart_byte/theme/app_theme.dart';

import 'barcode_scanner_test.mocks.dart';

@GenerateNiceMocks([
  MockSpec<IngredientTypesService>(),
  MockSpec<BarcodeApiService>(),
  MockSpec<FirebaseAuth>(),
  MockSpec<User>(),
])
void main() {
  late MockIngredientTypesService mockIngredientService;
  late MockBarcodeApiService mockApiService;
  late MockFirebaseAuth mockAuth;
  late MockUser mockUser;
  late FakeFirebaseFirestore fakeFirestore;
  late UserFoodsService userFoodsService;
  late ScheduledMealsService scheduledMealsService;
  late RecipesService recipesService;

  setUp(() {
    mockIngredientService = MockIngredientTypesService();
    mockApiService = MockBarcodeApiService();
    mockAuth = MockFirebaseAuth();
    mockUser = MockUser();
    fakeFirestore = FakeFirebaseFirestore();

    // Default mock response for auth
    when(mockAuth.authStateChanges()).thenAnswer((_) => Stream.value(mockUser));
    when(mockUser.uid).thenReturn('user-1');
    when(mockAuth.currentUser).thenReturn(mockUser);

    userFoodsService = UserFoodsService(firestore: fakeFirestore, auth: mockAuth);
    scheduledMealsService = ScheduledMealsService(firestore: fakeFirestore, auth: mockAuth);
    recipesService = RecipesService(firestore: fakeFirestore, auth: mockAuth);

    // Default mock response for ingredient service
    when(mockIngredientService.loadBundledCatalog()).thenAnswer((_) async => [
          const IngredientType(id: '1', namePt: 'Leite', nameEn: 'Milk', tagId: 1, units: 'L'),
        ]);
    when(mockIngredientService.watchIngredientTypes(userId: anyNamed('userId'))).thenAnswer((_) => Stream.value([
          const IngredientType(id: '1', namePt: 'Leite', nameEn: 'Milk', tagId: 1, units: 'L'),
        ]));
  });

  Widget createWidgetUnderTest({VoidCallback? onOpenPantry}) {
    return MaterialApp(
      theme: buildLightTheme(),
      home: Scaffold(
        body: BarCode(
          ingredientTypesService: mockIngredientService,
          barcodeApiService: mockApiService,
          firebaseAuth: mockAuth,
          userFoodsService: userFoodsService,
          scheduledMealsService: scheduledMealsService,
          recipesService: recipesService,
          onEnterManually: () {},
          onOpenPantryTab: onOpenPantry,
        ),
      ),
    );
  }

  group('BarCode Scanner Tests', () {
    testWidgets('Expiring foods card shows empty state when pantry has no dated items',
        (WidgetTester tester) async {
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pump(); // stream layout

      expect(find.text('A expirar em breve'), findsOneWidget);
      expect(find.textContaining('Sem itens com validade'), findsOneWidget);
    });

    testWidgets('Expiring foods card lists soonest item by expiry', (WidgetTester tester) async {
      await fakeFirestore.collection('users').doc('user-1').collection('foods').add({
        'name_pt': 'Later',
        'expiryDate': '01/12/2099',
      });
      await fakeFirestore.collection('users').doc('user-1').collection('foods').add({
        'name_pt': 'Sooner',
        'expiryDate': '01/01/2026',
      });

      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      expect(find.text('A expirar em breve'), findsOneWidget);
      expect(find.byKey(const ValueKey<String>('home_expiring_first_name')), findsOneWidget);
      final first =
          tester.widget<Text>(find.byKey(const ValueKey<String>('home_expiring_first_name')));
      expect(first.data, 'Sooner');
    });

    testWidgets('Tapping expiring foods card invokes onOpenPantryTab', (WidgetTester tester) async {
      await fakeFirestore.collection('users').doc('user-1').collection('foods').add({
        'name_pt': 'A',
        'expiryDate': '01/06/2026',
      });
      var opened = false;
      await tester.pumpWidget(createWidgetUnderTest(onOpenPantry: () => opened = true));
      await tester.pumpAndSettle();

      final ink = find.byKey(const ValueKey<String>('home_expiring_foods_ink'));
      await tester.ensureVisible(ink);
      await tester.tap(ink);
      await tester.pump();
      expect(opened, isTrue);
    });

    testWidgets('Initial state shows scan tile and ingredient search', (WidgetTester tester) async {
      await tester.pumpWidget(createWidgetUnderTest());

      expect(find.text('Ler código de barras'), findsOneWidget);
      expect(find.byKey(const ValueKey('ingredient_search_field')), findsOneWidget);
      expect(find.byKey(const ValueKey('barcode_entry_field')), findsOneWidget);
    });

    testWidgets('API Success with Match shows product details and allows adding', (WidgetTester tester) async {
      final product = Product()
        ..barcode = '123'
        ..productName = 'Leite'
        ..brands = 'Mimosa'
        ..expirationDate = '12/12/2024';

      final result = ProductResultV3();
      result.status = ProductResultV3.statusSuccess;
      result.product = product;

      when(mockApiService.getProduct(any, configuration: anyNamed('configuration')))
          .thenAnswer((_) async => result);

      await tester.pumpWidget(createWidgetUnderTest());

      await tester.enterText(find.byKey(const ValueKey('barcode_entry_field')), '123');
      await tester.tap(find.byKey(const ValueKey('barcode_lookup_submit')));
      await tester.pumpAndSettle();

      expect(find.textContaining('Leite'), findsWidgets);
      expect(find.textContaining('Milk'), findsWidgets);
      expect(find.text('Marca'), findsOneWidget);
      expect(find.text('Qtd. na embalagem'), findsOneWidget);
      expect(find.text('Unidades'), findsOneWidget);
      expect(find.text('12/12/2024'), findsOneWidget);
    });

    testWidgets('API Success with no Ingredient Match shows warning', (WidgetTester tester) async {
      final product = Product()
        ..barcode = '999'
        ..productName = 'Unrecognized Product';

      final result = ProductResultV3();
      result.status = ProductResultV3.statusSuccess;
      result.product = product;

      when(mockIngredientService.loadBundledCatalog()).thenAnswer((_) async => []);
      when(mockIngredientService.watchIngredientTypes(userId: anyNamed('userId'))).thenAnswer((_) => Stream.value([]));

      when(mockApiService.getProduct(any, configuration: anyNamed('configuration')))
          .thenAnswer((_) async => result);

      await tester.pumpWidget(createWidgetUnderTest());

      await tester.enterText(find.byKey(const ValueKey('barcode_entry_field')), '999');
      await tester.tap(find.byKey(const ValueKey('barcode_lookup_submit')));
      await tester.pumpAndSettle();

      expect(find.textContaining('Escolhe o ingrediente na pesquisa no topo'), findsOneWidget);
    });

    testWidgets('API Failure shows Unrecognized Barcode message', (WidgetTester tester) async {
      final result = ProductResultV3();
      result.status = ProductResultV3.statusFailure;

      when(mockApiService.getProduct(any, configuration: anyNamed('configuration')))
          .thenAnswer((_) async => result);

      await tester.pumpWidget(createWidgetUnderTest());

      await tester.enterText(find.byKey(const ValueKey('barcode_entry_field')), '000');
      await tester.tap(find.byKey(const ValueKey('barcode_lookup_submit')));
      await tester.pumpAndSettle();

      expect(find.text('Código de barras não reconhecido'), findsOneWidget);
    });

    testWidgets('Network Error shows Error Message', (WidgetTester tester) async {
      when(mockApiService.getProduct(any, configuration: anyNamed('configuration')))
          .thenThrow(TimeoutException('Timeout'));

      await tester.pumpWidget(createWidgetUnderTest());

      await tester.enterText(find.byKey(const ValueKey('barcode_entry_field')), '000');
      await tester.tap(find.byKey(const ValueKey('barcode_lookup_submit')));
      await tester.pumpAndSettle();

      expect(find.text('Erro de ligação.'), findsOneWidget);
    });
  });
}
