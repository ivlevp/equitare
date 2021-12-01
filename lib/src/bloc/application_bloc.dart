import 'dart:async';
import 'dart:developer' as developer;

import 'package:equitare/src/models/location.dart';
import 'package:equitare/src/models/place.dart';
import 'package:equitare/src/service/geolocator_service.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:sliding_up_panel/sliding_up_panel.dart';

class ApplicationBloc with ChangeNotifier {
  final _geolocatorService = GeolocatorService();
  final panelController = PanelController();
  final _mapController = Completer();
  final Completer<Location> _currentLocation;
  final Map<String, Circle> _circles = {};
  final StreamController<Place> _selectedPlace;

  Position? currentPosition;
  bool passenger = true;
  bool showPosition = false;
  bool _showPositionAfterMove = false;
  static const zoom = 16.0;

  get circles => _circles.values.toSet();

  get currentLocation =>
      LatLng(currentPosition!.latitude, currentPosition!.longitude);

  ApplicationBloc(this._selectedPlace, this._currentLocation) {
    _selectedPlace.stream.listen((place) {
      _goToPlace(place);
    });
    _setCurrentPosition();
  }

  void _setCurrentPosition() async {
    currentPosition = await _geolocatorService.getCurrentLocation();
    _currentLocation.complete(Location(
        lat: currentPosition!.latitude, lng: currentPosition!.longitude));
    notifyListeners();
  }

  void _goToPlace(Place place) async {
    developer.log(
        '_goToPlace("${place.name}" ${place.geometry.location.lat} ${place.geometry.location.lng})');
    final controller = await _mapController.future;
    await controller.animateCamera(CameraUpdate.newCameraPosition(
        CameraPosition(
            target: LatLng(
                place.geometry.location.lat, place.geometry.location.lng),
            zoom: zoom)));
    showPosition = false;
    notifyListeners();
  }

  void goHome() async {
    developer.log('goHome()');
    panelController.close();
    _showPositionAfterMove = true;
    final controller = await _mapController.future;
    await controller.animateCamera(CameraUpdate.newCameraPosition(
        CameraPosition(target: currentLocation, zoom: zoom)));
  }

  void onMapTap(LatLng point) {
    developer.log('onMapTap()');
    if (panelController.isPanelOpen) {
      panelController.close();
    } else {
      panelController.open();
    }
  }

  void onMapCreated(GoogleMapController controller) {
    developer.log('onMapCreated()');
    _mapController.complete(controller);
    showPosition = true;
    notifyListeners();
  }

  void onCameraIdle() {
    developer.log('onCameraIdle()');
    if (!_showPositionAfterMove) return;

    _showPositionAfterMove = false;
    showPosition = true;
    notifyListeners();
  }
}
