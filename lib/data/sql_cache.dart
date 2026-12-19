import 'dart:convert';

import 'package:my_project/data/local_store.dart';
import 'package:my_project/data/room_dto.dart';
import 'package:my_project/domain/room_snapshot.dart';
import 'package:sqflite/sqflite.dart';

class SqlCache implements RoomCache {
  const SqlCache(this.store);
  final LocalStore store;

  @override
  Future<void> write(int owner, Snapshot data) async {
    final db = await store.db;
    final body = [for (final room in data.rooms) RoomDto(room).toJson()];
    await db.insert('room_cache', {
      'owner': owner,
      'body': jsonEncode(body),
      'saved': data.time.millisecondsSinceEpoch,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  @override
  Future<Snapshot?> read(int owner) async {
    final db = await store.db;
    final rows = await db.query(
      'room_cache',
      where: 'owner = ?',
      whereArgs: [owner],
    );
    if (rows.isEmpty) return null;
    return Snapshot(
      RoomDto.parse(rows.single['body']! as String),
      DateTime.fromMillisecondsSinceEpoch(rows.single['saved']! as int),
    );
  }
}
