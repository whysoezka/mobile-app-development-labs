import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_project/bootstrap.dart';
import 'package:my_project/domain/models.dart';
import 'package:my_project/domain/room_snapshot.dart';
import 'package:my_project/domain/session.dart';

import 'fakes.dart';

class PendingRooms extends DemoRooms {
  var request = Completer<List<Room>>();
  @override
  Future<List<Room>> list(int owner) => request.future;
}

void main() {
  testWidgets('Завантаження, помилка, повтор і кеш на телефоні', (t) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(375, 667);
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    final rooms = PendingRooms();
    await t.pumpWidget(
      compose(
        session: Session(
          DemoAuth()..user = const Profile(1, 'Andrii', 'room3@example.com'),
          MemorySession()..id = 1,
          DemoNetwork(),
        ),
        sensor: DemoSensor(),
        rooms: rooms,
      ),
    );
    await t.pump();
    await t.pump();
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    rooms.request.completeError(const UserError('HTTP 500'));
    await t.pumpAndSettle();
    expect(find.text('HTTP 500'), findsOneWidget);
    rooms.request = Completer<List<Room>>();
    await t.tap(find.text('Повторити'));
    await t.pump();
    final data = Snapshot(const [Room('Кухня', 23.1, 58)], DateTime(2026));
    rooms.request.complete(RoomBatch(const [], data));
    await t.pumpAndSettle();
    expect(find.textContaining('GitHub API'), findsOneWidget);
    rooms.request = Completer<List<Room>>();
    await t.tap(find.byIcon(Icons.refresh));
    await t.pump();
    rooms.request.complete(RoomBatch(const [], data, cached: true));
    await t.pumpAndSettle();
    expect(find.textContaining('Кеш SQLite'), findsOneWidget);
    expect(find.text('Кухня'), findsOneWidget);
    expect(t.takeException(), isNull);
  });
}
