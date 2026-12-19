import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_project/domain/reading.dart';
import 'package:my_project/domain/session.dart';

class ConnectionCubit extends Cubit<bool?> {
  ConnectionCubit(Network network) : super(null) {
    _subscription = network.watch().distinct().listen(
      emit,
      onError: (Object _) => emit(false),
    );
  }
  late final StreamSubscription<bool> _subscription;
  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}

class SensorCubit extends Cubit<SensorState> {
  SensorCubit(Sensor sensor, bool? online)
    : super(SensorState(online == false ? Stage.offline : Stage.connecting)) {
    if (online == true) {
      _subscription = sensor.watch().listen(
        emit,
        onError: (Object _) => emit(const SensorState(Stage.retry)),
      );
    }
  }
  StreamSubscription<SensorState>? _subscription;
  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
