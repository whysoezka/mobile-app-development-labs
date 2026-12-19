import 'package:material_ui/material_ui.dart';

class AppField extends StatelessWidget {
  const AppField({
    required this.label,
    required this.onChanged,
    required this.value,
    required this.validator,
    this.icon,
    this.secret = false,
    this.keyboard,
    super.key,
  });
  final String label;
  final String value;
  final ValueChanged<String> onChanged;
  final FormFieldValidator<String> validator;
  final IconData? icon;
  final bool secret;
  final TextInputType? keyboard;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: TextFormField(
      initialValue: value,
      onChanged: onChanged,
      validator: validator,
      obscureText: secret,
      autocorrect: false,
      enableSuggestions: !secret,
      keyboardType: keyboard,
      decoration: InputDecoration(
        labelText: label,
        errorMaxLines: 3,
        prefixIcon: icon == null ? null : Icon(icon),
      ),
    ),
  );
}
