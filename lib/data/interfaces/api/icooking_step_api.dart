import 'package:sqflite/sqflite.dart';
import '../../dtos/cooking_step_dto.dart';

abstract class ICookingStepApi {
  Future<List<CookingStepDto>> getByRecipeId(String recipeId);
  Future<CookingStepDto?> getById(int id);
  Future<int> create(CookingStepDto step, [DatabaseExecutor? txn]);
  Future<int> update(int id, CookingStepDto step, [DatabaseExecutor? txn]);
  Future<int> delete(int id, [DatabaseExecutor? txn]);
  Future<int> deleteByRecipeId(String recipeId, [DatabaseExecutor? txn]);
}
