import 'package:material_ui/material_ui.dart';
import 'package:my_project/sample_data.dart';
import 'package:my_project/screens/user_profile_screen.dart';
import 'package:my_project/widgets/page_body.dart';
import 'package:my_project/widgets/room_grid.dart';

class Dashboard extends StatelessWidget {
  const Dashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('RoomSense'),
        actions: [
          IconButton(
            tooltip: 'Профіль',
            icon: const Icon(Icons.account_circle_outlined),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const UserProfileScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: PageBody(
        maxWidth: 960,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(homeName, style: theme.textTheme.headlineMedium),
            const SizedBox(height: 4),
            Text('Датчиків: ${rooms.length}   ·   Демонстраційні дані'),
            const SizedBox(height: 20),
            const RoomGrid(items: rooms),
          ],
        ),
      ),
    );
  }
}
