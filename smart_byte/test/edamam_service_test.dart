import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:smart_byte/models/recipe.dart';
import 'package:smart_byte/services/edamam_service.dart';

@GenerateNiceMocks([MockSpec<http.Client>()])
import 'edamam_service_test.mocks.dart';

void main() {
  group('EdamamService Integration Tests', () {
    late MockClient mockClient;
    late EdamamService edamamService;

    setUp(() {
      mockClient = MockClient();
      edamamService = EdamamService(client: mockClient);
    });

    test('searchRecipes returns list of recipes on success', () async {
      const query = 'chicken';
      final responseBody = {
        'hits': [
          {
            'recipe': {
              'label': 'Chicken Soup',
              'image': '...',
              'source': '...',
              'url': '...',
              'ingredientLines': [],
              'calories': 100,
              'totalTime': 20
            }
          }
        ]
      };

      when(mockClient.get(any, headers: anyNamed('headers'))).thenAnswer(
          (_) async => http.Response(jsonEncode(responseBody), 200));

      final recipes = await edamamService.searchRecipes(query);

      expect(recipes.length, 1);
      expect(recipes.first.label, 'Chicken Soup');
    });

    test('searchRecipes handles empty response', () async {
      when(mockClient.get(any, headers: anyNamed('headers'))).thenAnswer(
          (_) async => http.Response('{"hits": []}', 200));

      final recipes = await edamamService.searchRecipes('unknown');

      expect(recipes, isEmpty);
    });

    test('searchRecipes throws exception on non-200 status code', () async {
      when(mockClient.get(any, headers: anyNamed('headers'))).thenAnswer(
          (_) async => http.Response('Not Found', 404));

      expect(() => edamamService.searchRecipes('query'), throwsException);
    });
  });
}
