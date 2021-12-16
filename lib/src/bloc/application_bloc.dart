import 'dart:async';
import 'dart:developer' as developer;

import 'package:equitare/src/models/location.dart';
import 'package:equitare/src/models/place.dart';
import 'package:equitare/src/models/user.dart';
import 'package:equitare/src/service/backendless_service.dart';
import 'package:equitare/src/service/geo_math.dart';
import 'package:equitare/src/service/geolocator_service.dart';
import 'package:equitare/src/service/globals.dart';
import 'package:equitare/src/service/weather_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:sliding_up_panel/sliding_up_panel.dart';

class ApplicationBloc with ChangeNotifier {
  ApplicationBloc(this._selectedPlace, this.currentLocation) {
    user = EqUser.sofia;
    _selectedPlace.stream.listen(_goToPlace);
    _passengerRides.stream.listen(onNewPassengerRide);

    _databaseService = BackendlessService(passengerRides: _passengerRides.sink);

    currentLocation.stream.listen((location) {
      currentLocationValue = location;
      weather.init(location);
    });

    _setCurrentPosition();
  }

  final _geolocatorService = GeolocatorService();
  final panelController = PanelController();
  late BackendlessService _databaseService;
  final StreamController<Location> currentLocation;
  final StreamController<PassengerRide> _passengerRides =
      StreamController<PassengerRide>();
  final _mapController = Completer();
  final Set<Circle> circles = {};
  final Set<Polyline> polygons = {};
  final StreamController<Place> _selectedPlace;
  final WeatherService weather = WeatherService();

  Location? currentLocationValue;
  Circle? targetCircle;
  bool passenger = true;
  bool showPosition = false;
  bool _showPositionAfterMove = false;
  static const zoomHome = 16.0;
  bool hasShownGotoPlaceHint = false;
  late EqUser user;
  var _volumeLevel = 0.0;

  LatLng get currentLatLng => currentLocationValue!.isEmpty
      ? const LatLng(0.0, 0.0)
      : GeoMath.latLng(currentLocationValue!);

  void _setCurrentPosition() async {
    try {
      currentLocation.sink.add(await _geolocatorService.getCurrentLocation());
    } on Exception catch (_) {
      currentLocation.sink.add(Location.empty());
    }
    _geolocatorService.subscribeLocationChange(currentLocation.sink);

    notifyListeners();
  }

/*
  void _showViewportRectanglesDebug(Place place) {
    LatLngBounds _latLngBounds(equitare.Viewport viewport) => LatLngBounds(
      southwest: _latLng(viewport.southwest),
      northeast: _latLng(viewport.northeast));


    polygons.clear();
    var b = _latLngBounds(place.geometry.viewport);

    {
      Polyline p =
          Polyline(polylineId: const PolylineId('asd'), width: 3, points: [
        LatLng(b.southwest.latitude, b.southwest.longitude),
        LatLng(b.southwest.latitude, b.northeast.longitude),
        LatLng(b.northeast.latitude, b.northeast.longitude),
        LatLng(b.northeast.latitude, b.southwest.longitude),
        LatLng(b.southwest.latitude, b.southwest.longitude),
      ]);
      polygons.add(p);
    }
    {
      final placeSize = _placeWidth(place.geometry.viewport);
      b = GeoMath.bounds(_latLng(place.geometry.location), placeSize / 2.0);
      Polyline p = Polyline(
          polylineId: const PolylineId('asd2'),
          width: 3,
          color: Colors.purple,
          points: [
            LatLng(b.southwest.latitude, b.southwest.longitude),
            LatLng(b.southwest.latitude, b.northeast.longitude),
            LatLng(b.northeast.latitude, b.northeast.longitude),
            LatLng(b.northeast.latitude, b.southwest.longitude),
            LatLng(b.southwest.latitude, b.southwest.longitude),
          ]);
      polygons.add(p);
    }
  }
*/
  void _goToPlace(Place place) async {
    final targetLatLng = GeoMath.latLng(place.geometry.location);
    final distance = GeoMath.distance(
        currentLocationValue!.lat,
        currentLocationValue!.lng,
        targetLatLng.latitude,
        targetLatLng.longitude);
    developer
        .log('_goToPlace("${place.name}" $targetLatLng distance=$distance)');
    developer.log('viewport=${place.geometry.viewport.toJson()}');

    var placeWidth = GeoMath.viewportWidth(place.geometry.viewport);
    if (placeWidth < 750.0) placeWidth = 750.0;

    final bound = GeoMath.bounds(targetLatLng, placeWidth / 2.0);
    final mapController = await _mapController.future;
    await mapController.animateCamera(CameraUpdate.newLatLngBounds(bound, 0.0));

    _showPositionAfterMove = showPosition = false;
    _placeTargetCircle(targetLatLng, radius: placeWidth / 3.0);

    notifyListeners();

    if (!hasShownGotoPlaceHint) {
      hasShownGotoPlaceHint = true;
      Get.snackbar('Hint'.tr, 'Tap on map to change circle position.'.tr,
          icon: const Icon(Icons.info_outline, color: Colors.greenAccent),
          duration: const Duration(seconds: 7),
          snackPosition: SnackPosition.BOTTOM);
    }
  }

  void goHome() async {
    developer.log('goHome()');
    panelController.close();
    _showPositionAfterMove = true;
    final controller = await _mapController.future;
    await controller.animateCamera(CameraUpdate.newCameraPosition(
        CameraPosition(target: currentLatLng, zoom: zoomHome)));
    _clearTarget();
    notifyListeners();
  }

  void onMapCreated(GoogleMapController controller) {
    developer.log('onMapCreated()');
    _mapController.complete(controller);
    showPosition = true;
    notifyListeners();
    Get.snackbar('Hint'.tr, 'Enter where to.'.tr,
        icon: const Icon(Icons.info_outlined, color: Colors.greenAccent),
        duration: const Duration(seconds: 7),
        snackPosition: SnackPosition.BOTTOM);
  }

  void submitRide() {
    final ride = PassengerRide(
        userId: Globals().userId,
        start: currentLocationValue!,
        end: GeoMath.location(targetCircle!.center),
        endRadius: targetCircle!.radius.round(),
        date: DateTime.now().millisecondsSinceEpoch,
        fromTime: DateTime.now().millisecondsSinceEpoch,
        toTime: DateTime.now().millisecondsSinceEpoch,
        price: 999);
    _databaseService.setPassengerRide(ride);

    if (panelController.isPanelOpen) panelController.close();

    Get.snackbar('Info'.tr, 'Your ride request has been submitted.'.tr,
        icon: const Icon(Icons.info_outlined, color: Colors.greenAccent),
        snackPosition: SnackPosition.BOTTOM);
  }

  void onMapTap(LatLng point) async {
    developer.log('onMapTap()');

    if (panelController.isPanelOpen) {
      panelController.close();
    } else {
      panelController.open();
    }

    final GoogleMapController controller = await _mapController.future;
    final visibleRegion = await controller.getVisibleRegion();
    final zoom = await controller.getZoomLevel();
    final distance = GeoMath.distance(
        visibleRegion.northeast.latitude,
        visibleRegion.northeast.longitude,
        visibleRegion.northeast.latitude,
        visibleRegion.southwest.longitude);
    developer.log(
        'Visible region: $visibleRegion, zoom: $zoom, distance: $distance');

    _placeTargetCircle(point, radius: distance / 3);
    notifyListeners();
  }

  void _placeTargetCircle(LatLng point, {double radius = 275.0}) async {
    targetCircle = Circle(
        circleId: const CircleId('target'),
        fillColor: Colors.blue.withOpacity(0.3),
        strokeWidth: 1,
        strokeColor: Colors.blue,
        radius: radius,
        center: point);
    circles.clear();
    circles.add(targetCircle!);
  }

  void _clearTarget() {
    targetCircle = null;
    circles.clear();
  }

  void onCameraMoveStarted() {}

  void onCameraIdle() async {
    developer.log('onCameraIdle()');
    if (_showPositionAfterMove) {
      _showPositionAfterMove = false;
      showPosition = true;
      notifyListeners();
      return;
    }
    if (targetCircle == null) return;

    final GoogleMapController controller = await _mapController.future;
    final visibleRegion = await controller.getVisibleRegion();
    final distance = GeoMath.distance(
        visibleRegion.northeast.latitude,
        visibleRegion.northeast.longitude,
        visibleRegion.northeast.latitude,
        visibleRegion.southwest.longitude);

    final center = LatLng(
        (visibleRegion.northeast.latitude + visibleRegion.southwest.latitude) /
            2.0,
        (visibleRegion.northeast.longitude +
                visibleRegion.southwest.longitude) /
            2.0);
    _placeTargetCircle(center, radius: distance / 3);
    notifyListeners();
  }

  void onVolumeChanged(double v) {
    var oldV = _volumeLevel;
    _volumeLevel = v;
    if (v < oldV) throw Error();
  }

  void onNewPassengerRide(PassengerRide ride) {
    var c = Circle(
        circleId: const CircleId('ride'),
        fillColor: Colors.purple.withOpacity(0.3),
        strokeWidth: 1,
        strokeColor: Colors.purple,
        radius: ride.endRadius.toDouble(),
        center: GeoMath.latLng(ride.end));
    circles.clear();
    circles.add(c);
    if (targetCircle != null) circles.add(targetCircle!);
    notifyListeners();
  }

  void onSetUser(EqUser? user) {
    if (user == null) return;
    this.user = user;
    Globals().userId = user.index;
    notifyListeners();
  }
}
