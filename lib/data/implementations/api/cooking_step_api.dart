import 'package:sqflite/sqflite.dart';
import '../../dtos/cooking_step_dto.dart';
import '../../interfaces/api/icooking_step_api.dart';
import '../local/app_database.dart';

class CookingStepApi implements ICookingStepApi {
  final AppDatabase database;

  CookingStepApi({required this.database});

  Future<DatabaseExecutor> _getExecutor([DatabaseExecutor? executor]) async {
    return executor ?? await database.db;
  }

  @override
  Future<int> create(CookingStepDto step, [DatabaseExecutor? txn]) async {
    final db = await _getExecutor(txn);
    return await db.insert('cooking_steps', step.toMap());
  }

  @override
  Future<int> delete(int id, [DatabaseExecutor? txn]) async {
    final db = await _getExecutor(txn);
    return await db.delete('cooking_steps', where: 'id = ?', whereArgs: [id]);
  }

  @override
  Future<int> deleteByRecipeId(String recipeId, [DatabaseExecutor? txn]) async {
    final db = await _getExecutor(txn);
    return await db.delete('cooking_steps', where: 'recipe_id = ?', whereArgs: [recipeId]);
  }

  @override
  Future<List<CookingStepDto>> getByRecipeId(String recipeId) async {
    final db = await _getExecutor();
    final List<Map<String, dynamic>> maps = await db.query(
      'cooking_steps',
      where: 'recipe_id = ?',
      whereArgs: [recipeId],
    );
    return maps.map((map) => CookingStepDto.fromMap(map)).toList();
  }

  @override
  Future<CookingStepDto?> getById(int id) async {
    final db = await _getExecutor();
    final List<Map<String, dynamic>> maps = await db.query(
      'cooking_steps',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return CookingStepDto.fromMap(maps.first);
  }

  @override
  Future<int> update(int id, CookingStepDto step, [DatabaseExecutor? txn]) async {
    final db = await _getExecutor(txn);
    return await db.update(
      'cooking_steps',
      step.toMap(),
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
