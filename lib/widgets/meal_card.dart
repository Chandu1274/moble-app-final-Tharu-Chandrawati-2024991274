import 'package:flutter/material.dart';

import '../models/meal.dart';

class MealCard extends StatelessWidget {
  final Meal meal;
  final VoidCallback onTap;
  final VoidCallback? onFavorite;
  final bool isFavorite;

  const MealCard({
    super.key,
    required this.meal,
    required this.onTap,
    this.onFavorite,
    this.isFavorite = false,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(8),
      child: ListTile(
        leading: Image.network(
          meal.image,
          width: 65,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => const Icon(Icons.restaurant),
        ),
        title: Text(meal.name),
        subtitle: Text(meal.category),
        trailing: IconButton(
          icon: Icon(
            isFavorite ? Icons.favorite : Icons.favorite_border,
            color: Colors.red,
          ),
          onPressed: onFavorite,
        ),
        onTap: onTap,
      ),
    );
  }
}
