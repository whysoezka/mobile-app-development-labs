import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:my_project/domain/models.dart';
import 'package:my_project/domain/room_snapshot.dart';
import 'package:my_project/logic/rooms_cubit.dart';

import 'fakes.dart';

class ControlledRooms extends DemoRooms {
  final response = Completer<List<Room>>();
  int reads = 0;

  @override
  Future<List<Room>> list(int owner) {
    reads++;
    return response.future;
  }

  @override
  Future<void> delete(int owner, int id) async {
    throw const UserError('Помилка запису.');
  }
}

void main() {
  const office = Room('Office', 21, 45);
  test('Створення, редагування і видалення дають нові стани', () async {
    final rooms = RoomsCubit(DemoRooms(), 1);
    addTearDown(rooms.close);
    expect(rooms.state.phase, RoomPhase.initial);
    await rooms.save(office);
    final saved = rooms.state;
    final id = saved.items.single.id!;
    await rooms.save(Room('Office', 23, 50, id: id));
    expect(saved.items.single.temperature, 21);
    expect(rooms.state.items.single.temperature, 23);
    expect(rooms.state.items.single.humidity, 50);
    await rooms.remove(id);
    expect(rooms.state.phase, RoomPhase.loaded);
    expect(rooms.state.items, isEmpty);
  });

  test('Поки триває запит, повторне оновлення ігнорується', () async {
    final repo = ControlledRooms();
    final rooms = RoomsCubit(repo, 1);
    addTearDown(rooms.close);
    final pending = rooms.refresh();
    expect(rooms.state.phase, RoomPhase.loading);
    await rooms.refresh();
    expect(repo.reads, 1);
    repo.response.complete([office]);
    await pending;
    expect(rooms.state.phase, RoomPhase.loaded);
  });

  test('Зміна вхідних списків не змінює знімок стану', () async {
    final repo = ControlledRooms();
    final rooms = RoomsCubit(repo, 1);
    addTearDown(rooms.close);
    final source = [office];
    final batch = RoomBatch(source, Snapshot(source, DateTime(2026)));
    repo.response.complete(batch);
    await rooms.refresh();
    source.clear();
    expect(batch.personal.single, office);
    expect(batch.snapshot.rooms.single, office);
    expect(() => rooms.state.items.clear(), throwsUnsupportedError);
    expect(batch.personal.clear, throwsUnsupportedError);
    expect(batch.snapshot.rooms.clear, throwsUnsupportedError);
  });

  test('Помилка отримання даних залишає особисті кімнати', () async {
    final repo = ControlledRooms();
    final rooms = RoomsCubit(repo, 1);
    addTearDown(rooms.close);
    final pending = rooms.refresh();
    repo.response.completeError(const LoadError('HTTP 500', [office]));
    await pending;
    expect(rooms.state.phase, RoomPhase.failed);
    expect(rooms.state.error, 'HTTP 500');
    expect(rooms.state.items.single, office);
  });

  test('Невдале видалення відновлює попередній стан', () async {
    final repo = ControlledRooms();
    final rooms = RoomsCubit(repo, 1);
    addTearDown(rooms.close);
    repo.response.complete([const Room('Office', 21, 45, id: 3)]);
    await rooms.refresh();
    final before = rooms.state;
    await expectLater(rooms.remove(3), throwsA(isA<UserError>()));
    expect(rooms.state, same(before));
  });
}
