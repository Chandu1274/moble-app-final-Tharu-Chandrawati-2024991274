import 'package:flutter/material.dart';

import '../models/meal.dart';
import '../services/meal_api.dart';
import '../services/favorites_storage.dart';

class MealDetailScreen extends StatefulWidget {
  final String mealId;

  const MealDetailScreen({super.key, required this.mealId});

  @override
  State<MealDetailScreen> createState() => _MealDetailScreenState();
}

class _MealDetailScreenState extends State<MealDetailScreen> {
  final MealApi api = MealApi();
  final FavoritesStorage storage = FavoritesStorage();

  late Future<Meal> meal;
  bool isFavorite = false;

  @override
  void initState() {
    super.initState();
    meal = api.getMealDetails(widget.mealId);
    loadFavorite();
  }

  void loadFavorite() async {
    final favorites = await storage.getFavorites();

    if (mounted) {
      setState(() {
        isFavorite = favorites.contains(widget.mealId);
      });
    }
  }

  void toggleFavorite() async {
    if (isFavorite) {
      await storage.removeFavorite(widget.mealId);
    } else {
      await storage.addFavorite(widget.mealId);
    }

    if (mounted) {
      setState(() {
        isFavorite = !isFavorite;
      });
    }
  }

  void retryLoading() {
    setState(() {
      meal = api.getMealDetails(widget.mealId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Recipe Details'),
        backgroundColor: Colors.amber,
        actions: [
          IconButton(
            icon: Icon(
              isFavorite ? Icons.favorite : Icons.favorite_border,
              color: Colors.red,
            ),
            onPressed: toggleFavorite,
          ),
        ],
      ),
      body: FutureBuilder<Meal>(
        future: meal,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError || !snapshot.hasData) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 50, color: Colors.red),
                  const SizedBox(height: 12),
                  const Text('Failed to load recipe.'),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: retryLoading,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          final item = snapshot.data!;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Image.network(
                  item.image,
                  width: double.infinity,
                  height: 220,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return const SizedBox(
                      height: 220,
                      child: Center(child: Icon(Icons.broken_image, size: 50)),
                    );
                  },
                ),

                const SizedBox(height: 16),

                Text(
                  item.name,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                Text('Category: ${item.category}'),
                Text('Area: ${item.area}'),

                const SizedBox(height: 20),

                const Text(
                  'Ingredients',
                  style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
                ),

                ...item.ingredients.map(
                  (ingredient) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text('• $ingredient'),
                  ),
                ),

                const SizedBox(height: 20),

                const Text(
                  'Instructions',
                  style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 8),

                Text(item.instructions),
              ],
            ),
          );
        },
      ),
    );
  }
}
