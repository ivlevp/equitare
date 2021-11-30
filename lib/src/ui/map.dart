import 'package:equitare/src/bloc/application_bloc.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';

class Map extends StatelessWidget {
  const Map({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<ApplicationBloc>(
        builder: (_, appBloc, __) => Stack(children: [
              _buildMap(appBloc),
              if (appBloc.showPosition)
                FractionallySizedBox(
                    heightFactor: 0.5,
                    alignment: Alignment.topCenter,
                    child: Container(
                        alignment: Alignment.bottomCenter,
                        child: const Icon(Icons.person_pin_circle_outlined,
                            color: Colors.purple, size: 50)))
            ]));
  }

  Widget _buildMap(ApplicationBloc appBloc) {
    //double mapWidth = MediaQuery.of(context).size.width;
    //double mapHeight = MediaQuery.of(context).size.height;
    //double iconSize = 40.0;

    var _googleMap = GoogleMap(
        onMapCreated: appBloc.onMapCreated,
        onCameraIdle: appBloc.onCameraIdle,
        myLocationEnabled: true,
        myLocationButtonEnabled: false,
        zoomControlsEnabled: true,
        circles: appBloc.circles,
        initialCameraPosition: CameraPosition(
          target: appBloc.currentLocation,
          zoom: 16.0,
        ),
        onTap: (LatLng point) {
          appBloc.onMapTap(point);
          /* TODO onTap
          appBloc.showPosition = !appBloc.showPosition;
          if (!appBloc.passenger) return;

          appBloc.onMapTap(point);
          if (appState._onRideDetails) return;

          final DateTime start = DateTime.now();
          appState._rideTime = RangeValues(
            start.hour * 60.0 + start.minute,
            start.hour * 60.0 + start.minute + 15,
          );
          appState._rideMinTime = appState._rideTime.start.round();

          appState._onRideDetails = true;
          showBottomSheet(
                  context: context,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10.0)),
                  elevation: 25,
                  builder: (context) => _buildRideDetails(context, point))
              .closed
              .then((value) {
            appState._onRideDetails = false;
            */
        });

    /*
    return Stack(alignment: const Alignment(0.0, 0.0), children: [
      SizedBox(width: mapWidth, height: mapHeight, child: _googleMap),
      if (appState._showPosition)
        Positioned(
          top: 10,
          right: 100,
          child: Icon(Icons.person_pin_circle, size: iconSize),
        ),
    ]);
    */

    return _googleMap;
  }
}
/*
  static String getTimeString(int value) {
    final int hour = value ~/ 60;
    final int minutes = value % 60;
    return '${hour.toString().padLeft(2, "0")}:${minutes.toString().padLeft(2, "0")}';
  }

  Widget _buildRideDetails(BuildContext context, LatLng point) {
    final appBloc = Provider.of<ApplicationBloc>(context);

    return SizedBox(
        height: 200,
        child: Column(
          children: [
            Slider(
              value: appState._radius,
              min: 50,
              max: 500,
              divisions: 9,
              activeColor: Colors.blue.withOpacity(0.54),
              inactiveColor: Colors.blue.withOpacity(0.12),
              label: "${appState._radius.round()}Рј",
              onChanged: (value) {
                appState.setRadius(value);
              },
            ),
            RangeSlider(
                values: appState._rideTime,
                min: appState._rideMinTime.toDouble(),
                max: 1440,
                divisions: 96,
                labels: RangeLabels(
                  getTimeString(appState._rideTime.start.round()),
                  getTimeString(appState._rideTime.end.round()),
                ),
                onChanged: (values) {
                  appState.setRideTime(values);
                }),
            Text(
              "Р’С‹РµР·Рґ СЃ ${getTimeString(appState._rideTime.start.round())} РїРѕ ${getTimeString(appState._rideTime.end.round())}",
            ),
            const SizedBox(height: 10),
            _buildPriceRow(context)
          ],
        ));
  }

  Widget _buildPriceRow(BuildContext context) {
    final ApplicationState appState = Provider.of<ApplicationState>(context);
    return Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Row(children: [
        IconButton(
          icon: const Icon(Icons.remove),
          onPressed: () => appState.decPrice(),
        ),
        TextFormField(
          initialValue: appState._price.toString(),
          maxLines: 1,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
              constraints: BoxConstraints.tightFor(width: 80.0),
              border: OutlineInputBorder(),
              labelText: "Р¦РµРЅР°",
              suffixText: "Р "),
        ),
        IconButton(
          icon: const Icon(Icons.add),
          onPressed: () => appState.incPrice(),
        )
      ]),
      Row(mainAxisAlignment: MainAxisAlignment.end, children: [
        FloatingActionButton(
            child: const Icon(Icons.add, color: Colors.white),
            onPressed: () {
              appState.submitRide();
              Navigator.pop(context);
              ScaffoldMessenger.of(context).hideCurrentSnackBar();
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                  behavior: SnackBarBehavior.floating,
                  content: Text(
                      "Р’Р°С€Р° РїРѕРµР·РґРєР° Р·Р°РїР»Р°РЅРёСЂРѕРІР°РЅР°. РћР¶РёРґР°Р№С‚Рµ РїСЂРёРіР»Р°С€РµРЅРёСЏ.")));
            })
      ]),
    ]);
  }
}
*/
