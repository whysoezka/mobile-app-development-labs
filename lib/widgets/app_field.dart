import 'package:material_ui/material_ui.dart';

class AppField extends StatelessWidget {
  const AppField({
    required this.label,
    required this.icon,
    this.secret = false,
    this.inputType,
    super.key,
  });

  final String label;
  final IconData icon;
  final bool secret;
  final TextInputType? inputType;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextField(
        obscureText: secret,
        autocorrect: false,
        enableSuggestions: !secret,
        keyboardType: inputType,
        textInputAction: secret ? TextInputAction.done : TextInputAction.next,
        decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon)),
      ),
    );
  }
}
