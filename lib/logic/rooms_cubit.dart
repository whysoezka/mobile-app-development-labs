import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_project/domain/models.dart';
import 'package:my_project/domain/repositories.dart';
import 'package:my_project/domain/room_snapshot.dart';
import 'package:my_project/domain/validation.dart';

enum RoomPhase { initial, loading, loaded, failed }

final class RoomsState {
  const RoomsState._(this.phase, this.items, [this.error]);
  final RoomPhase phase;
  final List<Room> items;
  final String? error;
  bool get busy => phase == RoomPhase.loading;
}

class RoomsCubit extends Cubit<RoomsState> {
  RoomsCubit(this._rooms, this._owner)
    : super(const RoomsState._(RoomPhase.initial, []));
  final RoomRepository _rooms;
  final int _owner;

  Future<void> refresh() async {
    if (isClosed || state.busy) return;
    emit(RoomsState._(RoomPhase.loading, state.items));
    await _load();
  }

  Future<void> _load() async {
    try {
      final rows = await _rooms.list(_owner);
      final items = rows is RoomBatch ? rows : List<Room>.unmodifiable(rows);
      if (!isClosed) emit(RoomsState._(RoomPhase.loaded, items));
    } catch (e) {
      if (isClosed) return;
      final message = e is UserError ? e.message : 'Помилка читання.';
      final items = e is LoadError
          ? List<Room>.unmodifiable(e.personal)
          : state.items;
      emit(RoomsState._(RoomPhase.failed, items, message));
    }
  }

  Future<void> save(Room room) {
    Validation.checkRoom(room);
    return _change(
      () => room.id == null
          ? _rooms.create(_owner, room)
          : _rooms.update(_owner, room),
    );
  }

  Future<void> remove(int id) => _change(() => _rooms.delete(_owner, id));

  Future<void> _change(Future<void> Function() write) async {
    if (isClosed || state.busy) {
      throw const UserError('Дочекайтеся завершення оновлення.');
    }
    final before = state;
    emit(RoomsState._(RoomPhase.loading, before.items));
    try {
      await write();
    } catch (_) {
      if (!isClosed) emit(before);
      rethrow;
    }
    if (!isClosed) await _load();
  }
}
