import 'dart:isolate';

import 'package:bcrypt/bcrypt.dart';
import 'package:my_project/data/local_store.dart';
import 'package:my_project/domain/models.dart';
import 'package:my_project/domain/repositories.dart';
import 'package:my_project/domain/validation.dart';
import 'package:sqflite/sqflite.dart';

class SqlAuth implements AuthRepository {
  const SqlAuth(this.store);
  final LocalStore store;

  @override
  Future<Profile?> find(int id) async {
    final db = await store.db;
    final rows = await db.query(
      'users',
      columns: ['name', 'email'],
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    final row = rows.single;
    return Profile(id, row['name']! as String, row['email']! as String);
  }

  @override
  Future<void> register(String name, String email, String password) async {
    Validation.checkAccount(email, password, name: name);
    final db = await store.db;
    final hash = await Isolate.run(
      () => BCrypt.hashpw(password, BCrypt.gensalt()),
    );
    try {
      await db.insert('users', {
        'name': name.trim(),
        'email': email.trim().toLowerCase(),
        'hash': hash,
      });
    } on DatabaseException catch (e) {
      if (e.isUniqueConstraintError()) {
        throw const UserError('Ця пошта вже зареєстрована.');
      }
      rethrow;
    }
  }

  @override
  Future<Profile> login(String email, String password) async {
    Validation.checkAccount(email, password);
    final db = await store.db;
    final rows = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email.trim().toLowerCase()],
      limit: 1,
    );
    const invalid = UserError('Неправильна пошта або пароль.');
    if (rows.isEmpty) throw invalid;
    final row = rows.single;
    final hash = row['hash']! as String;
    if (!await Isolate.run(() => BCrypt.checkpw(password, hash))) {
      throw invalid;
    }
    return Profile(
      row['id']! as int,
      row['name']! as String,
      row['email']! as String,
    );
  }
}
