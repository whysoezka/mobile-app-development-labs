import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:http/http.dart' as http;
import 'package:my_project/domain/session.dart';

class Internet implements Network {
  Internet(this._client);
  final http.Client _client;
  final _link = Connectivity();

  Future<bool> _probe(String host) async {
    const timeout = Duration(seconds: 3);
    try {
      final request = http.Request('GET', Uri.https(host, '/generate_204'))
        ..followRedirects = false;
      final response = await _client.send(request).timeout(timeout);
      await response.stream.drain<void>().timeout(timeout);
      return response.statusCode == 204;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> check() async {
    try {
      final links = await _link.checkConnectivity();
      if (links.contains(ConnectivityResult.none)) return false;
    } catch (_) {
      // If the platform cannot report its link, still check reachability.
    }
    if (await _probe('connectivitycheck.gstatic.com')) return true;
    return _probe('www.google.com');
  }

  @override
  Stream<bool> watch() {
    final events = StreamController<bool>();
    StreamSubscription<List<ConnectivityResult>>? subscription;
    Timer? poll;
    var generation = 0;
    var active = true;

    Future<void> refresh() async {
      final ticket = ++generation;
      final online = await check().timeout(
        const Duration(seconds: 7),
        onTimeout: () => false,
      );
      if (active && generation == ticket) events.add(online);
    }

    events.onListen = () {
      subscription = _link.onConnectivityChanged.listen((links) {
        if (links.contains(ConnectivityResult.none)) {
          generation++;
          if (active) events.add(false);
        } else {
          unawaited(refresh());
        }
      }, onError: (Object error) => refresh());
      poll = Timer.periodic(const Duration(seconds: 10), (_) => refresh());
      unawaited(refresh());
    };
    events.onCancel = () async {
      active = false;
      poll?.cancel();
      await subscription?.cancel();
    };
    return events.stream.distinct();
  }
}
