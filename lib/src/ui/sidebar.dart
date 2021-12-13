import 'package:equitare/src/bloc/application_bloc.dart';
import 'package:equitare/src/bloc/search_bloc.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:weather_icons/weather_icons.dart';

class Sidebar extends StatelessWidget {
  const Sidebar({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) => Consumer2<ApplicationBloc, SearchBloc>(
      builder: (_, appBloc, searchBloc, __) => SizedBox(
          width: 200,
          child: Column(children: [
            const SizedBox(height: 50),
            BoxedIcon(appBloc.weather.icon(), size: 30),
            const SizedBox(height: 10),
            Text(appBloc.weather.description()),
            const Divider(),
            Column(
              children: [
                RadioListTile<SearchServices>(
                  title: const Text('Google'),
                  value: SearchServices.google,
                  groupValue: searchBloc.searchService,
                  onChanged: searchBloc.onSetSearchService,
                  controlAffinity: ListTileControlAffinity.trailing,
                ),
                RadioListTile<SearchServices>(
                  title: const Text('Yandex'),
                  value: SearchServices.yandex,
                  groupValue: searchBloc.searchService,
                  onChanged: searchBloc.onSetSearchService,
                  controlAffinity: ListTileControlAffinity.trailing,
                ),
                RadioListTile<SearchServices>(
                  title: const Text('OpenStreetMap'),
                  value: SearchServices.osm,
                  groupValue: searchBloc.searchService,
                  onChanged: searchBloc.onSetSearchService,
                  controlAffinity: ListTileControlAffinity.trailing,
                ),
                RadioListTile<SearchServices>(
                  title: const Text('MapBox'),
                  value: SearchServices.mapbox,
                  groupValue: searchBloc.searchService,
                  onChanged: searchBloc.onSetSearchService,
                  controlAffinity: ListTileControlAffinity.trailing,
                ),
                RadioListTile<SearchServices>(
                  title: const Text('DaData'),
                  value: SearchServices.dadata,
                  groupValue: searchBloc.searchService,
                  onChanged: searchBloc.onSetSearchService,
                  controlAffinity: ListTileControlAffinity.trailing,
                ),
              ],
            )
          ])));
}
