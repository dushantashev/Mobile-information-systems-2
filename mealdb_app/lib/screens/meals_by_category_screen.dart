import 'package:flutter/material.dart';
import '../models/category.dart';
import '../services/api_service.dart';
import '../models/meal.dart';
import '../widgets/meal_card.dart';
import 'meal_detail_screen.dart';

class MealsByCategoryScreen extends StatefulWidget {
  static const routeName = '/meals-by-category';
  final String? category;

  MealsByCategoryScreen({Key? key, this.category}) : super(key: key);

  @override
  _MealsByCategoryScreenState createState() => _MealsByCategoryScreenState();
}

class _MealsByCategoryScreenState extends State<MealsByCategoryScreen> {
  final ApiService api = ApiService();
  List<Meal> meals = [];
  List<Meal> filtered = [];
  bool loading = true;
  final TextEditingController _search = TextEditingController();

  @override
  void initState() {
    super.initState();
    final cat = widget.category ?? (ModalRoute.of(context)?.settings.arguments as String? ?? '');
    WidgetsBinding.instance.addPostFrameCallback((_) { load(cat); });
  }

  void load(String category) async {
    try {
      final list = await api.fetchMealsByCategory(category);
      setState(() {
        meals = list;
        filtered = list;
        loading = false;
      });
    } catch (e) {
      setState(() => loading = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  void onSearch(String q) async {
    if (q.trim().isEmpty) {
      setState(() => filtered = meals);
      return;
    }
    try {
      final results = await api.searchMeals(q);
      setState(() {
        filtered = results.where((m) => m.thumb.isNotEmpty).where((m) => m.name.toLowerCase().contains(q.toLowerCase())).toList();
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Search failed')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final cat = widget.category ?? (ModalRoute.of(context)?.settings.arguments as String? ?? '');
    return Scaffold(
      appBar: AppBar(
        title: Text(cat.isEmpty ? 'Meals' : cat),
      ),
      body: loading
          ? Center(child: CircularProgressIndicator())
          : Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _search,
              decoration: InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Search meals in this category', border: OutlineInputBorder()),
              onChanged: onSearch,
            ),
          ),
          Expanded(
            child: GridView.builder(
              padding: EdgeInsets.all(8),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: 0.78, crossAxisSpacing: 8, mainAxisSpacing: 8),
              itemCount: filtered.length,
              itemBuilder: (ctx, i) {
                final m = filtered[i];
                return MealCard(
                  meal: m,
                  onTap: () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => MealDetailScreen(mealId: m.id)));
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
