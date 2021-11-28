import 'package:equitare/src/bloc/application_bloc.dart';
import 'package:equitare/src/ui/map.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'floating_search_bar.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    final applicationBlock = Provider.of<ApplicationBloc>(context);

    return Scaffold(
        resizeToAvoidBottomInset: false,
        drawer: Drawer(
          child: Container(
            width: 200,
          ),
        ),
        body: (applicationBlock.currentPosition == null)
            ? const Center(
                child: CircularProgressIndicator(),
              )
            : Stack(
                fit: StackFit.expand,
                children: [
                  buildMap(),
                  buildFloatingSearchBar(),
                ],
              ));
  }

  Widget buildMap() {
    return const Map();
  }
}
