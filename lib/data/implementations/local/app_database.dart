import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class AppDatabase {
  AppDatabase._();
  static final AppDatabase instance = AppDatabase._();

  Database? _db;

  Future<Database> get db async {
    if (_db != null) return _db!;
    _db = await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'mam_co_pro.db');

    return openDatabase(
      path,
      version: 1,
      onCreate: (Database db, int version) async {
        // --- Tầng 1: Quản lý Mâm cỗ (Feasts) ---
        await db.execute('''
          CREATE TABLE feasts (
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            description TEXT NOT NULL,
            image_emoji TEXT NOT NULL,
            is_favorite INTEGER NOT NULL DEFAULT 0
          );
        ''');

        // --- Tầng 2: Quản lý Món ăn (Recipes) ---
        await db.execute('''
          CREATE TABLE recipes (
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            description TEXT NOT NULL,
            category TEXT NOT NULL
          );
        ''');

        // Bảng trung gian Mâm cỗ - Món ăn
        await db.execute('''
          CREATE TABLE feast_recipes (
            feast_id TEXT,
            recipe_id TEXT,
            FOREIGN KEY (feast_id) REFERENCES feasts (id) ON DELETE CASCADE,
            FOREIGN KEY (recipe_id) REFERENCES recipes (id) ON DELETE CASCADE,
            PRIMARY KEY (feast_id, recipe_id)
          );
        ''');

        // --- Tầng 3: Chi tiết Món ăn (Ingredients & Steps) ---
        await db.execute('''
          CREATE TABLE ingredients (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            recipe_id TEXT,
            name TEXT NOT NULL,
            quantity REAL NOT NULL,
            unit TEXT NOT NULL,
            FOREIGN KEY (recipe_id) REFERENCES recipes (id) ON DELETE CASCADE
          );
        ''');

        await db.execute('''
          CREATE TABLE cooking_steps (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            recipe_id TEXT,
            description TEXT NOT NULL,
            timer_minutes INTEGER,
            FOREIGN KEY (recipe_id) REFERENCES recipes (id) ON DELETE CASCADE
          );
        ''');

        // --- Tầng 4: Tiện ích (Shopping & Notes) ---
        await db.execute('''
          CREATE TABLE shopping_items (
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            quantity REAL NOT NULL,
            unit TEXT NOT NULL,
            feast_name TEXT NOT NULL,
            is_checked INTEGER NOT NULL
          );
        ''');

        await db.execute('''
          CREATE TABLE personal_notes (
            id TEXT PRIMARY KEY,
            feast_id TEXT,
            content TEXT NOT NULL,
            is_heirloom INTEGER NOT NULL,
            created_at TEXT NOT NULL,
            FOREIGN KEY (feast_id) REFERENCES feasts (id) ON DELETE CASCADE
          );
        ''');

        // --- Tầng 5: Cài đặt ứng dụng (App Settings) ---
        // Dùng để lưu trạng thái onboarding và các setting khác
        // thay thế cho SharedPreferences — không cần thêm package mới
        await db.execute('''
          CREATE TABLE app_settings (
            key TEXT PRIMARY KEY,
            value TEXT NOT NULL
          );
        ''');
      },
    );
  }

  // Đọc một setting theo key
  Future<String?> getSetting(String key) async {
    final database = await db;
    final maps = await database.query(
      'app_settings',
      where: 'key = ?',
      whereArgs: [key],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return maps.first['value'] as String?;
  }

  // Ghi một setting
  Future<void> setSetting(String key, String value) async {
    final database = await db;
    await database.insert(
      'app_settings',
      {'key': key, 'value': value},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
}
