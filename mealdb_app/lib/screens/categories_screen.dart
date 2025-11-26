import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/category.dart';
import '../widgets/category_card.dart';
import 'meals_by_category_screen.dart';
import 'meal_detail_screen.dart';
import '../models/meal.dart';

class CategoriesScreen extends StatefulWidget {
  @override
  _CategoriesScreenState createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  final ApiService api = ApiService();
  List<Category> categories = [];
  List<Category> filtered = [];
  bool loading = true;
  final TextEditingController _search = TextEditingController();

  @override
  void initState() {
    super.initState();
    load();
  }

  void load() async {
    try {
      final list = await api.fetchCategories();
      setState(() {
        categories = list;
        filtered = list;
        loading = false;
      });
    } catch (e) {
      setState(() => loading = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  void onSearch(String q) {
    final ql = q.toLowerCase();
    setState(() {
      filtered = categories.where((c) => c.name.toLowerCase().contains(ql) || c.description.toLowerCase().contains(ql)).toList();
    });
  }

  void openRandom() async {
    try {
      final meal = await api.fetchRandomMeal();
      Navigator.push(context, MaterialPageRoute(builder: (_) => MealDetailScreen(mealId: meal.id)));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to load random meal')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Categories'),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: TextButton(
              onPressed: openRandom,
              style: TextButton.styleFrom(
                backgroundColor: Colors.black,
                foregroundColor: Colors.white,
              ),
              child: Text('Random recipe'),
            ),
          ),
        ],
      ),




    body: loading
          ? Center(child: CircularProgressIndicator())
          : Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _search,
              decoration: InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Search categories', border: OutlineInputBorder()),
              onChanged: onSearch,
            ),
          ),
          Expanded(
            child: GridView.builder(
              padding: EdgeInsets.all(8),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: 0.78, crossAxisSpacing: 8, mainAxisSpacing: 8),
              itemCount: filtered.length,
              itemBuilder: (ctx, i) {
                final c = filtered[i];
                return CategoryCard(
                  category: c,
                  onTap: () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => MealsByCategoryScreen(category: c.name)));
                  },
                );
              },
            ),
          )
        ],
      ),
    );
  }
}
