import 'dart:async';

import 'package:equitare/src/models/location.dart';
import 'package:equitare/src/models/place.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'bloc/application_bloc.dart';
import 'bloc/search_bloc.dart';
import 'ui/home_screen.dart';

class App extends StatelessWidget {
  App({Key? key}) : super(key: key);

  final StreamController<Place> selectedPlace = StreamController<Place>();
  final Completer<Location> currentLocation = Completer();

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
        providers: [
          ChangeNotifierProvider(
              create: (_) => ApplicationBloc(selectedPlace, currentLocation)),
          ChangeNotifierProvider(
              create: (_) => SearchBloc(selectedPlace, currentLocation)),
        ],
        child: MaterialApp(
          title: 'Equitare',
          theme: ThemeData(
            primarySwatch: Colors.blue,
          ),
          home: const HomeScreen(),
        ));
  }
}
