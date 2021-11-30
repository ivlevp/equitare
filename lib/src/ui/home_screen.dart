import 'package:equitare/src/bloc/application_bloc.dart';
import 'package:equitare/src/ui/floating_search_bar.dart';
import 'package:equitare/src/ui/map.dart';
import 'package:equitare/src/ui/ride_details.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sliding_up_panel/sliding_up_panel.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    const BorderRadiusGeometry radius = BorderRadius.only(
      topLeft: Radius.circular(12.0),
      topRight: Radius.circular(12.0),
    );

    return Consumer<ApplicationBloc>(
        builder: (_, appBloc, __) => Scaffold(
              resizeToAvoidBottomInset: false,
              drawer: Drawer(
                child: Container(
                  width: 200,
                ),
              ),
              body: (appBloc.currentPosition == null)
                  ? const Center(
                      child: CircularProgressIndicator(),
                    )
                  : SlidingUpPanel(
                      borderRadius: radius,
                      renderPanelSheet: false,
                      minHeight: 0,
                      maxHeight: 200,
                      defaultPanelState: PanelState.CLOSED,
                      controller: appBloc.panelController,
                      panel: _floatingPanel(),
                      body: Stack(
                        fit: StackFit.expand,
                        children: [
                          _buildMap(appBloc),
                          buildFloatingSearchBar(appBloc.goHome),
                        ],
                      )),
            ));
  }

  Widget _buildMap(ApplicationBloc appBloc) {
    return Stack(children: [
      const Map(),
      if (appBloc.showPosition)
        FractionallySizedBox(
            heightFactor: 0.5,
            alignment: Alignment.topCenter,
            child: Container(
                alignment: Alignment.bottomCenter,
                child: const Icon(Icons.person_pin_circle_outlined, color: Colors.purple, size: 50)))
    ]);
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
