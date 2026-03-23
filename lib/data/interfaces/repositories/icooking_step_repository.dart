import '../../../domain/entities/cooking_step.dart';

abstract class ICookingStepRepository {
  Future<List<CookingStep>> getByRecipeId(String recipeId);
  Future<CookingStep> create(String recipeId, CookingStep step);
  Future<CookingStep> update(int id, CookingStep step);
  Future<void> delete(int id);
}
