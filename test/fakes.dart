import 'dart:async';

import 'package:my_project/domain/models.dart';
import 'package:my_project/domain/reading.dart';
import 'package:my_project/domain/repositories.dart';
import 'package:my_project/domain/session.dart';

class DemoAuth implements AuthRepository {
  Profile? user;
  @override
  Future<Profile?> find(int id) async => user?.id == id ? user : null;

  @override
  Future<void> register(String name, String email, String password) async {
    user = Profile(1, name, email);
  }

  @override
  Future<Profile> login(String email, String password) async {
    if (user?.email != email || password != 'Room2026') {
      throw const UserError('Неправильна пошта або пароль.');
    }
    return user!;
  }
}

class DemoRooms implements RoomRepository {
  final _rows = <int, Room>{};
  int _id = 0;

  @override
  Future<List<Room>> list(int owner) async => _rows.values.toList();

  @override
  Future<void> create(int owner, Room room) async {
    _id++;
    _rows[_id] = Room(room.name, room.temperature, room.humidity, id: _id);
  }

  @override
  Future<void> update(int owner, Room room) async {
    _rows[room.id!] = room;
  }

  @override
  Future<void> delete(int owner, int id) async {
    _rows.remove(id);
  }
}

class MemorySession implements SessionStore {
  int? id;
  @override
  Future<void> save(int value) async => id = value;
  @override
  Future<int?> read() async => id;
  @override
  Future<void> clear() async => id = null;
}

class DemoNetwork implements Network {
  bool online = true;
  final changes = StreamController<bool>.broadcast();
  @override
  Future<bool> check() async => online;
  @override
  Stream<bool> watch() async* {
    yield online;
    yield* changes.stream;
  }
}

class DemoSensor implements Sensor {
  final events = StreamController<SensorState>.broadcast();
  @override
  Stream<SensorState> watch() => events.stream;
}
