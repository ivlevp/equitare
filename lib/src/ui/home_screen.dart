import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'floating_search_bar.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        resizeToAvoidBottomInset: false,
        drawer: Drawer(
          child: Container(
            width: 200,
          ),
        ),
        body: Stack(
          fit: StackFit.expand,
          children: [
            buildMap(),
            buildFloatingSearchBar(),
          ],
        ));
  }

  Widget buildMap() {
    return Container();
  }
}
