import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/category.dart';
import '../models/meal.dart';

class ApiService {
  static const String base = 'https://www.themealdb.com/api/json/v1/1/';

  Future<List<Category>> fetchCategories() async {
    final url = Uri.parse(base + 'categories.php');
    final resp = await http.get(url);
    if (resp.statusCode == 200) {
      final data = json.decode(resp.body);
      final List list = data['categories'] ?? [];
      return list.map((e) => Category.fromJson(e)).toList();
    } else {
      throw Exception('Failed to load categories');
    }
  }

  Future<List<Meal>> fetchMealsByCategory(String category) async {
    final url = Uri.parse(base + 'filter.php?c=' + Uri.encodeComponent(category));
    final resp = await http.get(url);
    if (resp.statusCode == 200) {
      final data = json.decode(resp.body);
      final List list = data['meals'] ?? [];
      return list.map((e) => Meal.fromFilterJson(e)).toList();
    } else {
      throw Exception('Failed to load meals for category');
    }
  }

  Future<List<Meal>> searchMeals(String query) async {
    final url = Uri.parse(base + 'search.php?s=' + Uri.encodeComponent(query));
    final resp = await http.get(url);
    if (resp.statusCode == 200) {
      final data = json.decode(resp.body);
      final List? list = data['meals'];
      if (list == null) return [];
      return list.map((e) => Meal.fromLookupJson(e)).toList();
    } else {
      throw Exception('Failed to search meals');
    }
  }

  Future<Meal> fetchMealById(String id) async {
    final url = Uri.parse(base + 'lookup.php?i=' + Uri.encodeComponent(id));
    final resp = await http.get(url);
    if (resp.statusCode == 200) {
      final data = json.decode(resp.body);
      final List list = data['meals'] ?? [];
      if (list.isEmpty) throw Exception('Meal not found');
      return Meal.fromLookupJson(list[0]);
    } else {
      throw Exception('Failed to load meal');
    }
  }

  Future<Meal> fetchRandomMeal() async {
    final url = Uri.parse(base + 'random.php');
    final resp = await http.get(url);
    if (resp.statusCode == 200) {
      final data = json.decode(resp.body);
      final List list = data['meals'] ?? [];
      return Meal.fromLookupJson(list[0]);
    } else {
      throw Exception('Failed to load random meal');
    }
  }
}
