import 'package:sqflite/sqflite.dart';

class LocalStore {
  Future<Database>? _pending;

  Future<Database> get db async {
    try {
      return await (_pending ??= _open());
    } catch (_) {
      _pending = null;
      rethrow;
    }
  }

  Future<void> _cache(Database db) => db.execute('''
    CREATE TABLE room_cache (
      owner INTEGER PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE,
      body TEXT NOT NULL,
      saved INTEGER NOT NULL
    )
  ''');

  Future<Database> _open() => openDatabase(
    'roomsense.db',
    version: 2,
    onUpgrade: (db, old, _) async {
      if (old < 2) await _cache(db);
    },
    onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
    onCreate: (db, version) async {
      await db.execute('''
        CREATE TABLE users (
          id INTEGER PRIMARY KEY,
          name TEXT NOT NULL,
          email TEXT NOT NULL UNIQUE,
          hash TEXT NOT NULL
        )
      ''');
      await db.execute('''
        CREATE TABLE rooms (
          id INTEGER PRIMARY KEY,
          owner INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
          name TEXT NOT NULL,
          temperature REAL NOT NULL CHECK(temperature BETWEEN -50 AND 80),
          humidity INTEGER NOT NULL CHECK(humidity BETWEEN 0 AND 100),
          UNIQUE(owner, name)
        )
      ''');
      await _cache(db);
    },
  );
}
