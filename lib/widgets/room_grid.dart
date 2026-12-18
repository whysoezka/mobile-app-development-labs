import 'package:material_ui/material_ui.dart';
import 'package:my_project/sample_data.dart';
import 'package:my_project/widgets/room_card.dart';

class RoomGrid extends StatelessWidget {
  const RoomGrid({required this.items, super.key});

  final List<Room> items;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const double gap = 12;
        final width = constraints.maxWidth;
        final cardWidth = width >= 640 ? (width - gap) / 2 : width;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final room in items)
              SizedBox(
                width: cardWidth,
                child: RoomCard(room: room),
              ),
          ],
        );
      },
    );
  }
}
