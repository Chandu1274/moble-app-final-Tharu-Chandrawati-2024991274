import 'package:flutter/material.dart';

import '../models/meal.dart';
import '../services/meal_api.dart';
import '../widgets/meal_card.dart';
import 'meal_detail_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final MealApi api = MealApi();
  final TextEditingController controller = TextEditingController();

  List<Meal> meals = [];
  bool isLoading = false;
  bool searched = false;
  String error = '';

  Future<void> searchMeals() async {
    if (controller.text.trim().isEmpty) {
      setState(() {
        error = 'Please enter a recipe name.';
        searched = false;
        meals = [];
      });
      return;
    }

    setState(() {
      isLoading = true;
      searched = true;
      error = '';
      meals = [];
    });

    try {
      final results = await api.searchMeals(controller.text.trim());

      if (!mounted) return;

      setState(() {
        meals = results;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        error = 'Something went wrong. Please try again.';
        isLoading = false;
      });
    }
  }

  void clearSearch() {
    controller.clear();

    setState(() {
      meals = [];
      searched = false;
      error = '';
      isLoading = false;
    });
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Search Recipes')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: controller,
              onSubmitted: (_) => searchMeals(),
              decoration: InputDecoration(
                hintText: 'Search meals...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: clearSearch,
                ),
                border: const OutlineInputBorder(),
              ),
            ),
          ),

          ElevatedButton(
            onPressed: isLoading ? null : searchMeals,
            child: const Text('Search'),
          ),

          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : error.isNotEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(error),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: searchMeals,
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  )
                : !searched
                ? const Center(child: Text('Search for a recipe'))
                : meals.isEmpty
                ? const Center(child: Text('No recipes found.'))
                : ListView.builder(
                    itemCount: meals.length,
                    itemBuilder: (context, index) {
                      final meal = meals[index];

                      return MealCard(
                        meal: meal,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => MealDetailScreen(mealId: meal.id),
                            ),
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
