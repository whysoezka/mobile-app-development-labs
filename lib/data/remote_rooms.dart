import 'package:my_project/domain/models.dart';
import 'package:my_project/domain/repositories.dart';
import 'package:my_project/domain/room_snapshot.dart';
import 'package:my_project/services/rooms_api.dart';

class RemoteRooms implements RoomRepository {
  const RemoteRooms(this.api, this.cache, this.local);
  final RoomsApi api;
  final RoomCache cache;
  final RoomRepository local;

  @override
  Future<RoomBatch> list(int owner) async {
    final personal = await local.list(owner);
    final List<Room> rooms;
    try {
      rooms = await api.fetch();
    } on UserError catch (error) {
      final Snapshot? saved;
      try {
        saved = await cache.read(owner);
      } catch (_) {
        throw LoadError('Не вдалося прочитати кеш.', personal);
      }
      if (saved == null) {
        throw LoadError('${error.message} Немає збереженої копії.', personal);
      }
      return RoomBatch(personal, saved, warning: error.message, cached: true);
    }

    final fresh = Snapshot(rooms, DateTime.now());
    try {
      await cache.write(owner, fresh);
    } catch (_) {
      return RoomBatch(personal, fresh, warning: 'Не вдалося зберегти копію.');
    }
    return RoomBatch(personal, fresh);
  }

  @override
  Future<void> create(int owner, Room room) => local.create(owner, room);

  @override
  Future<void> update(int owner, Room room) => local.update(owner, room);

  @override
  Future<void> delete(int owner, int id) => local.delete(owner, id);
}
