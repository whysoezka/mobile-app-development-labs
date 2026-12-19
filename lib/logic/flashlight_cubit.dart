import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_flashlight_plugin/my_flashlight_plugin.dart';

class FlashlightCubit extends Cubit<TorchResult?> {
  FlashlightCubit(this._toggle) : super(null);
  final Future<TorchResult> Function() _toggle;

  Future<void> toggle() async {
    if (isClosed || state == TorchResult.busy) return;
    emit(TorchResult.busy);
    try {
      final result = await _toggle();
      if (!isClosed) {
        emit(result == TorchResult.busy ? TorchResult.unavailable : result);
      }
    } catch (_) {
      if (!isClosed) emit(TorchResult.unavailable);
    }
  }
}
