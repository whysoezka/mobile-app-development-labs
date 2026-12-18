import 'package:material_ui/material_ui.dart';
import 'package:my_project/domain/models.dart';
import 'package:my_project/domain/room_snapshot.dart';
import 'package:my_project/ui/widgets/app_button.dart';
import 'package:my_project/ui/widgets/remote_panel.dart';
import 'package:my_project/ui/widgets/room_grid.dart';

class RoomList extends StatelessWidget {
  const RoomList({
    required this.items,
    required this.edit,
    required this.remove,
    super.key,
  });
  final List<Room> items;
  final void Function([Room?]) edit;
  final ValueChanged<Room> remove;

  @override
  Widget build(BuildContext context) {
    final rows = items;
    final local = rows is RoomBatch ? rows.personal : rows;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (rows is RoomBatch) ...[
          RemotePanel(batch: rows),
          const SizedBox(height: 20),
          Text('Мої кімнати', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 10),
        ],
        AppButton(label: 'Додати кімнату', icon: Icons.add, onPressed: edit),
        const SizedBox(height: 16),
        if (local.isEmpty)
          const Text('Поки що кімнат немає.')
        else
          RoomGrid(items: local, edit: edit, remove: remove),
      ],
    );
  }
}
