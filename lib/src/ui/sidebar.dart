import 'package:equitare/src/bloc/application_bloc.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:weather_icons/weather_icons.dart';

class Sidebar extends StatelessWidget {
  const Sidebar({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) => Consumer<ApplicationBloc>(
      builder: (_, appBloc, __) => SizedBox(
          width: 200,
          child: Column(children: [
            const SizedBox(height: 50),
            BoxedIcon(appBloc.weather.icon(), size: 30),
            const SizedBox(height: 10),
            Text(appBloc.weather.description())
          ])));
}
