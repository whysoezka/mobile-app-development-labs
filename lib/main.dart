import 'package:material_ui/material_ui.dart';
import 'package:my_project/data/local_store.dart';
import 'package:my_project/data/sql_auth.dart';
import 'package:my_project/data/sql_rooms.dart';
import 'package:my_project/domain/repositories.dart';
import 'package:my_project/ui/app.dart';

void main() {
  final store = LocalStore();
  final repos = Repositories(SqlAuth(store), SqlRooms(store));
  runApp(RoomSenseApp(repos: repos));
}
