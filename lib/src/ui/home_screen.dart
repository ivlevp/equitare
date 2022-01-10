import 'package:equitare/src/bloc/application_bloc.dart';
import 'package:equitare/src/ui/map.dart';
import 'package:equitare/src/ui/ride_details.dart';
import 'package:equitare/src/ui/search_bar.dart';
import 'package:equitare/src/ui/sidebar.dart';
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
            resizeToAvoidBottomInset: false,
            drawer: const Drawer(child: Sidebar()),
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
                            onVolumeChangeListener: appBloc.onVolumeChanged),
                      ],
                    )),
            floatingActionButton:
                Column(mainAxisAlignment: MainAxisAlignment.end, children: [
              if (appBloc.showAddRideButton)
                FloatingActionButton(
                  child: const Icon(Icons.check_outlined),
                  onPressed: appBloc.onAddRide,
                  heroTag: null,
                ),
              if (appBloc.showDeleteRideButton)
                const SizedBox(
                  height: 10,
                ),
              if (appBloc.showDeleteRideButton)
                FloatingActionButton(
                  child: const Icon(Icons.delete),
                  onPressed: appBloc.onDeleteRide,
                  heroTag: null,
                ),
//              Text(appBloc.debugData),
            ]),
            floatingActionButtonLocation:
                FloatingActionButtonLocation.startFloat));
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
