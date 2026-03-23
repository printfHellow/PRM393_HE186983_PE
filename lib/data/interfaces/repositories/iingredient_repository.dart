import '../../../domain/entities/ingredient.dart';

abstract class IIngredientRepository {
  Future<List<Ingredient>> getByRecipeId(String recipeId);
  Future<Ingredient?> getById(int id);
  Future<Ingredient> create(String recipeId, Ingredient ingredient);
  Future<Ingredient> update(int id, Ingredient ingredient);
  Future<void> delete(int id);
}
