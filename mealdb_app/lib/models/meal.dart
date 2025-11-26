class Meal {
  final String id;
  final String name;
  final String category;
  final String area;
  final String instructions;
  final String thumb;
  final String youtube;
  final Map<String, String> ingredients;

  Meal({
    required this.id,
    required this.name,
    required this.category,
    required this.area,
    required this.instructions,
    required this.thumb,
    required this.youtube,
    required this.ingredients,
  });

  factory Meal.fromLookupJson(Map<String, dynamic> json) {
    Map<String, String> ingr = {};
    for (int i = 1; i <= 20; i++) {
      final ing = json['strIngredient\\$i'];
      final measure = json['strMeasure\\$i'];
      if (ing != null && ing.toString().trim().isNotEmpty) {
        ingr[ing.toString()] = measure?.toString() ?? '';
      }
    }

    return Meal(
      id: json['idMeal'] ?? '',
      name: json['strMeal'] ?? '',
      category: json['strCategory'] ?? '',
      area: json['strArea'] ?? '',
      instructions: json['strInstructions'] ?? '',
      thumb: json['strMealThumb'] ?? '',
      youtube: json['strYoutube'] ?? '',
      ingredients: ingr,
    );
  }

  factory Meal.fromFilterJson(Map<String, dynamic> json) {
    return Meal(
      id: json['idMeal'] ?? '',
      name: json['strMeal'] ?? '',
      category: '',
      area: '',
      instructions: '',
      thumb: json['strMealThumb'] ?? '',
      youtube: '',
      ingredients: {},
    );
  }
}
