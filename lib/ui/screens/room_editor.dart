import 'package:material_ui/material_ui.dart';
import 'package:my_project/domain/models.dart';
import 'package:my_project/domain/validation.dart';
import 'package:my_project/ui/widgets/app_button.dart';
import 'package:my_project/ui/widgets/app_field.dart';
import 'package:my_project/ui/widgets/notice.dart';
import 'package:my_project/ui/widgets/page_body.dart';

class RoomEditor extends StatefulWidget {
  const RoomEditor({required this.save, this.room, super.key});
  final Future<void> Function(Room) save;
  final Room? room;
  @override
  State<RoomEditor> createState() => _RoomEditorState();
}

class _RoomEditorState extends State<RoomEditor> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.room?.name);
  late final _temp = TextEditingController(
    text: widget.room?.temperature.toString(),
  );
  late final _humidity = TextEditingController(
    text: widget.room?.humidity.toString(),
  );
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _temp.dispose();
    _humidity.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || !_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.save(
        Room(
          _name.text.trim(),
          Validation.number(_temp.text)!,
          int.parse(_humidity.text.trim(), radix: 10),
          id: widget.room?.id,
        ),
      );
      if (mounted) Navigator.of(context).pop(true);
    } on UserError catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) setState(() => _error = 'Не вдалося зберегти кімнату.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_busy,
    child: Scaffold(
      appBar: AppBar(
        title: Text(widget.room == null ? 'Нова кімната' : 'Редагування'),
      ),
      body: PageBody(
        child: Form(
          key: _form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppField(
                label: 'Назва кімнати',
                controller: _name,
                validator: Validation.roomName,
              ),
              AppField(
                label: 'Температура, °C',
                controller: _temp,
                validator: Validation.temperature,
                keyboard: const TextInputType.numberWithOptions(
                  signed: true,
                  decimal: true,
                ),
              ),
              AppField(
                label: 'Вологість, %',
                controller: _humidity,
                validator: Validation.humidity,
                keyboard: TextInputType.number,
              ),
              if (_error != null) Notice(_error!),
              if (_busy)
                const Center(child: CircularProgressIndicator())
              else
                AppButton(
                  label: 'Зберегти',
                  icon: Icons.check,
                  onPressed: _submit,
                ),
            ],
          ),
        ),
      ),
    ),
  );
}
