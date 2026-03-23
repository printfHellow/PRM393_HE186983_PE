import 'package:sqflite/sqflite.dart';
import '../../dtos/ingredient_dto.dart';
import '../../interfaces/api/iingredient_api.dart';
import '../local/app_database.dart';

class IngredientApi implements IIngredientApi {
  final AppDatabase database;

  IngredientApi({required this.database});

  Future<DatabaseExecutor> _getExecutor([DatabaseExecutor? executor]) async {
    return executor ?? await database.db;
  }

  @override
  Future<int> create(IngredientDto ingredient, [DatabaseExecutor? txn]) async {
    final db = await _getExecutor(txn);
    return await db.insert('ingredients', ingredient.toMap());
  }

  @override
  Future<int> delete(int id, [DatabaseExecutor? txn]) async {
    final db = await _getExecutor(txn);
    return await db.delete('ingredients', where: 'id = ?', whereArgs: [id]);
  }

  @override
  Future<int> deleteByRecipeId(String recipeId, [DatabaseExecutor? txn]) async {
    final db = await _getExecutor(txn);
    return await db.delete('ingredients', where: 'recipe_id = ?', whereArgs: [recipeId]);
  }

  @override
  Future<List<IngredientDto>> getByRecipeId(String recipeId) async {
    final db = await _getExecutor();
    final List<Map<String, dynamic>> maps = await db.query(
      'ingredients',
      where: 'recipe_id = ?',
      whereArgs: [recipeId],
    );
    return maps.map((map) => IngredientDto.fromMap(map)).toList();
  }

  @override
  Future<IngredientDto?> getById(int id) async {
    final db = await _getExecutor();
    final maps = await db.query(
      'ingredients',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return IngredientDto.fromMap(maps.first);
  }

  @override
  Future<int> update(int id, IngredientDto ingredient, [DatabaseExecutor? txn]) async {
    final db = await _getExecutor(txn);
    return await db.update(
      'ingredients',
      ingredient.toMap(),
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
