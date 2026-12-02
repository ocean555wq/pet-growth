import 'package:sqflite/sqflite.dart';

/// 本地 SQLite：宠物识别特征与缓存统计。
class AppDatabase {
  Database? _db;

  Database get db {
    final database = _db;
    if (database == null) {
      throw StateError('AppDatabase 尚未初始化');
    }
    return database;
  }

  Future<void> init() async {
    if (_db != null) return;
    final basePath = await getDatabasesPath();
    _db = await openDatabase(
      '$basePath/pet_growth.db',
      version: 2,
      onCreate: (database, version) async {
        await database.execute('''
          CREATE TABLE pet_feature (
            pet_id INTEGER PRIMARY KEY,
            model_version TEXT NOT NULL,
            vector BLOB NOT NULL,
            updated_at TEXT NOT NULL
          )
        ''');
        await database.execute('''
          CREATE TABLE cached_file (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            path TEXT NOT NULL,
            size_bytes INTEGER NOT NULL,
            created_at TEXT NOT NULL
          )
        ''');
        await _createRecognitionCache(database);
      },
      onUpgrade: (database, oldVersion, _) async {
        if (oldVersion < 2) await _createRecognitionCache(database);
      },
    );
  }

  Future<void> _createRecognitionCache(Database database) => database.execute('''
    CREATE TABLE pet_recognition_cache (
      scope TEXT NOT NULL,
      pet_id INTEGER NOT NULL,
      model_version TEXT NOT NULL,
      sample_ids TEXT NOT NULL,
      total_samples INTEGER NOT NULL,
      embeddings BLOB NOT NULL,
      PRIMARY KEY (scope, pet_id)
    )
  ''');

  Future<int> getCacheSize() async {
    final rows = await db.rawQuery(
      'SELECT (SELECT COALESCE(SUM(size_bytes), 0) FROM cached_file) + '
      '(SELECT COALESCE(SUM(LENGTH(embeddings)), 0) FROM pet_recognition_cache) AS total',
    );
    final value = rows.isEmpty ? null : rows.first['total'];
    if (value is int) return value;
    if (value is num) return value.toInt();
    return 0;
  }

  Future<void> clearCache() async {
    await db.transaction((txn) async {
      await txn.delete('cached_file');
      await txn.delete('pet_recognition_cache');
    });
  }

  Future<void> close() async {
    await _db?.close();
    _db = null;
  }
}
