import 'package:my_project/domain/models.dart';
import 'package:my_project/domain/repositories.dart';

abstract interface class SessionStore {
  Future<int?> read();
  Future<void> save(int id);
  Future<void> clear();
}

abstract interface class Network {
  Future<bool> check();
  Stream<bool> watch();
}

class Session {
  const Session(this.auth, this.store, this.network);
  final AuthRepository auth;
  final SessionStore store;
  final Network network;

  Future<Profile?> restore() async {
    final id = await store.read();
    if (id == null) return null;
    final user = await auth.find(id);
    if (user == null) await store.clear();
    return user;
  }

  Future<Profile> login(String email, String password) async {
    if (!await network.check().timeout(
      const Duration(seconds: 8),
      onTimeout: () => false,
    )) {
      throw const OfflineError();
    }
    final user = await auth.login(email, password);
    await store.save(user.id);
    return user;
  }

  Future<void> logout() => store.clear();
}
