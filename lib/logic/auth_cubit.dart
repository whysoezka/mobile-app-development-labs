import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_project/domain/models.dart';
import 'package:my_project/domain/session.dart';

final class AuthState {
  const AuthState({this.loading = false, this.user});
  final bool loading;
  final Profile? user;
}

class AuthCubit extends Cubit<AuthState> {
  AuthCubit(this._session) : super(const AuthState(loading: true));
  final Session _session;

  Future<void> restore() async {
    Profile? user;
    try {
      user = await _session.restore();
    } catch (_) {
      user = null;
    }
    if (!isClosed) emit(AuthState(user: user));
  }

  Future<void> login(String email, String password) async {
    final user = await _session.login(email, password);
    if (!isClosed) emit(AuthState(user: user));
  }

  Future<void> register(String name, String email, String password) =>
      _session.auth.register(name, email, password);

  Future<void> logout() async {
    await _session.logout();
    if (!isClosed) emit(const AuthState());
  }
}
