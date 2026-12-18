import 'package:my_project/data/local_store.dart';
import 'package:my_project/domain/models.dart';
import 'package:my_project/domain/repositories.dart';
import 'package:my_project/domain/validation.dart';
import 'package:sqflite/sqflite.dart';

class SqlRooms implements RoomRepository {
  const SqlRooms(this.store);
  final LocalStore store;
  static const _filter = 'owner = ? AND id = ?';

  @override
  Future<List<Room>> list(int owner) async {
    final db = await store.db;
    final rows = await db.query(
      'rooms',
      where: 'owner = ?',
      whereArgs: [owner],
      orderBy: 'id',
    );
    return [
      for (final row in rows)
        Room(
          row['name']! as String,
          (row['temperature']! as num).toDouble(),
          row['humidity']! as int,
          id: row['id']! as int,
        ),
    ];
  }

  @override
  Future<void> create(int owner, Room room) => _save(owner, room, false);

  @override
  Future<void> update(int owner, Room room) => _save(owner, room, true);

  Future<void> _save(int owner, Room room, bool editing) async {
    Validation.checkRoom(room);
    final values = {
      'owner': owner,
      'name': room.name.trim(),
      'temperature': room.temperature,
      'humidity': room.humidity,
    };
    final db = await store.db;
    try {
      if (editing) {
        final changed = await db.update(
          'rooms',
          values,
          where: _filter,
          whereArgs: [owner, room.id],
        );
        _check(changed);
      } else {
        await db.insert('rooms', values);
      }
    } on DatabaseException catch (e) {
      if (e.isUniqueConstraintError()) {
        throw const UserError('Кімната з такою назвою вже є.');
      }
      rethrow;
    }
  }

  @override
  Future<void> delete(int owner, int id) async {
    final db = await store.db;
    _check(await db.delete('rooms', where: _filter, whereArgs: [owner, id]));
  }

  void _check(int changed) {
    if (changed != 1) throw const UserError('Кімнату не знайдено.');
  }
}
