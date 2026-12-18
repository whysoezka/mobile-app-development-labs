import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:my_project/domain/session.dart';

class SecureSession implements SessionStore {
  static const _key = 'roomsense.active.user';
  static const _storage = FlutterSecureStorage();

  @override
  Future<int?> read() async {
    final raw = await _storage.read(key: _key);
    return int.tryParse(raw ?? '');
  }

  @override
  Future<void> save(int id) => _storage.write(key: _key, value: id.toString());

  @override
  Future<void> clear() => _storage.delete(key: _key);
}
