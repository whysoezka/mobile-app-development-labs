import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:my_project/domain/reading.dart';

class SensorPanel extends StatefulWidget {
  const SensorPanel({required this.sensor, required this.online, super.key});
  final Sensor sensor;
  final bool? online;
  @override
  State<SensorPanel> createState() => _SensorPanelState();
}

class _SensorPanelState extends State<SensorPanel> {
  StreamSubscription<SensorState>? _sub;
  SensorState _state = const SensorState(Stage.connecting);

  @override
  void initState() {
    super.initState();
    _listen();
  }

  @override
  void didUpdateWidget(SensorPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.online != widget.online ||
        oldWidget.sensor != widget.sensor) {
      _listen();
    }
  }

  void _listen() {
    unawaited(_sub?.cancel());
    _sub = null;
    _state = SensorState(
      widget.online == false ? Stage.offline : Stage.connecting,
    );
    if (widget.online != true) return;
    _sub = widget.sensor.watch().listen((state) {
      if (mounted) setState(() => _state = state);
    });
  }

  @override
  void dispose() {
    unawaited(_sub?.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reading = _state.reading;
    final label = switch (_state.stage) {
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
