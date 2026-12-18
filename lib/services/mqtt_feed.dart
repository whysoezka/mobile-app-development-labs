import 'dart:async';

import 'package:mqtt_client/mqtt_client.dart';
import 'package:my_project/domain/reading.dart';
import 'package:my_project/services/broker.dart';

class MqttFeed implements Sensor {
  const MqttFeed({this.host = broker, this.port = brokerPort});
  final String host;
  final int port;

  @override
  Stream<SensorState> watch() {
    final output = StreamController<SensorState>();
    var active = true;
    Timer? retry;
    void Function()? disconnect;
    late Future<void> Function() connect;

    connect = () async {
      if (!active) return;
      final client = newClient(host, port);
      StreamSubscription<List<MqttReceivedMessage<MqttMessage>>>? packets;
      Timer? ack;
      var stopped = false;
      void stop() {
        if (stopped) return;
        stopped = true;
        ack?.cancel();
        client.onDisconnected = null;
        unawaited(packets?.cancel());
        client.disconnect();
        if (active) {
          output.add(const SensorState(Stage.retry));
          retry = Timer(const Duration(seconds: 4), connect);
        }
      }

      void receive(List<MqttReceivedMessage<MqttMessage>> batch) {
        for (final packet in batch) {
          if (packet.topic != topic || stopped || !active) continue;
          final message = packet.payload;
          if (message is! MqttPublishMessage) continue;
          final value = Reading.parse(message.payload.message);
          output.add(
            value == null
                ? const SensorState(Stage.invalid)
                : SensorState(Stage.ready, value),
          );
        }
      }

      disconnect = stop;
      output.add(const SensorState(Stage.connecting));
      try {
        final status = await client.connect();
        if (stopped || !active) {
          client.disconnect();
          return;
        }
        if (status?.state != MqttConnectionState.connected) {
          stop();
          return;
        }
        client.onDisconnected = stop;
        client.onSubscribeFail = (_) => stop();
        client.onSubscribed = (_) {
          ack?.cancel();
          if (!stopped && active) output.add(const SensorState(Stage.ready));
        };
        packets = client.updates!.listen(
          receive,
          onError: (Object error) => stop(),
          onDone: stop,
        );
        ack = Timer(const Duration(seconds: 8), stop);
        client.subscribe(topic, MqttQos.atMostOnce);
      } catch (_) {
        stop();
      }
    };
    output.onListen = connect;
    output.onCancel = () {
      active = false;
      retry?.cancel();
      disconnect?.call();
    };
    return output.stream;
  }
}
