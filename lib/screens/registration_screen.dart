import 'package:material_ui/material_ui.dart';
import 'package:my_project/widgets/auth_panel.dart';

class RegistrationScreen extends StatelessWidget {
  const RegistrationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final navigator = Navigator.of(context);
    void backToLogin() {
      navigator.pop();
    }

    return Scaffold(
      appBar: AppBar(),
      body: AuthPanel(
        title: 'Реєстрація',
        primary: 'Зареєструватися',
        secondary: 'Вже маю акаунт',
        showName: true,
        onSubmit: backToLogin,
        onSwitch: backToLogin,
      ),
    );
  }
}
