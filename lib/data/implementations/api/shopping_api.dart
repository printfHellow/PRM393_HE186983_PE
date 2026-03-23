import '../../dtos/shopping_item_dto.dart';
import '../../interfaces/api/ishopping_api.dart';
import '../local/app_database.dart';

class ShoppingApi implements IShoppingApi {
  final AppDatabase database;

  ShoppingApi({required this.database});

  @override
  Future<List<ShoppingItemDto>> getAll() async {
    final db = await database.db;
    final List<Map<String, dynamic>> maps = await db.query('shopping_items');
    return maps.map((map) => ShoppingItemDto.fromMap(map)).toList();
  }

  @override
  Future<ShoppingItemDto?> getById(String id) async {
    final db = await database.db;
    final maps = await db.query('shopping_items', where: 'id = ?', whereArgs: [id], limit: 1);
    if (maps.isEmpty) return null;
    return ShoppingItemDto.fromMap(maps.first);
  }

  @override
  Future<int> create(ShoppingItemDto item) async {
    final db = await database.db;
    return await db.insert('shopping_items', item.toMap());
  }

  @override
  Future<int> update(String id, ShoppingItemDto item) async {
    final db = await database.db;
    return await db.update(
      'shopping_items',
      item.toMap(),
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  @override
  Future<int> delete(String id) async {
    final db = await database.db;
    return await db.delete('shopping_items', where: 'id = ?', whereArgs: [id]);
  }

  @override
  Future<int> toggleStatus(String id, bool isChecked) async {
    final db = await database.db;
    return await db.update(
      'shopping_items',
      {'is_checked': isChecked ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  @override
  Future<void> clearAll() async {
    final db = await database.db;
    await db.delete('shopping_items');
  }

  @override
  Future<bool> getHasSeeded() async {
    final value = await database.getSetting('shopping_list_seeded');
    return value == 'true';
  }

  @override
  Future<void> setHasSeeded(bool value) async {
    await database.setSetting('shopping_list_seeded', value.toString());
  }
}
