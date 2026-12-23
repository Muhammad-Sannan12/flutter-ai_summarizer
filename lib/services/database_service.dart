import 'package:flutter/foundation.dart' show kIsWeb, visibleForTesting;
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

import '../models/summary.dart';
import 'database_file_size.dart';

class StorageStatistics {
  final int summaryCount;
  final int? sizeBytes;

  const StorageStatistics({
    required this.summaryCount,
    required this.sizeBytes,
  });
}

class DatabaseService {
  DatabaseService._({
    DatabaseFactory? databaseFactory,
    String? databasePath,
  })  : _testDatabaseFactory = databaseFactory,
        _testDatabasePath = databasePath;

  static final DatabaseService instance = DatabaseService._();

  /// Creates a service with an isolated database factory/path for tests.
  @visibleForTesting
  factory DatabaseService.forTesting({
    required DatabaseFactory databaseFactory,
    required String databasePath,
  }) {
    return DatabaseService._(
      databaseFactory: databaseFactory,
      databasePath: databasePath,
    );
  }

  static const _databaseName = 'noteai.db';
  static const _databaseVersion = 3;
  static const summariesTable = 'summaries';

  final DatabaseFactory? _testDatabaseFactory;
  final String? _testDatabasePath;
  Database? _database;
  Future<Database>? _openingDatabase;
  String? _openedDatabasePath;

  Future<Database> get database async {
    if (_database != null) return _database!;
    return _openingDatabase ??= _openDatabase();
  }

  Future<Database> _openDatabase() async {
    try {
      // Android/iOS initialize sqflite automatically. Chrome needs the web
      // factory explicitly registered before any global sqflite API is used.
      if (kIsWeb && _testDatabaseFactory == null) {
        databaseFactory = databaseFactoryFfiWeb;
      }

      final databasePath = _testDatabasePath ??
          join(await getDatabasesPath(), _databaseName);
      final factory = _testDatabaseFactory ?? databaseFactory;
      _openedDatabasePath = databasePath;

      _database = await factory.openDatabase(
        databasePath,
        options: OpenDatabaseOptions(
          version: _databaseVersion,
          onCreate: (db, version) async {
            await _createSchema(db);
          },
          onUpgrade: (db, oldVersion, newVersion) async {
            await _upgradeSchema(db, oldVersion, newVersion);
          },
        ),
      );
      return _database!;
    } finally {
      _openingDatabase = null;
    }
  }

  Future<void> _createSchema(Database db) async {
    await db.execute('''
      CREATE TABLE $summariesTable (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        originalText TEXT NOT NULL,
        summaryText TEXT NOT NULL,
        keyPoints TEXT NOT NULL,
        summaryLength TEXT NOT NULL,
        language TEXT NOT NULL DEFAULT 'English',
        createdAt TEXT NOT NULL,
        isFavorite INTEGER NOT NULL DEFAULT 0
      )
    ''');
    await _createIndexes(db);
  }

  Future<void> _upgradeSchema(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    // Version 2 adds only query indexes; existing rows are untouched.
    if (oldVersion < 2 && newVersion >= 2) {
      await _createIndexes(db);
    }
    if (oldVersion < 3 && newVersion >= 3) {
      await db.execute(
        "ALTER TABLE $summariesTable ADD COLUMN language TEXT NOT NULL DEFAULT 'English'",
      );
    }
  }

  Future<void> _createIndexes(Database db) async {
    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_summaries_created_at
      ON $summariesTable (createdAt)
    ''');
    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_summaries_is_favorite
      ON $summariesTable (isFavorite)
    ''');
  }

  Future<Summary> insertSummary(Summary summary) async {
    final db = await database;
    final values = summary.toMap()..remove('id');
    final id = await db.insert(summariesTable, values);
    return summary.copyWith(id: id);
  }

  Future<List<Summary>> getSummaries({
    String query = '',
    String filter = 'All',
  }) async {
    final db = await database;
    final where = <String>[];
    final whereArgs = <Object?>[];

    if (query.trim().isNotEmpty) {
      where.add('(title LIKE ? OR originalText LIKE ? OR summaryText LIKE ?)');
      final pattern = '%${query.trim()}%';
      whereArgs.addAll([pattern, pattern, pattern]);
    }
    if (filter == 'Favorites') {
      where.add('isFavorite = 1');
    }

    final rows = await db.query(
      summariesTable,
      where: where.isEmpty ? null : where.join(' AND '),
      whereArgs: whereArgs,
      orderBy: 'createdAt DESC',
    );
    final summaries = rows.map(Summary.fromMap).toList();
    if (filter == 'Recent') return summaries.take(10).toList();
    return summaries;
  }

  Future<Summary?> getSummary(int id) async {
    final db = await database;
    final rows = await db.query(
      summariesTable,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return rows.isEmpty ? null : Summary.fromMap(rows.first);
  }

  Future<void> updateFavorite(int id, bool isFavorite) async {
    final db = await database;
    await db.update(
      summariesTable,
      {'isFavorite': isFavorite ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<bool> deleteSummary(int id) async {
    final db = await database;
    final deletedRows = await db.delete(
      summariesTable,
      where: 'id = ?',
      whereArgs: [id],
    );
    return deletedRows == 1;
  }

  Future<int> deleteAllSummaries() async {
    final db = await database;
    return db.delete(summariesTable);
  }

  Future<StorageStatistics> getStorageStatistics() async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) AS count FROM $summariesTable',
    );
    final count = (result.first['count'] as int?) ?? 0;
    final size = _openedDatabasePath == null
        ? null
        : await databaseFileSize(_openedDatabasePath!);
    return StorageStatistics(summaryCount: count, sizeBytes: size);
  }

  Future<void> close() async {
    await _database?.close();
    _database = null;
    _openedDatabasePath = null;
  }
}
