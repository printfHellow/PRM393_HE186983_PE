import '../../../domain/entities/feast.dart';
import '../../dtos/feast_dto.dart';
import '../../interfaces/mapper/imapper.dart';
import 'recipe_mapper.dart';

class FeastMapper implements Imapper<FeastDto, Feast> {
  final RecipeMapper _recipeMapper = RecipeMapper();

  @override
  Feast map(FeastDto input) {
    return Feast(
      id: input.id,
      name: input.name,
      description: input.description,
      imageEmoji: input.imageEmoji,
      isFavorite: input.isFavorite == 1, // Chuyển int sang bool
      recipes: input.recipes
              ?.map((r) => _recipeMapper.map(r))
              .toList() ??
          [],
    );
  }
}
