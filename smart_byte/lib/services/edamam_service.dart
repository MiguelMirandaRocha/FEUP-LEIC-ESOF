import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../models/recipe.dart';

class EdamamService {
  static String get _appId => dotenv.isInitialized ? dotenv.env['EDAMAM_APP_ID'] ?? 'test_id' : 'test_id';
  static String get _appKey => dotenv.isInitialized ? dotenv.env['EDAMAM_APP_KEY'] ?? 'test_key' : 'test_key';
  static const String _baseUrl = 'https://api.edamam.com/api/recipes/v2';
  
  final http.Client client;
  
  EdamamService({http.Client? client}) : client = client ?? http.Client();

  Future<List<Recipe>> searchRecipes(String query) async {
    return _fetchRecipes('$_baseUrl?type=public&q=$query&app_id=$_appId&app_key=$_appKey');
  }

  Future<List<Recipe>> getFeatured() async {
    // arbitrary popular query for featured, e.g., 'healthy meals'
    return _fetchRecipes('$_baseUrl?type=public&q=healthy&app_id=$_appId&app_key=$_appKey&random=true');
  }

  Future<List<Recipe>> getAppetizers() async {
    return _fetchRecipes('$_baseUrl?type=public&dishType=Starter&app_id=$_appId&app_key=$_appKey&random=true');
  }

  Future<List<Recipe>> getQuickAndEasy() async {
    return _fetchRecipes('$_baseUrl?type=public&time=1-20&app_id=$_appId&app_key=$_appKey&random=true');
  }

  Future<List<Recipe>> _fetchRecipes(String url) async {
    try {
      final response = await client.get(
        Uri.parse(url),
        headers: {
          'Edamam-Account-User': _appId,
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        final List<dynamic> hits = data['hits'] ?? [];
        
        return hits.map((hit) {
          final recipeJson = hit['recipe'] as Map<String, dynamic>;
          return Recipe.fromJson(recipeJson);
        }).toList();
      } else {
        throw Exception('Failed to load recipes. Status code: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching recipes: $e');
    }
  }
}
