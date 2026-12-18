import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:my_project/domain/models.dart';
import 'package:my_project/domain/reading.dart';
import 'package:my_project/domain/repositories.dart';
import 'package:my_project/domain/session.dart';
import 'package:my_project/ui/screens/dashboard.dart';
import 'package:my_project/ui/screens/login_screen.dart';
import 'package:my_project/ui/widgets/offline_frame.dart';

class RoomSenseApp extends StatefulWidget {
  const RoomSenseApp({
    required this.rooms,
    required this.session,
    required this.sensor,
    super.key,
  });
  final RoomRepository rooms;
  final Session session;
  final Sensor sensor;
  @override
  State<RoomSenseApp> createState() => _AppState();
}

class _AppState extends State<RoomSenseApp> {
  final _nav = GlobalKey<NavigatorState>();
  late final StreamSubscription<bool> _network;
  bool? _online;
  bool _loading = true;
  Profile? _user;

  @override
  void initState() {
    super.initState();
    _network = widget.session.network.watch().listen((online) {
      if (mounted) setState(() => _online = online);
    });
    _restore();
  }

  Future<void> _restore() async {
    Profile? user;
    try {
      user = await widget.session.restore();
    } catch (_) {
      user = null;
    }
    if (!mounted) return;
    setState(() {
      _user = user;
      _loading = false;
    });
  }

  Future<void> _login(String name, String email, String pass) async {
    final user = await widget.session.login(email, pass);
    if (mounted) setState(() => _user = user);
  }

  Future<void> _logout() async {
    await widget.session.logout();
    if (!mounted) return;
    _nav.currentState?.popUntil((route) => route.isFirst);
    setState(() => _user = null);
  }

  Widget _home() {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final user = _user;
    if (user == null) {
      return LoginScreen(auth: widget.session.auth, login: _login);
    }
    return Dashboard(
      user: user,
      rooms: widget.rooms,
      logout: _logout,
      sensor: widget.sensor,
      online: _online,
    );
  }

  @override
  void dispose() {
    unawaited(_network.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const teal = Color(0xFF00685F);
    const ink = Color(0xFF153735);
    return MaterialApp(
      title: 'RoomSense',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: teal)
            .copyWith(primary: teal, onSurface: ink, surface: Colors.white),
        scaffoldBackgroundColor: const Color(0xFFF2F6F5),
        appBarTheme: const AppBarThemeData(
          backgroundColor: Color(0xFFF2F6F5),
          foregroundColor: ink,
          elevation: 0,
          centerTitle: false,
        ),
        inputDecorationTheme: InputDecorationThemeData(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
      navigatorKey: _nav,
      builder: (context, child) =>
          OfflineFrame(offline: _online == false, child: child!),
      home: _home(),
    );
  }
}
