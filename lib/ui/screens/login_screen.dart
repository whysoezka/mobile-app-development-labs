import 'package:material_ui/material_ui.dart';
import 'package:my_project/domain/repositories.dart';
import 'package:my_project/ui/screens/dashboard.dart';
import 'package:my_project/ui/screens/registration_screen.dart';
import 'package:my_project/ui/widgets/auth_panel.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({required this.repos, super.key});
  final Repositories repos;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: AuthPanel(
      switchPage: () => Navigator.of(context).push<String>(
        MaterialPageRoute<String>(
          builder: (_) => RegistrationScreen(auth: repos.auth),
        ),
      ),
      submit: (name, email, password) async {
        final profile = await repos.auth.login(email, password);
        if (!context.mounted) return;
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => Dashboard(user: profile, rooms: repos.rooms),
          ),
        );
      },
    ),
  );
}
