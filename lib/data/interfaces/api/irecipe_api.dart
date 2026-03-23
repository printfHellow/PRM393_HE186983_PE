import 'package:sqflite/sqflite.dart';
import '../../dtos/recipe_dto.dart';

abstract class IRecipeApi {
  Future<List<RecipeDto>> getAll();
  Future<RecipeDto?> getById(String id);
  Future<int> create(RecipeDto recipe, [DatabaseExecutor? txn]);
  Future<int> update(String id, RecipeDto recipe, [DatabaseExecutor? txn]);
  Future<int> delete(String id, [DatabaseExecutor? txn]);

  // Mối quan hệ với Mâm cỗ
  Future<List<RecipeDto>> getByFeastId(String feastId);
  Future<int> linkToFeast(String feastId, String recipeId, [DatabaseExecutor? txn]);
  Future<int> unlinkFromFeast(String feastId, String recipeId, [DatabaseExecutor? txn]);

  Future<void> seedDemoIfEmpty();
}
