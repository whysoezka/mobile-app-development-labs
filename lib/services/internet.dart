import 'dart:async';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:my_project/domain/session.dart';

class Internet implements Network {
  final _link = Connectivity();

  Future<bool> _probe(String host) async {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 3);
    try {
      final request = await client
          .getUrl(Uri.https(host, '/generate_204'))
          .timeout(const Duration(seconds: 3));
      request.followRedirects = false;
      final response = await request.close().timeout(
        const Duration(seconds: 3),
      );
      return response.statusCode == 204;
    } catch (_) {
      return false;
    } finally {
      client.close(force: true);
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
