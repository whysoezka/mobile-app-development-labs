import 'package:material_ui/material_ui.dart';
import 'package:my_project/domain/models.dart';
import 'package:my_project/domain/reading.dart';
import 'package:my_project/domain/repositories.dart';
import 'package:my_project/ui/screens/room_editor.dart';
import 'package:my_project/ui/screens/user_profile_screen.dart';
import 'package:my_project/ui/widgets/app_button.dart';
import 'package:my_project/ui/widgets/confirm.dart';
import 'package:my_project/ui/widgets/notice.dart';
import 'package:my_project/ui/widgets/page_body.dart';
import 'package:my_project/ui/widgets/room_grid.dart';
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
  List<Room> _items = const [];
  bool _busy = true;
  String? _error;
  int get _owner => widget.user.id;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({int? deleteId}) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      if (deleteId != null) await widget.rooms.delete(_owner, deleteId);
      final rows = await widget.rooms.list(_owner);
      if (mounted) setState(() => _items = rows);
    } catch (_) {
      if (mounted) setState(() => _error = 'Не вдалося оновити список.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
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
    if (mounted && saved == true) await _load();
  }

  Future<void> _remove(Room room) async {
    final yes = await confirmDelete(context, room.name);
    if (mounted && yes == true) await _load(deleteId: room.id);
  }

  void _profile() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => UserProfileScreen(
          logout: widget.logout,
          user: widget.user,
          count: _items.length,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('RoomSense'),
      actions: [
        IconButton(
          tooltip: 'Профіль',
          icon: const Icon(Icons.account_circle_outlined),
          onPressed: _busy ? null : _profile,
        ),
      ],
    ),
    body: _busy
        ? const Center(child: CircularProgressIndicator())
        : PageBody(
            maxWidth: 960,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Моя оселя',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 16),
                SensorPanel(sensor: widget.sensor, online: widget.online),
                const SizedBox(height: 14),
                if (_error != null) ...[
                  Notice(_error!),
                  TextButton(onPressed: _load, child: const Text('Повторити')),
                ] else ...[
                  AppButton(
                    label: 'Додати кімнату',
                    icon: Icons.add,
                    onPressed: _edit,
                  ),
                  const SizedBox(height: 16),
                  if (_items.isEmpty)
                    const Text('Поки що кімнат немає.')
                  else
                    RoomGrid(items: _items, edit: _edit, remove: _remove),
                ],
              ],
            ),
          ),
  );
}
