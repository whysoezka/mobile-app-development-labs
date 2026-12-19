import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:my_project/data/room_dto.dart';
import 'package:my_project/domain/models.dart';

class RoomsApi {
  const RoomsApi(this.client);
  final http.Client client;
  static const _repo = 'whysoezka/mobile-app-development-labs';
  static const _branch = 'feature/lab-5-network';
  static const _file = 'data/rooms.json';

  Future<List<Room>> fetch() async {
    try {
      final response = await _request();
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw UserError('Сервер повернув HTTP ${response.statusCode}.');
      }
      try {
        return RoomDto.parse(utf8.decode(response.bodyBytes));
      } on Object {
        throw const UserError('Сервер надіслав некоректні дані кімнат.');
      }
    } on UserError {
      rethrow;
    } on TimeoutException {
      throw const UserError('Час очікування відповіді минув.');
    } catch (_) {
      throw const UserError('Не вдалося зв’язатися із сервером.');
    }
  }

  Future<http.Response> _request() async {
    const headers = {'Accept': 'application/vnd.github.raw+json'};
    final uri = Uri.https('api.github.com', '/repos/$_repo/contents/$_file', {
      'ref': _branch,
    });
    final result = await client
        .get(uri, headers: headers)
        .timeout(const Duration(seconds: 6));
    if (![403, 404, 429].contains(result.statusCode)) return result;
    // The feature branch can be removed after merge. Raw also handles quota.
    final ref = result.statusCode == 404 ? 'main' : _branch;
    final raw = Uri.https('raw.githubusercontent.com', '/$_repo/$ref/$_file');
    return client.get(raw).timeout(const Duration(seconds: 5));
  }
}
