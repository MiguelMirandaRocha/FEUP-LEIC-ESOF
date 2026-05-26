import 'dart:async';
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

  setUp(() {
    mockIngredientService = MockIngredientTypesService();
    mockApiService = MockBarcodeApiService();
    mockAuth = MockFirebaseAuth();
    mockUser = MockUser();

    // Default mock response for auth
    when(mockAuth.authStateChanges()).thenAnswer((_) => Stream.value(mockUser));
    when(mockUser.uid).thenReturn('user-1');

    // Default mock response for ingredient service
    when(mockIngredientService.loadBundledCatalog()).thenAnswer((_) async => [
          const IngredientType(id: '1', namePt: 'Leite', nameEn: 'Milk', tagId: 1, units: 'L'),
        ]);
    when(mockIngredientService.watchIngredientTypes(userId: anyNamed('userId'))).thenAnswer((_) => Stream.value([
          const IngredientType(id: '1', namePt: 'Leite', nameEn: 'Milk', tagId: 1, units: 'L'),
        ]));
  });

  Widget createWidgetUnderTest() {
    return MaterialApp(
      home: Scaffold(
        body: BarCode(
          ingredientTypesService: mockIngredientService,
          barcodeApiService: mockApiService,
          firebaseAuth: mockAuth,
          onEnterManually: () {},
        ),
      ),
    );
  }

  group('BarCode Scanner Tests', () {
    testWidgets('Initial state displays Open Scanner button and manual input', (WidgetTester tester) async {
      await tester.pumpWidget(createWidgetUnderTest());

      expect(find.text('Open Scanner'), findsOneWidget);
      expect(find.byType(TextField), findsOneWidget);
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

      await tester.enterText(find.byType(TextField).first, '123');
      await tester.tap(find.text('Search'));
      await tester.pumpAndSettle();

      expect(find.text('Review Product'), findsOneWidget);
      expect(find.textContaining('Leite'), findsOneWidget);
      expect(find.textContaining('Milk'), findsWidgets);
      expect(find.text('Brand'), findsOneWidget);
      expect(find.text('Package Size'), findsOneWidget);
      expect(find.text('Units'), findsOneWidget);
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

      await tester.enterText(find.byType(TextField).first, '999');
      await tester.tap(find.text('Search'));
      await tester.pumpAndSettle();

      expect(find.text('Por favor, selecione um ingrediente para continuar.'), findsOneWidget);
    });

    testWidgets('API Failure shows Unrecognized Barcode message', (WidgetTester tester) async {
      final result = ProductResultV3();
      result.status = ProductResultV3.statusFailure;

      when(mockApiService.getProduct(any, configuration: anyNamed('configuration')))
          .thenAnswer((_) async => result);

      await tester.pumpWidget(createWidgetUnderTest());

      await tester.enterText(find.byType(TextField).first, '000');
      await tester.tap(find.text('Search'));
      await tester.pumpAndSettle();

      expect(find.text('Unrecognized Barcode'), findsOneWidget);
      expect(find.text('Enter item Manually'), findsOneWidget);
    });

    testWidgets('Network Error shows Error Message', (WidgetTester tester) async {
      when(mockApiService.getProduct(any, configuration: anyNamed('configuration')))
          .thenThrow(TimeoutException('Timeout'));

      await tester.pumpWidget(createWidgetUnderTest());

      await tester.enterText(find.byType(TextField).first, '000');
      await tester.tap(find.text('Search'));
      await tester.pumpAndSettle();

      expect(find.text('Connection Error'), findsOneWidget);
    });
  });
}
