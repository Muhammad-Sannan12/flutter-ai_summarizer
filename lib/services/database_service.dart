import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

import '../models/summary.dart';

class DatabaseService {
  DatabaseService._();

  static final DatabaseService instance = DatabaseService._();
  static const _databaseName = 'noteai.db';
  static const _databaseVersion = 1;
  static const summariesTable = 'summaries';

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    // Android/iOS initialize sqflite automatically. Chrome needs the web
    // factory explicitly registered before any global sqflite API is used.
    if (kIsWeb) {
      databaseFactory = databaseFactoryFfiWeb;
    }
    final databasePath = await getDatabasesPath();
    _database = await openDatabase(
      join(databasePath, _databaseName),
      version: _databaseVersion,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $summariesTable (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            originalText TEXT NOT NULL,
            summaryText TEXT NOT NULL,
            keyPoints TEXT NOT NULL,
            summaryLength TEXT NOT NULL,
            createdAt TEXT NOT NULL,
            isFavorite INTEGER NOT NULL DEFAULT 0
          )
        ''');
      },
    );
    return _database!;
  }

  Future<int> insertSummary(Summary summary) async {
    final db = await database;
    return db.insert(summariesTable, summary.toMap());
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

  Future<int> deleteAllSummaries() async {
    final db = await database;
    return db.delete(summariesTable);
  }

  Future<void> close() async {
    await _database?.close();
    _database = null;
  }
}
