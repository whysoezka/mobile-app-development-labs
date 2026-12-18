import 'package:material_ui/material_ui.dart';
import 'package:my_project/domain/repositories.dart';
import 'package:my_project/ui/screens/registration_screen.dart';
import 'package:my_project/ui/widgets/auth_panel.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({required this.auth, required this.login, super.key});
  final AuthRepository auth;
  final Submit login;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: AuthPanel(
      switchPage: () => Navigator.of(context).push<String>(
        MaterialPageRoute<String>(
          builder: (_) => RegistrationScreen(auth: auth),
        ),
      ),
      submit: login,
    ),
  );
}
