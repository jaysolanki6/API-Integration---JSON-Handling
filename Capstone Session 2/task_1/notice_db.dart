
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

import 'notice_api.dart';

class NoticeDB {
  static Database? _database;

  static Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }

    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'notices.db');

    _database = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE notices (
            id INTEGER PRIMARY KEY,
            user_id INTEGER,
            title TEXT,
            body TEXT,
            saved_at TEXT
          )
        ''');
      },
    );

    return _database!;
  }

  static Future<void> saveTower(
    int userId,
    List<Notice> notices,
  ) async {
    final db = await database;

    await db.delete(
      'notices',
      where: 'user_id = ?',
      whereArgs: [userId],
    );

    final batch = db.batch();

    for (final notice in notices) {
      batch.insert(
        'notices',
        {
          'id': notice.id,
          'user_id': userId,
          'title': notice.title,
          'body': notice.body,
          'saved_at': DateTime.now().toIso8601String(),
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }

    await batch.commit(noResult: true);
  }

  static Future<List<Notice>> loadTower(int userId) async {
    final db = await database;

    final rows = await db.query(
      'notices',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'id ASC',
    );

    return rows.map((row) {
      return Notice(
        id: row['id'] as int,
        title: row['title'] as String,
        body: row['body'] as String,
      );
    }).toList();
  }
}
