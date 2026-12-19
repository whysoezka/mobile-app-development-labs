import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:my_project/bootstrap.dart';
import 'package:my_project/data/local_store.dart';
import 'package:my_project/data/remote_rooms.dart';
import 'package:my_project/data/secure_session.dart';
import 'package:my_project/data/sql_auth.dart';
import 'package:my_project/data/sql_cache.dart';
import 'package:my_project/data/sql_rooms.dart';
import 'package:my_project/domain/repositories.dart';
import 'package:my_project/domain/session.dart';
import 'package:my_project/services/internet.dart';
import 'package:my_project/services/mqtt_feed.dart';
import 'package:my_project/services/rooms_api.dart';

void main() {
  final store = LocalStore();
  final client = http.Client();
  final rooms = RemoteRooms(RoomsApi(client), SqlCache(store), SqlRooms(store));
  final repos = Repositories(SqlAuth(store), rooms);
  runApp(
    compose(
      rooms: repos.rooms,
      session: Session(repos.auth, SecureSession(), Internet(client)),
      sensor: const MqttFeed(),
    ),
  );
}
