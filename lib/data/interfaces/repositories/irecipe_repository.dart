import '../../../domain/entities/recipe.dart';

abstract class IRecipeRepository {
  Future<void> seedDemoIfEmpty();
  
  Future<List<Recipe>> getAll();
  Future<Recipe?> getById(String id);
  Future<Recipe> create(Recipe recipe);
  Future<Recipe> update(String id, Recipe recipe);
  Future<void> delete(String id);
  
  // Nghiệp vụ liên kết
  Future<List<Recipe>> getByFeastId(String feastId);
  Future<void> linkToFeast(String feastId, String recipeId);
  Future<void> unlinkFromFeast(String feastId, String recipeId);
}
