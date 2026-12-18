import 'package:material_ui/material_ui.dart';
import 'package:my_project/domain/models.dart';

class RoomCard extends StatelessWidget {
  const RoomCard({
    required this.room,
    required this.edit,
    required this.remove,
    super.key,
  });
  final Room room;
  final VoidCallback edit;
  final VoidCallback remove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final degrees = room.temperature.toString().replaceAll('.', ',');
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(room.name, style: theme.textTheme.titleLarge),
                ),
                IconButton(
                  tooltip: 'Редагувати',
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: edit,
                ),
                IconButton(
                  tooltip: 'Видалити',
                  icon: Icon(
                    Icons.delete_outline,
                    color: theme.colorScheme.error,
                  ),
                  onPressed: remove,
                ),
              ],
            ),
            Wrap(
              spacing: 22,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text('$degrees °C', style: theme.textTheme.headlineSmall),
                Text('Вологість ${room.humidity} %'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
