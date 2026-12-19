import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_flashlight_plugin/my_flashlight_plugin.dart';
import 'package:my_project/logic/flashlight_cubit.dart';
import 'package:my_project/ui/widgets/brand_title.dart';

void main() {
  Future<void> render(
    WidgetTester t,
    Future<TorchResult> Function() toggle,
  ) async {
    await t.pumpWidget(
      BlocProvider(
        create: (_) => FlashlightCubit(toggle),
        child: const MaterialApp(
          home: Scaffold(body: Center(child: BrandTitle())),
        ),
      ),
    );
  }

  testWidgets('Коротке натискання без дії, два довгі перемикають LED', (
    t,
  ) async {
    var calls = 0;
    await render(
      t,
      () async => ++calls == 1 ? TorchResult.on : TorchResult.off,
    );
    final title = find.text('RoomSense');
    await t.tap(title);
    expect(calls, 0);
    for (final message in ['Ліхтарик увімкнено', 'Ліхтарик вимкнено']) {
      await t.longPress(title);
      await t.pumpAndSettle();
      expect(find.text(message), findsOneWidget);
    }
    expect(calls, 2);
  });

  for (final failure in [
    TorchResult.noFlash,
    TorchResult.unsupported,
    TorchResult.denied,
    TorchResult.unavailable,
  ]) {
    testWidgets('Діалог і повторна дія після ${failure.name}', (t) async {
      await render(t, () async => failure);
      for (var i = 0; i < 2; i++) {
        await t.longPress(find.text('RoomSense'));
        await t.pumpAndSettle();
        expect(find.text('Ліхтарик недоступний'), findsOneWidget);
        await t.tap(find.text('Зрозуміло'));
        await t.pumpAndSettle();
        expect(find.byType(AlertDialog), findsNothing);
        expect(t.takeException(), isNull);
      }
    });
  }

  test('Ігнорує додатковий жест до відповіді Android', () async {
    final answer = Completer<TorchResult>();
    var calls = 0;
    final cubit = FlashlightCubit(() {
      calls++;
      return answer.future;
    });
    addTearDown(cubit.close);
    final pending = cubit.toggle();
    await cubit.toggle();
    expect(calls, 1);
    answer.complete(TorchResult.on);
    await pending;
    expect(cubit.state, TorchResult.on);
  });
}
