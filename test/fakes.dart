import 'package:my_project/domain/models.dart';
import 'package:my_project/domain/repositories.dart';

class DemoAuth implements AuthRepository {
  Profile? user;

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
