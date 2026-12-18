import 'package:material_ui/material_ui.dart';

Future<void> confirmLogout(
  BuildContext context,
  Future<void> Function() logout,
) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialog) => AlertDialog(
      title: const Text('Вийти з облікового запису?'),
      content: const Text('Кімнати збережуться на пристрої.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialog).pop(false),
          child: const Text('Скасувати'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(dialog).pop(true),
          child: const Text('Так, вийти'),
        ),
      ],
    ),
  );
  if (confirmed != true || !context.mounted) return;
  try {
    await logout();
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Не вдалося завершити сесію.')),
      );
    }
  }
}
