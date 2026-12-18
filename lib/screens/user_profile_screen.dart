import 'package:material_ui/material_ui.dart';
import 'package:my_project/sample_data.dart';
import 'package:my_project/widgets/app_button.dart';
import 'package:my_project/widgets/page_body.dart';

class UserProfileScreen extends StatelessWidget {
  const UserProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Профіль')),
      body: PageBody(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const CircleAvatar(
              radius: 38,
              child: Icon(Icons.person_outline, size: 42),
            ),
            const SizedBox(height: 14),
            Text(
              profileName,
              style: theme.textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            const Text(profileEmail, textAlign: TextAlign.center),
            const SizedBox(height: 28),
            Card(
              child: ListTile(
                leading: const Icon(Icons.home_outlined),
                title: const Text(homeName),
                subtitle: Text('Датчиків: ${rooms.length}'),
              ),
            ),
            const SizedBox(height: 20),
            AppButton(
              label: 'Вийти',
              icon: Icons.logout,
              onPressed: () {
                Navigator.of(context).popUntil((route) => route.isFirst);
              },
            ),
          ],
        ),
      ),
    );
  }
}
