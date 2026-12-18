class Profile {
  const Profile(this.id, this.name, this.email);
  final int id;
  final String name;
  final String email;
}

class Room {
  const Room(this.name, this.temperature, this.humidity, {this.id});
  final String name;
  final double temperature;
  final int humidity;
  final int? id;
}

class OfflineError extends UserError {
  const OfflineError() : super('Для входу потрібен інтернет.');
}

class UserError implements Exception {
  const UserError(this.message);
  final String message;
}
