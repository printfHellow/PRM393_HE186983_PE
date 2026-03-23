import 'package:sqflite/sqflite.dart';
import '../../dtos/recipe_dto.dart';
import '../../interfaces/api/irecipe_api.dart';
import '../local/app_database.dart';

class RecipeApi implements IRecipeApi {
  final AppDatabase database;

  RecipeApi({required this.database});

  Future<DatabaseExecutor> _getExecutor([DatabaseExecutor? executor]) async {
    return executor ?? await database.db;
  }

  @override
  Future<List<RecipeDto>> getAll() async {
    final db = await _getExecutor();
    final List<Map<String, dynamic>> maps = await db.query('recipes');
    return maps.map((map) => RecipeDto.fromMap(map)).toList();
  }

  @override
  Future<RecipeDto?> getById(String id) async {
    final db = await _getExecutor();
    final List<Map<String, dynamic>> maps = await db.query(
      'recipes',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return RecipeDto.fromMap(maps.first);
  }

  @override
  Future<int> create(RecipeDto recipe, [DatabaseExecutor? txn]) async {
    final db = await _getExecutor(txn);
    return await db.insert('recipes', recipe.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  @override
  Future<int> delete(String id, [DatabaseExecutor? txn]) async {
    final db = await _getExecutor(txn);
    return await db.delete('recipes', where: 'id = ?', whereArgs: [id]);
  }

  @override
  Future<List<RecipeDto>> getByFeastId(String feastId) async {
    final db = await _getExecutor();
    final List<Map<String, dynamic>> maps = await db.rawQuery('''
      SELECT recipes.* FROM recipes
      INNER JOIN feast_recipes ON recipes.id = feast_recipes.recipe_id
      WHERE feast_recipes.feast_id = ?
    ''', [feastId]);
    return maps.map((map) => RecipeDto.fromMap(map)).toList();
  }

  @override
  Future<int> linkToFeast(String feastId, String recipeId, [DatabaseExecutor? txn]) async {
    final db = await _getExecutor(txn);
    return await db.insert(
      'feast_recipes',
      {'feast_id': feastId, 'recipe_id': recipeId},
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  @override
  Future<int> unlinkFromFeast(String feastId, String recipeId, [DatabaseExecutor? txn]) async {
    final db = await _getExecutor(txn);
    return await db.delete(
      'feast_recipes',
      where: 'feast_id = ? AND recipe_id = ?',
      whereArgs: [feastId, recipeId],
    );
  }

  @override
  Future<int> update(String id, RecipeDto recipe, [DatabaseExecutor? txn]) async {
    final db = await _getExecutor(txn);
    return await db.update('recipes', recipe.toMap(), where: 'id = ?', whereArgs: [id]);
  }

  @override
  Future<void> seedDemoIfEmpty() async {
    final db = await database.db;
    final count = Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM recipes'));
    if ((count ?? 0) > 0) return;

    final demoRecipes = [
      {'id': 'r1', 'name': 'Thịt kho tàu', 'description': 'Món chính đậm đà', 'category': 'monMan'},
      {'id': 'r2', 'name': 'Canh chua', 'description': 'Món canh thanh mát', 'category': 'monCanh'},
      {'id': 'r3', 'name': 'Rau muống xào tỏi', 'description': 'Món xào giòn ngon', 'category': 'monXao'},
    ];

    await db.transaction((txn) async {
      for (var r in demoRecipes) {
        await txn.insert('recipes', r, conflictAlgorithm: ConflictAlgorithm.ignore);
      }
      await txn.insert('ingredients', {'recipe_id': 'r1', 'name': 'Thịt ba chỉ', 'quantity': 500, 'unit': 'g'});
      await txn.insert('ingredients', {'recipe_id': 'r1', 'name': 'Trứng vịt', 'quantity': 5, 'unit': 'quả'});
      await txn.insert('cooking_steps', {'recipe_id': 'r1', 'description': 'Ướp thịt với nước mắm, đường, hành tím', 'timer_minutes': 30});
      await txn.insert('cooking_steps', {'recipe_id': 'r1', 'description': 'Kho thịt với nước dừa cho đến khi mềm', 'timer_minutes': 60});
      await txn.insert('feast_recipes', {'feast_id': 'f1', 'recipe_id': 'r1'}, conflictAlgorithm: ConflictAlgorithm.ignore);
      await txn.insert('feast_recipes', {'feast_id': 'f1', 'recipe_id': 'r2'}, conflictAlgorithm: ConflictAlgorithm.ignore);
      await txn.insert('feast_recipes', {'feast_id': 'f1', 'recipe_id': 'r3'}, conflictAlgorithm: ConflictAlgorithm.ignore);
      await txn.insert('feast_recipes', {'feast_id': 'f2', 'recipe_id': 'r1'}, conflictAlgorithm: ConflictAlgorithm.ignore);
      await txn.insert('feast_recipes', {'feast_id': 'f2', 'recipe_id': 'r3'}, conflictAlgorithm: ConflictAlgorithm.ignore);
    });
  }
}
