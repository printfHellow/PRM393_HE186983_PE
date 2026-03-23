import 'package:sqflite/sqflite.dart';
import '../../dtos/ingredient_dto.dart';

abstract class IIngredientApi {
  Future<List<IngredientDto>> getByRecipeId(String recipeId);
  Future<IngredientDto?> getById(int id);
  Future<int> create(IngredientDto ingredient, [DatabaseExecutor? txn]);
  Future<int> update(int id, IngredientDto ingredient, [DatabaseExecutor? txn]);
  Future<int> delete(int id, [DatabaseExecutor? txn]);
  Future<int> deleteByRecipeId(String recipeId, [DatabaseExecutor? txn]);
}
