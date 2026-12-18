import 'package:material_ui/material_ui.dart';
import 'package:my_project/domain/models.dart';
import 'package:my_project/ui/widgets/app_button.dart';
import 'package:my_project/ui/widgets/logout.dart';
import 'package:my_project/ui/widgets/page_body.dart';

class UserProfileScreen extends StatelessWidget {
  const UserProfileScreen({
    required this.user,
    required this.count,
    required this.logout,
    super.key,
  });
  final Future<void> Function() logout;
  final Profile user;
  final int count;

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
              user.name,
              style: theme.textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(user.email, textAlign: TextAlign.center),
            const SizedBox(height: 28),
            Card(
              child: ListTile(
                leading: const Icon(Icons.home_outlined),
                title: const Text('Моя оселя'),
                subtitle: Text('Датчиків: $count'),
              ),
            ),
            const SizedBox(height: 20),
            AppButton(
              label: 'Вийти',
              icon: Icons.logout,
              onPressed: () => confirmLogout(context, logout),
            ),
          ],
        ),
      ),
    );
  }
}
