import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/food_item.dart';
import '../models/food_category.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('eat_what.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE categories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        emoji TEXT NOT NULL,
        color INTEGER NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE food_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        category_id INTEGER NOT NULL,
        quantity REAL NOT NULL DEFAULT 1,
        unit TEXT NOT NULL DEFAULT '个',
        expiry_date TEXT,
        purchase_date TEXT NOT NULL,
        notes TEXT DEFAULT '',
        is_consumed INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL,
        FOREIGN KEY (category_id) REFERENCES categories (id)
      )
    ''');

    final categories = FoodCategory.defaults();
    for (final cat in categories) {
      await db.insert('categories', cat.toMap()..remove('id'));
    }
  }

  Future<List<FoodCategory>> getCategories() async {
    final db = await database;
    final maps = await db.query('categories');
    return maps.map((m) => FoodCategory.fromMap(m)).toList();
  }

  Future<void> insertFoodItem(FoodItem item) async {
    final db = await database;
    await db.insert('food_items', item.toMap());
  }

  Future<void> updateFoodItem(FoodItem item) async {
    final db = await database;
    await db.update(
      'food_items',
      item.toMap(),
      where: 'id = ?',
      whereArgs: [item.id],
    );
  }

  Future<void> deleteFoodItem(int id) async {
    final db = await database;
    await db.delete('food_items', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> consumeFoodItem(int id) async {
    final db = await database;
    await db.update(
      'food_items',
      {'is_consumed': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<FoodItem>> getFoodItems({bool? isConsumed}) async {
    final db = await database;
    String? where;
    List<dynamic>? whereArgs;
    if (isConsumed != null) {
      where = 'is_consumed = ?';
      whereArgs = [isConsumed ? 1 : 0];
    }
    final maps = await db.query(
      'food_items',
      where: where,
      whereArgs: whereArgs,
      orderBy: 'created_at DESC',
    );
    return maps.map((m) => FoodItem.fromMap(m)).toList();
  }

  Future<List<FoodItem>> getNearExpiryItems({int days = 7}) async {
    final db = await database;
    final now = DateTime.now();
    final deadline = now.add(Duration(days: days));
    final maps = await db.query(
      'food_items',
      where:
          'is_consumed = 0 AND expiry_date IS NOT NULL AND expiry_date >= ? AND expiry_date <= ?',
      whereArgs: [now.toIso8601String(), deadline.toIso8601String()],
      orderBy: 'expiry_date ASC',
    );
    return maps.map((m) => FoodItem.fromMap(m)).toList();
  }

  Future<List<FoodItem>> getExpiredItems() async {
    final db = await database;
    final now = DateTime.now();
    final maps = await db.query(
      'food_items',
      where: 'is_consumed = 0 AND expiry_date IS NOT NULL AND expiry_date < ?',
      whereArgs: [now.toIso8601String()],
      orderBy: 'expiry_date ASC',
    );
    return maps.map((m) => FoodItem.fromMap(m)).toList();
  }

  Future<List<FoodItem>> getAvailableItems() async {
    final db = await database;
    final maps = await db.query(
      'food_items',
      where: 'is_consumed = 0',
      orderBy: 'expiry_date ASC',
    );
    return maps.map((m) => FoodItem.fromMap(m)).toList();
  }

  Future<FoodCategory?> getCategoryById(int id) async {
    final db = await database;
    final maps = await db.query('categories', where: 'id = ?', whereArgs: [id]);
    if (maps.isEmpty) return null;
    return FoodCategory.fromMap(maps.first);
  }

  Future close() async {
    final db = await database;
    db.close();
    _database = null;
  }
}
