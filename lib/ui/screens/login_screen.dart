import 'package:material_ui/material_ui.dart';
import 'package:my_project/ui/screens/registration_screen.dart';
import 'package:my_project/ui/widgets/auth_panel.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: AuthPanel(
      switchPage: () => Navigator.of(context).push<String>(
        MaterialPageRoute<String>(builder: (_) => const RegistrationScreen()),
      ),
    ),
  );
}
