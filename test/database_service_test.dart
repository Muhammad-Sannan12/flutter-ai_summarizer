import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:ai_summarizer/models/summary.dart';
import 'package:ai_summarizer/services/database_service.dart';

void main() {
  late Directory temporaryDirectory;
  late DatabaseService service;

  setUpAll(sqfliteFfiInit);

  setUp(() async {
    temporaryDirectory = await Directory.systemTemp.createTemp('noteai_test_');
    service = DatabaseService.forTesting(
      databaseFactory: databaseFactoryFfiNoIsolate,
      databasePath: join(temporaryDirectory.path, 'test.db'),
    );
  });

  tearDown(() async {
    await service.close();
    if (await temporaryDirectory.exists()) {
      await temporaryDirectory.delete(recursive: true);
    }
  });

  Summary createSummary({bool favorite = false}) => Summary(
        title: 'Biology Notes',
        originalText: 'Cells contain genetic material and produce energy.',
        summaryText: 'Cells store genetic material and produce energy.',
        keyPoints: const ['Genetic material', 'Energy production'],
        summaryLength: 'Medium',
        createdAt: DateTime(2026, 12, 17),
        isFavorite: favorite,
      );

  test('initializes the database and creates the schema', () async {
    final db = await service.database;
    final tables = await db.rawQuery(
      "SELECT name FROM sqlite_master WHERE type = 'table' AND name = 'summaries'",
    );
    expect(tables, hasLength(1));
  });

  test('inserts a summary and assigns the SQLite ID', () async {
    final saved = await service.insertSummary(createSummary());
    expect(saved.id, isNotNull);
    expect(saved.id, greaterThan(0));
  });

  test('retrieves all, recent and favorite summaries', () async {
    final first = await service.insertSummary(createSummary());
    await service.insertSummary(createSummary(favorite: true));

    expect(await service.getSummaries(), hasLength(2));
    expect(await service.getSummaries(filter: 'Recent'), hasLength(2));
    expect(await service.getSummaries(filter: 'Favorites'), hasLength(1));
    expect(await service.getSummary(first.id!), isNotNull);
  });

  test('searches title and summary content', () async {
    await service.insertSummary(createSummary());
    expect(await service.getSummaries(query: 'biology'), hasLength(1));
    expect(await service.getSummaries(query: 'energy'), hasLength(1));
    expect(await service.getSummaries(query: 'missing'), isEmpty);
  });

  test('updates favorites and deletes only the selected summary', () async {
    final first = await service.insertSummary(createSummary());
    final second = await service.insertSummary(createSummary());

    await service.updateFavorite(first.id!, true);
    expect((await service.getSummary(first.id!))!.isFavorite, isTrue);

    expect(await service.deleteSummary(first.id!), isTrue);
    expect(await service.getSummary(first.id!), isNull);
    expect(await service.getSummary(second.id!), isNotNull);
    expect(await service.deleteSummary(first.id!), isFalse);
  });

  test('clears all summaries and reports storage statistics', () async {
    await service.insertSummary(createSummary());
    final before = await service.getStorageStatistics();
    expect(before.summaryCount, 1);
    expect(before.sizeBytes, greaterThan(0));

    expect(await service.deleteAllSummaries(), 1);
    final after = await service.getStorageStatistics();
    expect(after.summaryCount, 0);
  });

  test('handles malformed, null and unexpected keyPoints safely', () {
    final malformed = Summary.fromMap({
      'id': 1,
      'title': 'Legacy',
      'originalText': 'Original',
      'summaryText': 'Summary',
      'keyPoints': '{invalid json',
      'summaryLength': 'Short',
      'createdAt': '2026-12-17T00:00:00.000',
      'isFavorite': 0,
    });
    final unexpected = Summary.fromMap({
      'keyPoints': <Object?>['valid', 42, null],
      'createdAt': null,
    });

    expect(malformed.keyPoints, isEmpty);
    expect(unexpected.keyPoints, ['valid']);
    expect(unexpected.createdAt, DateTime.fromMillisecondsSinceEpoch(0));
  });

  test('upgrades a version 1 database without deleting existing rows', () async {
    final databasePath = join(temporaryDirectory.path, 'migration.db');
    final oldDatabase = await databaseFactoryFfiNoIsolate.openDatabase(
      databasePath,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, version) async {
          await db.execute('''
          CREATE TABLE summaries (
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
          final legacyValues = createSummary().toMap()..remove('language');
          await db.insert('summaries', legacyValues);
        },
      ),
    );
    await oldDatabase.close();

    final migratedService = DatabaseService.forTesting(
      databaseFactory: databaseFactoryFfiNoIsolate,
      databasePath: databasePath,
    );
    final migratedDb = await migratedService.database;
    final indexes = await migratedDb.rawQuery(
      "SELECT name FROM sqlite_master WHERE type = 'index' AND name LIKE 'idx_summaries_%'",
    );

    expect(indexes, hasLength(2));
    expect(await migratedService.getSummaries(), hasLength(1));
    await migratedService.close();
  });
}
