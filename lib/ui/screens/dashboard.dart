import 'package:material_ui/material_ui.dart';
import 'package:my_project/domain/models.dart';
import 'package:my_project/domain/reading.dart';
import 'package:my_project/domain/repositories.dart';
import 'package:my_project/domain/room_snapshot.dart';
import 'package:my_project/ui/screens/room_editor.dart';
import 'package:my_project/ui/screens/user_profile_screen.dart';
import 'package:my_project/ui/widgets/confirm.dart';
import 'package:my_project/ui/widgets/notice.dart';
import 'package:my_project/ui/widgets/page_body.dart';
import 'package:my_project/ui/widgets/room_list.dart';
import 'package:my_project/ui/widgets/sensor_panel.dart';

class Dashboard extends StatefulWidget {
  const Dashboard({
    required this.user,
    required this.logout,
    required this.online,
    required this.sensor,
    required this.rooms,
    super.key,
  });
  final bool? online;
  final Sensor sensor;
  final Future<void> Function() logout;
  final Profile user;
  final RoomRepository rooms;
  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  late Future<List<Room>> _request;
  int get _owner => widget.user.id;

  @override
  void initState() {
    super.initState();
    _request = widget.rooms.list(_owner);
  }

  void _reload() {
    final next = widget.rooms.list(_owner);
    setState(() {
      _request = next;
    });
  }

  Future<void> _edit([Room? original]) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => RoomEditor(
          room: original,
          save: (room) => original == null
              ? widget.rooms.create(_owner, room)
              : widget.rooms.update(_owner, room),
        ),
      ),
    );
    if (mounted && saved == true) _reload();
  }

  Future<void> _remove(Room room) async {
    final yes = await confirmDelete(context, room.name);
    if (!mounted || yes != true) return;
    try {
      await widget.rooms.delete(_owner, room.id!);
      if (mounted) _reload();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Не вдалося видалити кімнату.')),
      );
    }
  }

  void _profile(int count) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => UserProfileScreen(
          logout: widget.logout,
          user: widget.user,
          count: count,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<List<Room>>(
    future: _request,
    builder: (context, result) {
      final waiting = result.connectionState != ConnectionState.done;
      final rows = result.data;
      final error = result.error;
      final personal = error is LoadError ? error.personal : null;
      return Scaffold(
        appBar: AppBar(
          title: const Text('RoomSense'),
          actions: [
            IconButton(
              tooltip: 'Оновити',
              icon: const Icon(Icons.refresh),
              onPressed: waiting ? null : _reload,
            ),
            IconButton(
              tooltip: 'Профіль',
              icon: const Icon(Icons.account_circle_outlined),
              onPressed: () => _profile(rows?.length ?? personal?.length ?? 0),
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
              if (waiting) ...[
                const LinearProgressIndicator(),
                const Text('Завантаження кімнат…'),
              ] else if (rows == null) ...[
                Notice(error is UserError ? error.message : 'Помилка читання.'),
                TextButton(onPressed: _reload, child: const Text('Повторити')),
                if (personal != null)
                  RoomList(items: personal, edit: _edit, remove: _remove),
              ] else
                RoomList(items: rows, edit: _edit, remove: _remove),
              const SizedBox(height: 18),
              ExpansionTile(
                title: const Text('Датчик MQTT'),
                children: [
                  SensorPanel(sensor: widget.sensor, online: widget.online),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
}
