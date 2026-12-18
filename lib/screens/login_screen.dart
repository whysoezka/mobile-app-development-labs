import 'package:material_ui/material_ui.dart';
import 'package:my_project/screens/dashboard.dart';
import 'package:my_project/screens/registration_screen.dart';
import 'package:my_project/widgets/auth_panel.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final navigator = Navigator.of(context);
    return Scaffold(
      body: AuthPanel(
        title: 'Вхід',
        primary: 'Увійти',
        secondary: 'Створити обліковий запис',
        onSubmit: () {
          navigator.push(
            MaterialPageRoute<void>(builder: (_) => const Dashboard()),
          );
        },
        onSwitch: () {
          navigator.push(
            MaterialPageRoute<void>(builder: (_) => const RegistrationScreen()),
          );
        },
      ),
    );
  }
}
