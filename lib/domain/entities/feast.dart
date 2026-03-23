import 'recipe.dart';

class Feast {
  final String id;
  final String name;
  final String description;
  final List<Recipe> recipes;
  final String imageEmoji;
  final bool isFavorite;

  const Feast({
    required this.id,
    required this.name,
    required this.description,
    required this.recipes,
    required this.imageEmoji,
    this.isFavorite = false,
  });

  // BUG FIX: Tính tổng thời gian thực từ các bước nấu có timer,
  // thay vì hardcode recipes.length * 30 phút/món
  int get totalTimeInMinutes => recipes
      .expand((r) => r.steps)
      .where((s) => s.timerMinutes != null)
      .fold(0, (sum, s) => sum + s.timerMinutes!);

  // Tổng số nguyên liệu trong mâm cỗ
  int get totalIngredients => recipes
      .fold(0, (sum, r) => sum + r.ingredients.length);

  Feast copyWith({
    String? name,
    String? description,
    List<Recipe>? recipes,
    String? imageEmoji,
    bool? isFavorite,
  }) {
    return Feast(
      id: id,
      name: name ?? this.name,
      description: description ?? this.description,
      recipes: recipes ?? this.recipes,
      imageEmoji: imageEmoji ?? this.imageEmoji,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }
}
