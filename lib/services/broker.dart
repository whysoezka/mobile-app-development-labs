import 'dart:math';

import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';

const broker = String.fromEnvironment(
  'MQTT_HOST',
  defaultValue: 'broker.hivemq.com',
);
const brokerPort = int.fromEnvironment('MQTT_PORT', defaultValue: 1883);
const topic = 'roomsense/kb410/4f4b7d1c/air';

MqttServerClient newClient(String host, int port) {
  final suffix = Random.secure().nextInt(1 << 30).toRadixString(16);
  final id = 'room-$suffix';
  return MqttServerClient.withPort(host, id, port, maxConnectionAttempts: 1)
    ..setProtocolV311()
    ..keepAlivePeriod = 15
    ..disconnectOnNoResponsePeriod = 8
    ..connectTimeoutPeriod = 5000
    ..socketTimeout = 5000
    ..connectionMessage = MqttConnectMessage()
        .withClientIdentifier(id)
        .startClean()
        .withWillQos(MqttQos.atMostOnce);
}
