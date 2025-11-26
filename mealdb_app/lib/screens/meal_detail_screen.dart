import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/meal.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:url_launcher/url_launcher.dart';

class MealDetailScreen extends StatefulWidget {
  static const routeName = '/meal-detail';
  final String? mealId;

  MealDetailScreen({Key? key, this.mealId}) : super(key: key);

  @override
  _MealDetailScreenState createState() => _MealDetailScreenState();
}

class _MealDetailScreenState extends State<MealDetailScreen> {
  final ApiService api = ApiService();
  Meal? meal;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    final id = widget.mealId ?? (ModalRoute.of(context)?.settings.arguments as String? ?? '');
    WidgetsBinding.instance.addPostFrameCallback((_) { load(id); });
  }

  void load(String id) async {
    if (id.isEmpty) {
      setState(() => loading = false);
      return;
    }
    try {
      final m = await api.fetchMealById(id);
      setState(() { meal = m; loading = false; });
    } catch (e) {
      setState(() => loading = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to load meal')));
    }
  }

  void _openYoutube(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Cannot open link')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(meal?.name ?? 'Recipe'),
      ),
      body: loading
          ? Center(child: CircularProgressIndicator())
          : meal == null
          ? Center(child: Text('Meal not found'))
          : SingleChildScrollView(
        padding: EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CachedNetworkImage(imageUrl: meal!.thumb, height: 220, width: double.infinity, fit: BoxFit.cover),
            SizedBox(height: 12),
            Text(meal!.name, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            SizedBox(height: 6),
            if (meal!.category.isNotEmpty) Text('Category: ' + meal!.category),
            if (meal!.area.isNotEmpty) Text('Area: ' + meal!.area),
            SizedBox(height: 12),
            Text('Ingredients', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            SizedBox(height: 6),
            ...meal!.ingredients.entries.map((e) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 2.0),
              child: Text('- ' + e.key + ' • ' + (e.value.isEmpty ? '' : e.value)),
            )),
            SizedBox(height: 12),
            Text('Instructions', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            SizedBox(height: 6),
            Text(meal!.instructions),
            SizedBox(height: 12),
            if (meal!.youtube.isNotEmpty) ...[
              Text('YouTube', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              SizedBox(height: 6),
              GestureDetector(
                onTap: () => _openYoutube(meal!.youtube),
                child: Text(meal!.youtube, style: TextStyle(color: Colors.blue)),
              )
            ]
          ],
        ),
      ),
    );
  }
}
