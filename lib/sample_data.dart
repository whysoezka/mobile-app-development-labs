import 'package:material_ui/material_ui.dart';

class Room {
  const Room(this.name, this.icon, this.temperature, this.humidity);

  final String name;
  final IconData icon;
  final String temperature;
  final int humidity;
}

const rooms = [
  Room('Вітальня', Icons.weekend_outlined, '22,4', 48),
  Room('Спальня', Icons.bed_outlined, '20,8', 52),
  Room('Кухня', Icons.kitchen_outlined, '23,1', 56),
  Room('Кабінет', Icons.desk_outlined, '21,6', 45),
];

const profileName = 'Андрій Луцко';
const profileEmail = 'andrii@example.com';
const homeName = 'Моя оселя';
