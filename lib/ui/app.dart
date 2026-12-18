import 'package:material_ui/material_ui.dart';
import 'package:my_project/domain/repositories.dart';
import 'package:my_project/ui/screens/login_screen.dart';

class RoomSenseApp extends StatelessWidget {
  const RoomSenseApp({required this.repos, super.key});
  final Repositories repos;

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
      home: LoginScreen(repos: repos),
    );
  }
}
