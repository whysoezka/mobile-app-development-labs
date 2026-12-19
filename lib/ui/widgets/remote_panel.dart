import 'package:material_ui/material_ui.dart';
import 'package:my_project/domain/room_snapshot.dart';

class RemotePanel extends StatelessWidget {
  const RemotePanel({required this.batch, super.key});
  final RoomBatch batch;

  @override
  Widget build(BuildContext context) {
    final saved = batch.snapshot;
    final clock = saved.time.toLocal().toString().substring(11, 19);
    final source = batch.cached ? 'Кеш SQLite' : 'GitHub API';
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(batch.cached ? Icons.storage : Icons.cloud_done_outlined),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    '$source · $clock',
                    style: theme.textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            if (batch.cached)
              const Text('Останні збережені показники')
            else if (batch.warning case final warning?)
              Text(warning),
            if (saved.rooms.isEmpty) const Text('Список датчиків порожній.'),
            for (final room in saved.rooms) ...[
              const Divider(height: 24),
              Row(
                children: [
                  Expanded(
                    child: Text(room.name, style: theme.textTheme.titleMedium),
                  ),
                  Text('${room.temperature} °C   ·   ${room.humidity} %'),
                ],
              ),
            ],
            if (batch.cached && batch.warning != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(batch.warning!, style: theme.textTheme.bodySmall),
              ),
          ],
        ),
      ),
    );
  }
}
