import 'package:sqflite/sqflite.dart';
import '../../dtos/feast_dto.dart';
import '../../interfaces/api/ifeast_api.dart';
import '../local/app_database.dart';

class FeastApi implements IFeastApi {
  final AppDatabase database;

  FeastApi({required this.database});

  Future<DatabaseExecutor> _getExecutor([DatabaseExecutor? executor]) async {
    return executor ?? await database.db;
  }

  @override
  Future<int> create(FeastDto feast, [DatabaseExecutor? txn]) async {
    final db = await _getExecutor(txn);
    return await db.insert('feasts', feast.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  @override
  Future<int> delete(String id) async {
    final db = await _getExecutor();
    return await db.delete('feasts', where: 'id = ?', whereArgs: [id]);
  }

  @override
  Future<List<FeastDto>> getAll() async {
    final db = await _getExecutor();
    final List<Map<String, dynamic>> maps = await db.query('feasts');
    return maps.map((map) => FeastDto.fromMap(map)).toList();
  }

  @override
  Future<FeastDto?> getById(String id, [DatabaseExecutor? txn]) async {
    final db = await _getExecutor(txn);
    final List<Map<String, dynamic>> maps = await db.query(
      'feasts',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return FeastDto.fromMap(maps.first);
  }

  @override
  Future<int> update(String id, FeastDto feast, [DatabaseExecutor? txn]) async {
    final db = await _getExecutor(txn);
    return await db.update(
      'feasts',
      feast.toMap(),
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  @override
  Future<void> seedDemoIfEmpty() async {
    final db = await database.db;
    final count = Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM feasts'));
    if ((count ?? 0) > 0) return;

    // Seed feasts và recipes trong cùng một transaction để tránh FOREIGN KEY violation
    await db.transaction((txn) async {
      await txn.insert('feasts', {
        'id': 'f1',
        'name': 'Mâm Cỗ Tết Truyền Thống',
        'description': 'Mâm cỗ đầy đủ các món đặc trưng ngày Tết miền Bắc.',
        'image_emoji': '🧧',
        'is_favorite': 0,
      }, conflictAlgorithm: ConflictAlgorithm.ignore);
      await txn.insert('feasts', {
        'id': 'f2',
        'name': 'Mâm Cỗ Giỗ Gia Tiên',
        'description': 'Mâm cỗ thanh tịnh, thành kính.',
        'image_emoji': '🕯️',
        'is_favorite': 0,
      }, conflictAlgorithm: ConflictAlgorithm.ignore);
    });
  }
}
