import '../../../domain/entities/ingredient.dart';
import '../../dtos/ingredient_dto.dart';
import '../../interfaces/mapper/imapper.dart';

class IngredientMapper implements Imapper<IngredientDto, Ingredient> {
  @override
  Ingredient map(IngredientDto input) {
    return Ingredient(
      name: input.name,
      quantity: input.quantity,
      unit: input.unit,
    );
  }
}
