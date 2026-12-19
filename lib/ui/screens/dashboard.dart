import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_project/domain/models.dart';
import 'package:my_project/logic/auth_cubit.dart';
import 'package:my_project/logic/rooms_cubit.dart';
import 'package:my_project/ui/screens/room_editor.dart';
import 'package:my_project/ui/screens/user_profile_screen.dart';
import 'package:my_project/ui/widgets/brand_title.dart';
import 'package:my_project/ui/widgets/confirm.dart';
import 'package:my_project/ui/widgets/notice.dart';
import 'package:my_project/ui/widgets/page_body.dart';
import 'package:my_project/ui/widgets/room_list.dart';

class Dashboard extends StatelessWidget {
  const Dashboard({required this.user, required this.sensorBuilder, super.key});
  final Profile user;
  final WidgetBuilder sensorBuilder;

  @override
  Widget build(BuildContext context) => BlocBuilder<RoomsCubit, RoomsState>(
    builder: (context, state) {
      final rooms = context.read<RoomsCubit>();
      void edit([Room? original]) {
        Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => RoomEditor(room: original)),
        );
      }

      Future<void> remove(Room room) async {
        final yes = await confirmDelete(context, room.name);
        if (!context.mounted || yes != true) return;
        try {
          await rooms.remove(room.id!);
        } catch (_) {
          if (!context.mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Не вдалося видалити кімнату.')),
          );
        }
      }

      void profile() {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => UserProfileScreen(
              logout: context.read<AuthCubit>().logout,
              user: user,
            ),
          ),
        );
      }

      return Scaffold(
        appBar: AppBar(
          title: const BrandTitle(),
          actions: [
            IconButton(
              tooltip: 'Оновити',
              icon: const Icon(Icons.refresh),
              onPressed: state.busy ? null : rooms.refresh,
            ),
            IconButton(
              tooltip: 'Профіль',
              icon: const Icon(Icons.account_circle_outlined),
              onPressed: profile,
            ),
          ],
        ),
        body: PageBody(
          maxWidth: 960,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Моя оселя',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 16),
              if (state.busy) ...[
                const LinearProgressIndicator(),
                const Text('Завантаження кімнат…'),
              ] else ...[
                if (state.error case final message?) ...[
                  Notice(message),
                  TextButton(
                    onPressed: rooms.refresh,
                    child: const Text('Повторити'),
                  ),
                ],
                RoomList(items: state.items, edit: edit, remove: remove),
              ],
              const SizedBox(height: 18),
              ExpansionTile(
                title: const Text('Датчик MQTT'),
                children: [Builder(builder: sensorBuilder)],
              ),
            ],
          ),
        ),
      );
    },
  );
}
