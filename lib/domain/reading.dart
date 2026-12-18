import 'dart:convert';

class Reading {
  const Reading(this.temperature, this.humidity);
  final double temperature;
  final int humidity;

  static Reading? parse(List<int> bytes) {
    if (bytes.length > 512) return null;
    try {
      final Object? data = jsonDecode(utf8.decode(bytes));
      if (data case {'temperature': final num t, 'humidity': final int h}) {
        if (t.isFinite && t >= -50 && t <= 80 && h >= 0 && h <= 100) {
          return Reading(t.toDouble(), h);
        }
      }
    } on FormatException {
      return null;
    }
    return null;
  }
}

enum Stage { connecting, ready, retry, offline, invalid }

class SensorState {
  const SensorState(this.stage, [this.reading]);
  final Stage stage;
  final Reading? reading;
}

abstract interface class Sensor {
  Stream<SensorState> watch();
}
