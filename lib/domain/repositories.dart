import 'package:my_project/domain/models.dart';

abstract interface class AuthRepository {
  Future<Profile?> find(int id);
  Future<void> register(String name, String email, String password);
  Future<Profile> login(String email, String password);
}

abstract interface class RoomRepository {
  Future<List<Room>> list(int owner);
  Future<void> create(int owner, Room room);
  Future<void> update(int owner, Room room);
  Future<void> delete(int owner, int id);
}

class Repositories {
  const Repositories(this.auth, this.rooms);
  final AuthRepository auth;
  final RoomRepository rooms;
}
