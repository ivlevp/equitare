import 'package:equitare/src/bloc/application_bloc.dart';
import 'package:equitare/src/models/place.dart';
import 'package:equitare/src/ui/map.dart';
import 'package:equitare/src/ui/ride_details.dart';
import 'package:equitare/src/ui/search_bar.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sliding_up_panel/sliding_up_panel.dart';
import 'package:volume_watcher/volume_watcher.dart';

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
          key: Place.scaffoldKey,
              resizeToAvoidBottomInset: false,
              drawer: Drawer(
                child: Container(
                  width: 200,
                ),
              ),
              body: (appBloc.currentLocationValue == null)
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
                          const Map(),
                          SearchBar(onGoHome: appBloc.goHome),
                          VolumeWatcher(
                            onVolumeChangeListener: appBloc.onVolumeChanged
                          ),
                        ],
                      )),
            ));
  }

  Widget _floatingPanel() => Container(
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
