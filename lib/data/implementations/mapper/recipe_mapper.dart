import '../../../domain/entities/recipe.dart';
import '../../dtos/recipe_dto.dart';
import '../../interfaces/mapper/imapper.dart';
import 'ingredient_mapper.dart';
import 'cooking_step_mapper.dart';

class RecipeMapper implements Imapper<RecipeDto, Recipe> {
  final IngredientMapper _ingredientMapper = IngredientMapper();
  final CookingStepMapper _cookingStepMapper = CookingStepMapper();

  @override
  Recipe map(RecipeDto input) {
    return Recipe(
      id: input.id,
      name: input.name,
      description: input.description,
      category: RecipeCategory.values.firstWhere(
        (e) => e.toString().split('.').last == input.category,
        orElse: () => RecipeCategory.monMan,
      ),
      ingredients: input.ingredients
              ?.map((i) => _ingredientMapper.map(i))
              .toList() ??
          [],
      steps: input.steps
              ?.map((s) => _cookingStepMapper.map(s))
              .toList() ??
          [],
    );
  }
}
