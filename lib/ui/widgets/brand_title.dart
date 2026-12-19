import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_flashlight_plugin/my_flashlight_plugin.dart';
import 'package:my_project/logic/flashlight_cubit.dart';

class BrandTitle extends StatelessWidget {
  const BrandTitle({this.style, super.key});
  final TextStyle? style;

  void _show(BuildContext context, TorchResult? status) {
    if (ModalRoute.of(context)?.isCurrent == false) return;
    if (status == null || status == TorchResult.busy) return;
    final messenger = ScaffoldMessenger.of(context)..removeCurrentSnackBar();
    if (status == TorchResult.on || status == TorchResult.off) {
      final label = status == TorchResult.on
          ? 'Ліхтарик увімкнено'
          : 'Ліхтарик вимкнено';
      messenger.showSnackBar(
        SnackBar(content: Text(label), duration: const Duration(seconds: 3)),
      );
      return;
    }
    final message = switch (status) {
      TorchResult.noFlash =>
        'На цьому пристрої немає доступного фізичного спалаху.',
      TorchResult.unsupported =>
        'Ліхтарик підтримується лише на Android зі спалахом.',
      TorchResult.denied =>
        'Дозвольте доступ до камери в налаштуваннях RoomSense, '
            'щоб керувати спалахом.',
      _ =>
        'Закрийте інші застосунки, які використовують камеру, '
            'і повторіть спробу.',
    };
    showDialog<void>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Ліхтарик недоступний'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(),
            child: const Text('Зрозуміло'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) =>
      BlocListener<FlashlightCubit, TorchResult?>(
        listener: _show,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onLongPress: context.read<FlashlightCubit>().toggle,
          child: Text('RoomSense', style: style),
        ),
      );
}
