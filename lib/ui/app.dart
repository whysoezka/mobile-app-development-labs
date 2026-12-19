import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_project/domain/models.dart';
import 'package:my_project/logic/connection_cubit.dart';
import 'package:my_project/ui/screens/dashboard.dart';
import 'package:my_project/ui/screens/login_screen.dart';
import 'package:my_project/ui/widgets/offline_frame.dart';

class RoomSenseApp extends StatelessWidget {
  const RoomSenseApp({
    this.loading = false,
    this.user,
    this.sensorBuilder,
    super.key,
  });
  final bool loading;
  final Profile? user;
  final WidgetBuilder? sensorBuilder;

  Widget _home() {
    if (loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final profile = user;
    if (profile == null) return const LoginScreen();
    return Dashboard(user: profile, sensorBuilder: sensorBuilder!);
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
      builder: (context, child) => BlocBuilder<ConnectionCubit, bool?>(
        builder: (context, online) =>
            OfflineFrame(offline: online == false, child: child!),
      ),
      home: _home(),
    );
  }
}
