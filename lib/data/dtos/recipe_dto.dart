import 'ingredient_dto.dart';
import 'cooking_step_dto.dart';

class RecipeDto {
  final String id;
  final String name;
  final String description;
  final String category; // Lưu String để đồng nhất với SQLite
  final List<IngredientDto>? ingredients;
  final List<CookingStepDto>? steps;

  RecipeDto({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    this.ingredients,
    this.steps,
  });

  // Chuyển từ Map (SQLite) sang DTO
  factory RecipeDto.fromMap(
    Map<String, dynamic> map, {
    List<IngredientDto>? ingredients,
    List<CookingStepDto>? steps,
  }) {
    return RecipeDto(
      id: map['id'] as String,
      name: map['name'] as String,
      description: map['description'] as String,
      category: map['category'] as String,
      ingredients: ingredients,
      steps: steps,
    );
  }

  // Chuyển từ DTO sang Map để lưu vào SQLite
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'category': category,
    };
  }
}
