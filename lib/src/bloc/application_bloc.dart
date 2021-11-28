import 'dart:async';

import 'package:equitare/src/models/place.dart';
import 'package:equitare/src/service/geolocator_service.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class ApplicationBloc with ChangeNotifier {
  final _geolocatorService = GeolocatorService();
  final Completer<GoogleMapController> mapController = Completer();
  final Map<String, Circle> _circles = {};
  final StreamController<Place> selectedPlace;

  Position? currentPosition;
  List<Place>? searchResults;
  bool showPosition = true;
  bool passenger = true;

  get circles => _circles.values.toSet();

  get currentLocation =>
      LatLng(currentPosition!.latitude, currentPosition!.longitude);

  ApplicationBloc(this.selectedPlace) {
    selectedPlace.stream.listen((place) {
      _goToPlace(place);
    });
    setCurrentPosition();
  }

  setCurrentPosition() async {
    currentPosition = await _geolocatorService.getCurrentLocation();
    notifyListeners();
  }

  Future<void> _goToPlace(Place place) async {
    final GoogleMapController controller = await mapController.future;
    controller.animateCamera(CameraUpdate.newCameraPosition(CameraPosition(
        target:
            LatLng(place.geometry.location.lat, place.geometry.location.lng),
        zoom: 16)));
  }
}
