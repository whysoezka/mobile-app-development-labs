import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_flashlight_plugin/my_flashlight_plugin.dart';
import 'package:my_project/domain/reading.dart';
import 'package:my_project/domain/repositories.dart';
import 'package:my_project/domain/session.dart';
import 'package:my_project/logic/auth_cubit.dart';
import 'package:my_project/logic/connection_cubit.dart';
import 'package:my_project/logic/flashlight_cubit.dart';
import 'package:my_project/logic/rooms_cubit.dart';
import 'package:my_project/ui/app.dart';
import 'package:my_project/ui/widgets/sensor_panel.dart';

Widget compose({
  required RoomRepository rooms,
  required Session session,
  required Sensor sensor,
}) => MultiBlocProvider(
  providers: [
    BlocProvider(create: (_) => FlashlightCubit(MyFlashlightPlugin.toggle)),
    BlocProvider(create: (_) => ConnectionCubit(session.network)),
    BlocProvider(create: (_) => AuthCubit(session)..restore()),
  ],
  child: BlocBuilder<AuthCubit, AuthState>(
    builder: (context, auth) {
      final profile = auth.user;
      if (profile == null) return RoomSenseApp(loading: auth.loading);
      return BlocProvider(
        key: ValueKey(profile.id),
        create: (_) => RoomsCubit(rooms, profile.id)..refresh(),
        child: RoomSenseApp(
          user: profile,
          sensorBuilder: (context) => BlocBuilder<ConnectionCubit, bool?>(
            builder: (context, online) => BlocProvider(
              key: ValueKey(online),
              create: (_) => SensorCubit(sensor, online),
              child: const SensorPanel(),
            ),
          ),
        ),
      );
    },
  ),
);
