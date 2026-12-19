import 'dart:collection';

import 'package:my_project/domain/models.dart';

class Snapshot {
  Snapshot(List<Room> values, this.time) : rooms = List.unmodifiable(values);
  final List<Room> rooms;
  final DateTime time;
}

abstract interface class RoomCache {
  Future<void> write(int owner, Snapshot data);
  Future<Snapshot?> read(int owner);
}

// Keep the original RoomRepository.list contract for other consumers.
class RoomBatch extends UnmodifiableListView<Room> {
  RoomBatch(
    List<Room> personal,
    this.snapshot, {
    this.warning,
    this.cached = false,
  }) : personal = List.unmodifiable(personal),
       super([...snapshot.rooms, ...personal]);

  final List<Room> personal;
  final Snapshot snapshot;
  final String? warning;
  final bool cached;
}

class LoadError extends UserError {
  const LoadError(super.message, this.personal);
  final List<Room> personal;
}
