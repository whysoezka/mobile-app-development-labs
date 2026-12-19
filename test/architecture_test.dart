import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Файли Dart коротші за 150 рядків, UI ізольовано від даних', () async {
    final forbidden = RegExp(
      r'\b(StatefulWidget|setState|FutureBuilder|RoomRepository|AuthRepository)\b'
      r'|package:my_project/(data/|services/|domain/(repositories|session)\.)'
      r'|package:(http|sqflite|mqtt_client)/',
    );
    for (final path in ['lib', 'test', 'tool']) {
      await for (final file in Directory(path).list(recursive: true)) {
        if (file is! File || !file.path.endsWith('.dart')) continue;
        final lines = await file.readAsLines();
        expect(lines.length, lessThan(150), reason: file.path);
        if (file.uri.pathSegments.contains('ui')) {
          expect(
            lines.join('\n'),
            isNot(matches(forbidden)),
            reason: file.path,
          );
        }
      }
    }
  });
}
