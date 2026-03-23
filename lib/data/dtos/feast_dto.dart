import 'recipe_dto.dart';

class FeastDto {
  final String id;
  final String name;
  final String description;
  final String imageEmoji;
  final int isFavorite; // Thêm trường này
  final List<RecipeDto>? recipes;

  FeastDto({
    required this.id,
    required this.name,
    required this.description,
    required this.imageEmoji,
    this.isFavorite = 0,
    this.recipes,
  });

  factory FeastDto.fromMap(Map<String, dynamic> map, {List<RecipeDto>? recipes}) {
    return FeastDto(
      id: map['id'] as String,
      name: map['name'] as String,
      description: map['description'] as String,
      imageEmoji: map['image_emoji'] as String,
      isFavorite: map['is_favorite'] as int? ?? 0,
      recipes: recipes,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'image_emoji': imageEmoji,
      'is_favorite': isFavorite,
    };
  }
}
