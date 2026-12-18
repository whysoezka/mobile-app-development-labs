import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_project/domain/models.dart';
import 'package:my_project/domain/reading.dart';
import 'package:my_project/domain/session.dart';
import 'package:my_project/ui/app.dart';

import 'fakes.dart';

void main() {
  const email = 'room3@example.com';
  const profile = Profile(1, 'Andrii', email);
  late DemoNetwork link;
  late MemorySession store;
  late Session session;
  setUp(() {
    link = DemoNetwork();
    store = MemorySession();
    session = Session(DemoAuth()..user = profile, store, link);
  });
  tearDown(() async => link.changes.close());
  test('Перший вхід без інтернету заблокований', () async {
    link.online = false;
    await expectLater(
      session.login(email, 'Room2026'),
      throwsA(isA<UserError>()),
    );
    expect(store.id, isNull);
  });
  test('Збереження, офлайн-відновлення та завершення сесії', () async {
    await session.login(email, 'Room2026');
    link.online = false;
    expect(await session.restore(), profile);
    await session.logout();
    expect(await session.restore(), isNull);
  });
  test('Видалений профіль не відновлюється', () async {
    store.id = 2;
    expect(await session.restore(), isNull);
    expect(store.id, isNull);
  });
  test('MQTT декодує JSON і відкидає хибні пакети', () {
    final value = Reading.parse(
      utf8.encode('{"temperature":25.6,"humidity":61}'),
    );
    expect(value?.temperature, 25.6);
    expect(value?.humidity, 61);
    for (final invalid in [
      '{',
      'null',
      '{}',
      '{"temperature":2,"humidity":101}',
      '{"temperature":"25","humidity":45}',
    ]) {
      expect(Reading.parse(utf8.encode(invalid)), isNull);
    }
    expect(Reading.parse([255]), isNull);
  });
  testWidgets('Офлайн-старт, мережа та підписки', (t) async {
    final sensor = DemoSensor();
    store.id = 1;
    link.online = false;
    await t.pumpWidget(
      RoomSenseApp(session: session, rooms: DemoRooms(), sensor: sensor),
    );
    await t.pumpAndSettle();
    expect(find.text('Моя оселя'), findsOneWidget);
    await t.tap(find.text('Датчик MQTT'));
    await t.pumpAndSettle();
    expect(find.textContaining('Немає інтернету'), findsOneWidget);
    expect(sensor.events.hasListener, isFalse);
    link.changes.add(true);
    await t.pumpAndSettle();
    expect(sensor.events.hasListener, isTrue);
    sensor.events.add(const SensorState(Stage.ready, Reading(25.6, 61)));
    await t.pumpAndSettle();
    expect(find.textContaining('25.6 °C'), findsOneWidget);
    expect(find.textContaining('Немає інтернету'), findsNothing);
    link.changes.add(false);
    await t.pumpAndSettle();
    expect(sensor.events.hasListener, isFalse);
    expect(find.textContaining('Немає інтернету'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
    await t.pumpAndSettle();
    expect(link.changes.hasListener, isFalse);
    await sensor.events.close();
  });
}
