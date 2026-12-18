import 'package:material_ui/material_ui.dart';

class OfflineFrame extends StatelessWidget {
  const OfflineFrame({required this.offline, required this.child, super.key});
  final bool offline;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      if (offline)
        const Material(
          color: Color(0xFFA12824),
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                children: [
                  Icon(Icons.wifi_off, color: Colors.white),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Немає інтернету. Доступні лише локальні дані.',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      Expanded(key: const ValueKey('navigation'), child: child),
    ],
  );
}
