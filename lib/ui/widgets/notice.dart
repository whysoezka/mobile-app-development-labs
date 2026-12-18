import 'package:material_ui/material_ui.dart';

class Notice extends StatelessWidget {
  const Notice(this.message, {this.success = false, super.key});
  final String message;
  final bool success;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Text(
        message,
        style: TextStyle(color: success ? colors.primary : colors.error),
      ),
    );
  }
}
