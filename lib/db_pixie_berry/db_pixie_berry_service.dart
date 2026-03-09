import 'package:get/get.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'db_pixie_berry_entity.dart';
class DbPixieBerryService extends GetxService {
  static Database? _database;
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }
  Future<Database> _initDatabase() async {
    final databasesPath = await getDatabasesPath();
    final path = join(databasesPath, 'pixie_berry.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }
  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE coloring_progress (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        image_id TEXT NOT NULL UNIQUE,
        color_data TEXT,
        custom_colors TEXT,
        completion_rate REAL NOT NULL DEFAULT 0.0,
        is_favorite INTEGER NOT NULL DEFAULT 0,
        is_completed INTEGER NOT NULL DEFAULT 0,
        is_first_open INTEGER NOT NULL DEFAULT 1,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE user_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        item_type TEXT NOT NULL UNIQUE,
        quantity INTEGER NOT NULL DEFAULT 0,
        updated_at TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE custom_images (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        image_id TEXT NOT NULL UNIQUE,
        name TEXT NOT NULL,
        original_path TEXT NOT NULL,
        pixelated_path TEXT NOT NULL,
        grid_size INTEGER NOT NULL,
        color_map TEXT NOT NULL,
        number_map TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');
    await _initializeUserItems(db);
  }
  Future<void> _initializeUserItems(Database db) async {
    final now = DateTime.now().toIso8601String();
    final items = ['bomb', 'eraser', 'magic_wand', 'hint'];
    for (final item in items) {
      await db.insert('user_items', {
        'item_type': item,
        'quantity': 5,
        'updated_at': now,
      });
    }
  }
  Future<ColoringProgress?> getColoringProgress(String imageId) async {
    try {
      final db = await database;
      final results = await db.query(
        'coloring_progress',
        where: 'image_id = ?',
        whereArgs: [imageId],
      );
      if (results.isEmpty) return null;
      return ColoringProgress.fromMap(results.first);
    } catch (e) {
      print('Error getting coloring progress: $e');
      return null;
    }
  }
  Future<List<ColoringProgress>> getAllColoringProgress() async {
    try {
      final db = await database;
      final results = await db.query(
        'coloring_progress',
        orderBy: 'updated_at DESC, id DESC',
      );
      return results.map((map) => ColoringProgress.fromMap(map)).toList();
    } catch (e) {
      print('Error getting all coloring progress: $e');
      return [];
    }
  }
  Future<List<ColoringProgress>> getInProgressImages() async {
    try {
      final db = await database;
      final results = await db.query(
        'coloring_progress',
        where: 'is_completed = ?',
        whereArgs: [0],
        orderBy: 'updated_at DESC, id DESC',
      );
      return results.map((map) => ColoringProgress.fromMap(map)).toList();
    } catch (e) {
      print('Error getting in-progress images: $e');
      return [];
    }
  }
  Future<List<ColoringProgress>> getCompletedImages() async {
    try {
      final db = await database;
      final results = await db.query(
        'coloring_progress',
        where: 'is_completed = ?',
        whereArgs: [1],
        orderBy: 'updated_at DESC, id DESC',
      );
      return results.map((map) => ColoringProgress.fromMap(map)).toList();
    } catch (e) {
      print('Error getting completed images: $e');
      return [];
    }
  }
  Future<List<ColoringProgress>> getFavoriteImages() async {
    try {
      final db = await database;
      final results = await db.query(
        'coloring_progress',
        where: 'is_favorite = ?',
        whereArgs: [1],
        orderBy: 'updated_at DESC, id DESC',
      );
      return results.map((map) => ColoringProgress.fromMap(map)).toList();
    } catch (e) {
      print('Error getting favorite images: $e');
      return [];
    }
  }
  Future<int> insertColoringProgress(ColoringProgress progress) async {
    try {
      final db = await database;
      return await db.insert(
        'coloring_progress',
        progress.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (e) {
      print('Error inserting coloring progress: $e');
      return -1;
    }
  }
  Future<int> updateColoringProgress(ColoringProgress progress) async {
    try {
      final db = await database;
      return await db.update(
        'coloring_progress',
        progress.toMap(),
        where: 'image_id = ?',
        whereArgs: [progress.imageId],
      );
    } catch (e) {
      print('Error updating coloring progress: $e');
      return -1;
    }
  }
  Future<int> deleteColoringProgress(String imageId) async {
    try {
      final db = await database;
      return await db.delete(
        'coloring_progress',
        where: 'image_id = ?',
        whereArgs: [imageId],
      );
    } catch (e) {
      print('Error deleting coloring progress: $e');
      return -1;
    }
  }
  Future<int> resetColoringProgress(String imageId) async {
    try {
      final db = await database;
      final now = DateTime.now().toIso8601String();
      return await db.update(
        'coloring_progress',
        {
          'color_data': null,
          'custom_colors': null,
          'completion_rate': 0.0,
          'is_completed': 0,
          'is_first_open': 1,
          'updated_at': now,
        },
        where: 'image_id = ?',
        whereArgs: [imageId],
      );
    } catch (e) {
      print('Error resetting coloring progress: $e');
      return -1;
    }
  }
  Future<int> toggleFavorite(String imageId) async {
    try {
      final db = await database;
      final progress = await getColoringProgress(imageId);
      if (progress == null) return -1;
      final now = DateTime.now().toIso8601String();
      final newFavoriteStatus = progress.isFavorite == 1 ? 0 : 1;
      return await db.update(
        'coloring_progress',
        {
          'is_favorite': newFavoriteStatus,
          'updated_at': now,
        },
        where: 'image_id = ?',
        whereArgs: [imageId],
      );
    } catch (e) {
      print('Error toggling favorite: $e');
      return -1;
    }
  }
  Future<UserItem?> getUserItem(String itemType) async {
    try {
      final db = await database;
      final results = await db.query(
        'user_items',
        where: 'item_type = ?',
        whereArgs: [itemType],
      );
      if (results.isEmpty) return null;
      return UserItem.fromMap(results.first);
    } catch (e) {
      print('Error getting user item: $e');
      return null;
    }
  }
  Future<List<UserItem>> getAllUserItems() async {
    try {
      final db = await database;
      final results = await db.query('user_items');
      return results.map((map) => UserItem.fromMap(map)).toList();
    } catch (e) {
      print('Error getting all user items: $e');
      return [];
    }
  }
  Future<int> updateUserItem(String itemType, int quantity) async {
    try {
      final db = await database;
      final now = DateTime.now().toIso8601String();
      return await db.update(
        'user_items',
        {
          'quantity': quantity,
          'updated_at': now,
        },
        where: 'item_type = ?',
        whereArgs: [itemType],
      );
    } catch (e) {
      print('Error updating user item: $e');
      return -1;
    }
  }
  Future<int> decrementUserItem(String itemType) async {
    try {
      final item = await getUserItem(itemType);
      if (item == null || item.quantity <= 0) return -1;
      final newQuantity = item.quantity - 1;
      return await updateUserItem(itemType, newQuantity);
    } catch (e) {
      print('Error decrementing user item: $e');
      return -1;
    }
  }
  Future<int> incrementUserItem(String itemType, int amount) async {
    try {
      final item = await getUserItem(itemType);
      if (item == null) return -1;
      final newQuantity = item.quantity + amount;
      return await updateUserItem(itemType, newQuantity);
    } catch (e) {
      print('Error incrementing user item: $e');
      return -1;
    }
  }
  Future<CustomImage?> getCustomImage(String imageId) async {
    try {
      final db = await database;
      final results = await db.query(
        'custom_images',
        where: 'image_id = ?',
        whereArgs: [imageId],
      );
      if (results.isEmpty) return null;
      return CustomImage.fromMap(results.first);
    } catch (e) {
      print('Error getting custom image: $e');
      return null;
    }
  }
  Future<List<CustomImage>> getAllCustomImages() async {
    try {
      final db = await database;
      final results = await db.query(
        'custom_images',
        orderBy: 'created_at DESC, id DESC',
      );
      return results.map((map) => CustomImage.fromMap(map)).toList();
    } catch (e) {
      print('Error getting all custom images: $e');
      return [];
    }
  }
  Future<int> getCustomImagesCount() async {
    try {
      final db = await database;
      final result = await db.rawQuery('SELECT COUNT(*) FROM custom_images');
      return Sqflite.firstIntValue(result) ?? 0;
    } catch (e) {
      print('Error getting custom images count: $e');
      return 0;
    }
  }
  Future<int> insertCustomImage(CustomImage customImage) async {
    try {
      final db = await database;
      return await db.insert(
        'custom_images',
        customImage.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (e) {
      print('Error inserting custom image: $e');
      return -1;
    }
  }
  Future<int> deleteCustomImage(String imageId) async {
    try {
      final db = await database;
      return await db.delete(
        'custom_images',
        where: 'image_id = ?',
        whereArgs: [imageId],
      );
    } catch (e) {
      print('Error deleting custom image: $e');
      return -1;
    }
  }
  Future<Map<String, int>> getStatistics() async {
    try {
      final db = await database;
      final totalResult = await db.rawQuery(
        'SELECT COUNT(*) as total FROM coloring_progress',
      );
      final total = Sqflite.firstIntValue(totalResult) ?? 0;
      final completedResult = await db.rawQuery(
        'SELECT COUNT(*) as completed FROM coloring_progress WHERE is_completed = 1',
      );
      final completed = Sqflite.firstIntValue(completedResult) ?? 0;
      final avgResult = await db.rawQuery(
        'SELECT AVG(completion_rate) as avg FROM coloring_progress',
      );
      final avgRate = (avgResult.first['avg'] as num?)?.toDouble() ?? 0.0;
      return {
        'total': total,
        'completed': completed,
        'avgRate': (avgRate * 100).round(),
      };
    } catch (e) {
      print('Error getting statistics: $e');
      return {'total': 0, 'completed': 0, 'avgRate': 0};
    }
  }
  Future<void> clearAllData() async {
    try {
      final db = await database;
      await db.delete('coloring_progress');
      await db.delete('custom_images');
      await db.delete('user_items');
      await _initializeUserItems(db);
    } catch (e) {
      print('Error clearing all data: $e');
    }
  }
  Future<void> closeDatabase() async {
    final db = await database;
    await db.close();
    _database = null;
  }
}
