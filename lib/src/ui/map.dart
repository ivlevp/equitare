import 'package:equitare/src/bloc/application_bloc.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';

class Map extends StatelessWidget {
  const Map({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) => Consumer<ApplicationBloc>(
      builder: (_, appBloc, __) => Stack(children: [
            GoogleMap(
              onMapCreated: appBloc.onMapCreated,
              onCameraIdle: appBloc.onCameraIdle,
              onCameraMove: appBloc.onCameraMove,
              onCameraMoveStarted: appBloc.onCameraMoveStarted,
              onTap: appBloc.onMapTap,
              minMaxZoomPreference:
                  const MinMaxZoomPreference(5.0, ApplicationBloc.zoomHome),
              myLocationEnabled: false,
              myLocationButtonEnabled: false,
              zoomControlsEnabled: true,
              markers: appBloc.mapService.markers,
              polygons: appBloc.mapService.polygons,
              circles: appBloc.mapService.circles,
              polylines: appBloc.mapService.polylines,
              initialCameraPosition: CameraPosition(
                target: appBloc.currentLatLng,
                zoom: ApplicationBloc.zoomHome,
              ),
            ),
            /*
            if (appBloc.showPosition)
              FractionallySizedBox(
                  heightFactor: 0.5,
                  alignment: Alignment.topCenter,
                  child: Container(
                      alignment: Alignment.bottomCenter,
                      child: const Icon(Icons.person_pin_circle_outlined,
                          color: Colors.purple, size: 50)))
             */
          ]));
}
