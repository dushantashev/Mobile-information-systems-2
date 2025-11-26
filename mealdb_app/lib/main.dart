import 'package:flutter/material.dart';
import 'screens/categories_screen.dart';
import 'screens/meals_by_category_screen.dart';
import 'screens/meal_detail_screen.dart';

void main() {
  runApp(MealDbApp());
}

class MealDbApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Recipes (TheMealDB)',
      theme: ThemeData(
        primarySwatch: Colors.orange,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: CategoriesScreen(),
      routes: {
        MealsByCategoryScreen.routeName: (_) => MealsByCategoryScreen(),
        MealDetailScreen.routeName: (_) => MealDetailScreen(),
      },
    );
  }
}
