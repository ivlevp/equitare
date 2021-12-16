import 'package:equitare/src/bloc/application_bloc.dart';
import 'package:equitare/src/bloc/search_bloc.dart';
import 'package:equitare/src/models/user.dart';
import 'package:equitare/src/service/globals.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:weather_icons/weather_icons.dart';

class Sidebar extends StatelessWidget {
  const Sidebar({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) => Consumer2<ApplicationBloc, SearchBloc>(
      builder: (_, appBloc, searchBloc, __) => SizedBox(
          width: 150,
          child: Column(children: [
            const SizedBox(height: 50),
            BoxedIcon(appBloc.weather.icon(), size: 30),
            const SizedBox(height: 10),
            Text(appBloc.weather.description()),
            const SizedBox(height: 10),
            const Divider(),
            Column(
              children: [
                for (var service in SearchServices.values)
                  RadioListTile<SearchServices>(
                    title: Text(service.name),
                    value: service,
                    groupValue: searchBloc.searchService,
                    onChanged: searchBloc.onSetSearchService,
                    controlAffinity: ListTileControlAffinity.trailing,
                  ),
              ],
            ),
            const Divider(),
            Flexible(
                child: ListView(children: [
              for (var user in EqUser.values)
                RadioListTile<EqUser>(
                  title: Text(user.name),
                  visualDensity: const VisualDensity(
                      vertical: VisualDensity.minimumDensity),
                  value: user,
                  groupValue: EqUser.values[Globals().user.id],
                  onChanged: appBloc.onSetUser,
                ),
            ])),
          ])));
}
