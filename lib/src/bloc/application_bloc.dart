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
  final Set<Circle> circles = {};
  final StreamController<Place> _selectedPlace;

  Position? currentPosition;
  Circle? targetCircle;
  bool passenger = true;
  bool showPosition = false;
  bool _showPositionAfterMove = false;
  static const zoom = 16.0;

  get currentLocation =>
      LatLng(currentPosition!.latitude, currentPosition!.longitude);

  LatLng _location(Location l) => LatLng(l.lat, l.lng);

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
    final l = _location(place.geometry.location);
    developer.log('_goToPlace("${place.name}" $l)');
    final controller = await _mapController.future;
    await controller.animateCamera(
        CameraUpdate.newCameraPosition(CameraPosition(target: l, zoom: zoom * 0.97)));
    showPosition = false;
    _placeTargetCircle(l);
    notifyListeners();
  }

  void goHome() async {
    developer.log('goHome()');
    panelController.close();
    _showPositionAfterMove = true;
    final controller = await _mapController.future;
    await controller.animateCamera(CameraUpdate.newCameraPosition(
        CameraPosition(target: currentLocation, zoom: zoom)));
    _clearTarget();
  }

  void onMapCreated(GoogleMapController controller) {
    developer.log('onMapCreated()');
    _mapController.complete(controller);
    showPosition = true;
    notifyListeners();
  }

  void onMapTap(LatLng point) {
    developer.log('onMapTap()');
    if (panelController.isPanelOpen) {
      panelController.close();
    } else {
      panelController.open();
    }
    _placeTargetCircle(point);
    notifyListeners();
  }

  void _placeTargetCircle(LatLng point, {double radius = 250.0}) {
    targetCircle = Circle(
        circleId: const CircleId('target'),
        fillColor: Colors.blue.withOpacity(0.5),
        strokeWidth: 1,
        radius: radius,
        center: point);
    circles.clear();
    circles.add(targetCircle!);
  }

  void _clearTarget({bool notify = true}) {
    targetCircle = null;
    circles.clear();
    if (notify) notifyListeners();
  }

  void onCameraMoveStarted() {
  }

  void onCameraIdle() {
    developer.log('onCameraIdle()');
    if (!_showPositionAfterMove) return;

    _showPositionAfterMove = false;
    showPosition = true;
    notifyListeners();
  }
}
