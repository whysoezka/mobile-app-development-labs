import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_project/domain/reading.dart';
import 'package:my_project/logic/connection_cubit.dart';

class SensorPanel extends StatelessWidget {
  const SensorPanel({super.key});
  @override
  Widget build(BuildContext context) {
    final state = context.watch<SensorCubit>().state;
    final reading = state.reading;
    final label = switch (state.stage) {
      Stage.connecting => 'Підключення…',
      Stage.offline => 'Оновлення призупинено',
      Stage.retry => 'Брокер недоступний. Повторюємо…',
      Stage.invalid => 'Некоректні дані датчика',
      Stage.ready => reading == null ? 'Очікуємо дані' : 'Отримано дані',
    };
    final theme = Theme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.primary,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('MQTT · $label', style: const TextStyle(color: Colors.white)),
            if (reading != null) ...[
              const SizedBox(height: 8),
              Text(
                '${reading.temperature} °C   ·   ${reading.humidity} %',
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
