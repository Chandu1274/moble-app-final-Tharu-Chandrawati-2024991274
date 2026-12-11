import 'package:flutter/material.dart';

import '../models/meal.dart';
import '../services/meal_api.dart';
import '../services/favorites_storage.dart';
import 'meal_detail_screen.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  final FavoritesStorage storage = FavoritesStorage();
  final MealApi api = MealApi();

  late Future<List<Meal>> favorites;

  @override
  void initState() {
    super.initState();
    favorites = loadFavorites();
  }

  Future<List<Meal>> loadFavorites() async {
    final ids = await storage.getFavorites();
    List<Meal> meals = [];

    for (String id in ids) {
      try {
        final meal = await api.getMealDetails(id);
        meals.add(meal);
      } catch (e) {
        // Skip meals that cannot be loaded.
      }
    }

    return meals;
  }

  void refreshFavorites() {
    setState(() {
      favorites = loadFavorites();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Favorites'),
        backgroundColor: Colors.amber,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: refreshFavorites,
          ),
        ],
      ),
      body: FutureBuilder<List<Meal>>(
        future: favorites,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return const Center(child: Text('Could not load favorites.'));
          }

          final items = snapshot.data ?? [];

          if (items.isEmpty) {
            return const Center(child: Text('No favorite recipes yet.'));
          }

          return ListView.builder(
            itemCount: items.length,
            itemBuilder: (context, index) {
              final meal = items[index];

              return ListTile(
                leading: Image.network(
                  meal.image,
                  width: 60,
                  height: 60,
                  fit: BoxFit.cover,
                ),
                title: Text(meal.name),
                subtitle: Text(meal.category),
                trailing: const Icon(Icons.favorite, color: Colors.red),
                onTap: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => MealDetailScreen(mealId: meal.id),
                    ),
                  );
                  refreshFavorites();
                },
              );
            },
          );
        },
      ),
    );
  }
}
