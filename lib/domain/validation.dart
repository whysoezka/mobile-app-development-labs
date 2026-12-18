import 'dart:convert';

import 'package:my_project/domain/models.dart';

abstract final class Validation {
  static final _email = RegExp(
    r'^[A-Za-z0-9_+%-]+(?:\.[A-Za-z0-9_+%-]+)*@'
    r'(?:[A-Za-z0-9](?:[A-Za-z0-9-]*[A-Za-z0-9])?\.)+[A-Za-z]{2,}$',
  );
  static final _name = RegExp(r"^\p{L}+(?:[ ’'ʼ-]\p{L}+)*$", unicode: true);

  static String? name(String? raw) {
    final s = raw?.trim() ?? '';
    if (s.isEmpty || s.length > 60 || !_name.hasMatch(s)) {
      return 'Введіть ім’я без цифр і зайвих символів.';
    }
    return null;
  }

  static String? email(String? raw) {
    final s = raw?.trim() ?? '';
    if (s.length > 254 || !_email.hasMatch(s)) {
      return 'Введіть пошту у форматі name@example.com.';
    }
    return null;
  }

  static String? password(String? raw) {
    final s = raw ?? '';
    if (s.trim().runes.length < 8) return 'Потрібно щонайменше 8 символів.';
    if (utf8.encode(s).length > 72 || s.contains('\x00')) {
      return 'Пароль має містити до 72 байтів без нульового символу.';
    }
    return null;
  }

  static String? roomName(String? raw) {
    final s = raw?.trim() ?? '';
    if (s.isEmpty || s.length > 40) return 'Назва має містити 1–40 символів.';
    return null;
  }

  static double? number(String? raw) =>
      double.tryParse((raw ?? '').trim().replaceAll(',', '.'));

  static String? temperature(String? raw) {
    final n = number(raw);
    if (n == null || !n.isFinite || n < -50 || n > 80) {
      return 'Температура від −50 до 80 °C.';
    }
    return null;
  }

  static String? humidity(String? raw) {
    final n = int.tryParse(raw?.trim() ?? '', radix: 10);
    if (n == null || n < 0 || n > 100) {
      return 'Введіть ціле число від 0 до 100.';
    }
    return null;
  }

  static void checkAccount(String address, String secret, {String? name}) {
    final message =
        (name == null ? null : Validation.name(name)) ??
        email(address) ??
        password(secret);
    if (message != null) throw UserError(message);
  }

  static void checkRoom(Room room) {
    final message =
        roomName(room.name) ??
        temperature(room.temperature.toString()) ??
        humidity(room.humidity.toString());
    if (message != null) throw UserError(message);
  }
}
