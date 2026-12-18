import 'package:material_ui/material_ui.dart';
import 'package:my_project/domain/models.dart';
import 'package:my_project/ui/widgets/room_card.dart';

class RoomGrid extends StatelessWidget {
  const RoomGrid({
    required this.items,
    required this.edit,
    required this.remove,
    super.key,
  });
  final List<Room> items;
  final ValueChanged<Room> edit;
  final ValueChanged<Room> remove;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      const double gap = 12;
      final width = constraints.maxWidth;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [
          for (final room in items)
            SizedBox(
              width: width >= 640 ? (width - gap) / 2 : width,
              child: RoomCard(
                room: room,
                edit: () => edit(room),
                remove: () => remove(room),
              ),
            ),
        ],
      );
    },
  );
}
