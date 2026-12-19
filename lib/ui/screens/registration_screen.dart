import 'package:material_ui/material_ui.dart';
import 'package:my_project/ui/widgets/auth_panel.dart';

class RegistrationScreen extends StatelessWidget {
  const RegistrationScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(),
    body: AuthPanel(
      registration: true,
      switchPage: () async {
        Navigator.of(context).pop();
        return null;
      },
    ),
  );
}
