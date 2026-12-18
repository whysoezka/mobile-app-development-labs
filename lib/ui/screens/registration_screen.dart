import 'package:material_ui/material_ui.dart';
import 'package:my_project/domain/repositories.dart';
import 'package:my_project/ui/widgets/auth_panel.dart';

class RegistrationScreen extends StatelessWidget {
  const RegistrationScreen({required this.auth, super.key});
  final AuthRepository auth;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(),
    body: AuthPanel(
      registration: true,
      switchPage: () async {
        Navigator.of(context).pop();
        return null;
      },
      submit: (name, email, password) async {
        await auth.register(name, email, password);
        if (context.mounted) Navigator.of(context).pop(email.trim());
      },
    ),
  );
}
