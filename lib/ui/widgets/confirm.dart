import 'package:material_ui/material_ui.dart';

Future<bool?> confirmDelete(BuildContext context, String name) =>
    showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Видалити кімнату?'),
        content: Text('Кімнату «$name» та її показники буде видалено.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(false),
            child: const Text('Скасувати'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialog).pop(true),
            child: const Text('Видалити'),
          ),
        ],
      ),
    );
