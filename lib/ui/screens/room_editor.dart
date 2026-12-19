import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_project/domain/models.dart';
import 'package:my_project/domain/validation.dart';
import 'package:my_project/logic/form_cubit.dart';
import 'package:my_project/logic/rooms_cubit.dart';
import 'package:my_project/ui/widgets/app_button.dart';
import 'package:my_project/ui/widgets/app_field.dart';
import 'package:my_project/ui/widgets/notice.dart';
import 'package:my_project/ui/widgets/page_body.dart';

class RoomEditor extends StatelessWidget {
  const RoomEditor({this.room, super.key});
  final Room? room;
  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => RoomFormCubit(context.read<RoomsCubit>(), room),
    child: BlocBuilder<RoomFormCubit, FormStatus>(
      builder: (context, state) {
        final form = context.read<RoomFormCubit>();
        return PopScope(
          canPop: !state.busy,
          child: Scaffold(
            appBar: AppBar(
              title: Text(room == null ? 'Нова кімната' : 'Редагування'),
            ),
            body: PageBody(
              child: Form(
                child: Builder(
                  builder: (context) => Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AppField(
                        label: 'Назва кімнати',
                        value: form.name,
                        onChanged: (v) => form.name = v,
                        validator: Validation.roomName,
                      ),
                      AppField(
                        label: 'Температура, °C',
                        value: form.temperature,
                        onChanged: (v) => form.temperature = v,
                        validator: Validation.temperature,
                        keyboard: const TextInputType.numberWithOptions(
                          signed: true,
                          decimal: true,
                        ),
                      ),
                      AppField(
                        label: 'Вологість, %',
                        value: form.humidity,
                        onChanged: (v) => form.humidity = v,
                        validator: Validation.humidity,
                        keyboard: TextInputType.number,
                      ),
                      if (state.error != null) Notice(state.error!.message),
                      if (state.busy)
                        const Center(child: CircularProgressIndicator())
                      else
                        AppButton(
                          label: 'Зберегти',
                          icon: Icons.check,
                          onPressed: () async {
                            if (!Form.of(context).validate()) return;
                            final ok = await form.submit();
                            if (ok && context.mounted) {
                              Navigator.of(context).pop();
                            }
                          },
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    ),
  );
}
