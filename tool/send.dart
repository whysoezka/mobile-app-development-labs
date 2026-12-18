import 'dart:convert';
import 'dart:io';

import 'package:mqtt_client/mqtt_client.dart';
import 'package:my_project/services/broker.dart';

Future<void> main(List<String> args) async {
  final temp = double.tryParse(args.firstOrNull ?? '25.6');
  final humidity = int.tryParse(args.length < 2 ? '61' : args[1]);
  if (temp == null ||
      !temp.isFinite ||
      temp < -50 ||
      temp > 80 ||
      humidity == null ||
      humidity < 0 ||
      humidity > 100) {
    stderr.writeln('Example: dart run tool/send.dart 25.6 61');
    exitCode = 2;
    return;
  }
  final client = newClient(broker, brokerPort);
  final json = jsonEncode({'temperature': temp, 'humidity': humidity});
  stdout.writeln('MQTT $broker:$brokerPort\n$topic\n$json');
  try {
    final status = await client.connect();
    if (status?.state != MqttConnectionState.connected) {
      throw StateError('Broker unavailable');
    }
    final payload = MqttClientPayloadBuilder()..addString(json);
    final ack = client.published!.first.timeout(const Duration(seconds: 8));
    client.publishMessage(topic, MqttQos.atLeastOnce, payload.payload!);
    await ack;
    stdout.writeln('OK: broker acknowledged the message.');
  } catch (error) {
    stderr.writeln('Publish failed: $error');
    exitCode = 1;
  } finally {
    client.disconnect();
  }
}
