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

  Future<Database> _open() => openDatabase(
    'roomsense.db',
    version: 1,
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
    },
  );
}
