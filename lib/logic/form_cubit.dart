import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_project/domain/models.dart';
import 'package:my_project/domain/validation.dart';
import 'package:my_project/logic/auth_cubit.dart';
import 'package:my_project/logic/rooms_cubit.dart';

final class FormStatus {
  const FormStatus({this.busy = false, this.error, this.createdEmail});
  final bool busy;
  final UserError? error;
  final String? createdEmail;
}

abstract class FormCubit extends Cubit<FormStatus> {
  FormCubit() : super(const FormStatus());

  Future<bool> submit() async {
    if (state.busy || isClosed) return false;
    emit(const FormStatus(busy: true));
    try {
      await persist();
      if (!isClosed) emit(const FormStatus());
      return true;
    } catch (e) {
      final error = e is UserError
          ? e
          : const UserError('Помилка локального сховища.');
      if (!isClosed) emit(FormStatus(error: error));
      return false;
    }
  }

  Future<void> persist();
}

class AccountFormCubit extends FormCubit {
  AccountFormCubit(this._auth, {required this.registration});
  final AuthCubit _auth;
  final bool registration;
  String name = '';
  String email = '';
  String password = '';

  void registered(String address) {
    email = address;
    password = '';
    emit(FormStatus(createdEmail: address));
  }

  @override
  Future<void> persist() async {
    if (registration) {
      await _auth.register(name, email, password);
    } else {
      await _auth.login(email, password);
    }
    password = '';
  }
}

class RoomFormCubit extends FormCubit {
  RoomFormCubit(this._rooms, Room? room)
    : _id = room?.id,
      name = room?.name ?? '',
      temperature = room?.temperature.toString() ?? '',
      humidity = room?.humidity.toString() ?? '';
  final RoomsCubit _rooms;
  final int? _id;
  String name;
  String temperature;
  String humidity;
  @override
  Future<void> persist() async {
    final problem =
        Validation.roomName(name) ??
        Validation.temperature(temperature) ??
        Validation.humidity(humidity);
    if (problem != null) throw UserError(problem);
    await _rooms.save(
      Room(
        name.trim(),
        Validation.number(temperature)!,
        int.parse(humidity.trim(), radix: 10),
        id: _id,
      ),
    );
  }
}
