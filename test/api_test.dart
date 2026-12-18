import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:my_project/data/remote_rooms.dart';
import 'package:my_project/data/room_dto.dart';
import 'package:my_project/domain/models.dart';
import 'package:my_project/domain/room_snapshot.dart';
import 'package:my_project/services/rooms_api.dart';

import 'fakes.dart';

class TestCache implements RoomCache {
  final rows = <int, Snapshot>{};
  @override
  Future<Snapshot?> read(int owner) async => rows[owner];
  @override
  Future<void> write(int owner, Snapshot data) async => rows[owner] = data;
}

void main() {
  final json = File('data/rooms.json').readAsStringSync();
  final failure = throwsA(isA<UserError>());
  late TestCache cache;
  late RemoteRooms repo;
  late Future<http.Response> Function() reply;
  setUp(() {
    cache = TestCache();
    reply = () async => http.Response.bytes(utf8.encode(json), 200);
    final client = MockClient((request) async {
      expect(request.method, 'GET');
      expect(request.url.path, endsWith('data/rooms.json'));
      return reply();
    });
    repo = RemoteRooms(RoomsApi(client), cache, DemoRooms());
  });

  test('Повний список із сервера та JSON в обидва боки', () async {
    final data = await repo.list(1);
    expect(data.cached, isFalse);
    expect(data.length, 3);
    expect(cache.rows[1]!.rooms.first.name, 'Вітальня');
    final dto = RoomDto(data.first);
    expect(RoomDto.fromJson(dto.toJson()).room.humidity, 46);
  });

  test('Тайм-аут зберігає показники й час, кеш ізольовано', () async {
    final data = await repo.list(1);
    reply = () async => throw TimeoutException('timeout');
    final saved = await repo.list(1);
    expect(saved.cached, isTrue);
    expect(saved.snapshot.time, data.snapshot.time);
    expect(saved.first.temperature, 22.5);
    await expectLater(repo.list(2), failure);
  });

  test('HTTP 500 без кешу повідомляє статус', () async {
    reply = () async => http.Response('oops', 500);
    await expectLater(
      repo.list(1),
      throwsA(
        isA<UserError>().having((e) => e.message, 'HTTP', contains('500')),
      ),
    );
  });

  test('Хибний JSON не затирає останню копію', () async {
    await repo.list(1);
    for (final body in ['{', '{}', '[{}]', json.replaceFirst('46', '155')]) {
      reply = () async => http.Response.bytes(utf8.encode(body), 200);
      expect((await repo.list(1)).cached, isTrue);
      expect(cache.rows[1]!.rooms.first.humidity, 46);
    }
  });

  test('Порожня відповідь списку є валідним кешем', () async {
    reply = () async => http.Response('[]', 200);
    expect(await repo.list(1), isEmpty);
    reply = () async => throw const SocketException('offline');
    expect((await repo.list(1)).cached, isTrue);
  });

  test('Локальні записи не перезаписуються при оновленні', () async {
    await repo.create(1, const Room('Hall', 24, 55));
    final data = await repo.list(1);
    expect(data.personal.single.name, 'Hall');
    expect(data.length, 4);
    expect(cache.rows[1]!.rooms.length, 3);
    await repo.delete(1, data.personal.single.id!);
    expect((await repo.list(1)).length, 3);
  });
}
