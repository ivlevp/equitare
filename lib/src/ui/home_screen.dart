import 'package:equitare/src/bloc/application_bloc.dart';
import 'package:equitare/src/ui/floating_search_bar.dart';
import 'package:equitare/src/ui/map.dart';
import 'package:equitare/src/ui/ride_details.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sliding_up_panel/sliding_up_panel.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    final appBlock = Provider.of<ApplicationBloc>(context);
    const BorderRadiusGeometry radius = BorderRadius.only(
      topLeft: Radius.circular(12.0),
      topRight: Radius.circular(12.0),
    );

    return Scaffold(
      resizeToAvoidBottomInset: false,
      drawer: Drawer(
        child: Container(
          width: 200,
        ),
      ),
      body: (appBlock.currentPosition == null)
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : SlidingUpPanel(
              borderRadius: radius,
              renderPanelSheet: false,
              minHeight: 0,
              maxHeight: 200,
              defaultPanelState: PanelState.CLOSED,
              controller: appBlock.panelController,
              panel: _floatingPanel(),
              body: Stack(
                fit: StackFit.expand,
                children: [
                  const Map(),
                  buildFloatingSearchBar(),
                ],
              )),
    );
  }

  Widget _floatingPanel() {
    return Container(
        decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.all(Radius.circular(12.0)),
            boxShadow: [
              BoxShadow(
                blurRadius: 10.0,
                color: Colors.grey,
              ),
            ]),
        margin: const EdgeInsets.all(12.0),
        child: const RideDetails());
  }
}
