import 'dart:convert';

import 'package:my_project/domain/models.dart';
import 'package:my_project/domain/validation.dart';

class RoomDto {
  const RoomDto(this.room);
  final Room room;

  factory RoomDto.fromJson(Object? json) {
    if (json case {
      'name': final String name,
      'temperature': final num temperature,
      'humidity': final int humidity,
    }) {
      final room = Room(name.trim(), temperature.toDouble(), humidity);
      Validation.checkRoom(room);
      return RoomDto(room);
    }
    throw const FormatException();
  }

  Map<String, Object> toJson() => {
    'name': room.name,
    'temperature': room.temperature,
    'humidity': room.humidity,
  };

  static List<Room> parse(String source) {
    final Object? values = jsonDecode(source);
    if (values is! List<Object?>) throw const FormatException();
    final names = <String>{};
    return values.map((value) {
      final room = RoomDto.fromJson(value).room;
      if (!names.add(room.name)) throw const FormatException();
      return room;
    }).toList();
  }
}
