import 'ingredient.dart';
import 'cooking_step.dart';

enum RecipeCategory { monMan, monCanh, monXao, monTrangMieng }

class Recipe {
  final String id;
  final String name;
  final String description;
  final RecipeCategory category;
  final List<Ingredient> ingredients;
  final List<CookingStep> steps;

  const Recipe({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.ingredients,
    required this.steps,
  });

  Recipe copyWith({
    String? name,
    String? description,
    RecipeCategory? category,
    List<Ingredient>? ingredients,
    List<CookingStep>? steps,
  }) {
    return Recipe(
      id: this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      category: category ?? this.category,
      ingredients: ingredients ?? this.ingredients,
      steps: steps ?? this.steps,
    );
  }
}
