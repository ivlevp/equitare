import 'dart:async';
import 'dart:developer' as developer;
import 'dart:math';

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
import 'package:get_storage/get_storage.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:random_color/random_color.dart';
import 'package:sliding_up_panel/sliding_up_panel.dart';

class ApplicationBloc with ChangeNotifier {
  ApplicationBloc(this._selectedPlace, this.currentLocation) {
    var u = GetStorage().read('user');
    if (u != null) {
      try {
        Globals().setUser(User.fromJson(u));
      } on Exception catch (e) {
        developer.log('Failed to load user', error: e, name: _logSource);
      }
    }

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
  final Completer<GoogleMapController> _mapController =
      Completer<GoogleMapController>();
  final Set<Circle> circles = {};
  final Set<Marker> markers = {};
  final Set<Polyline> polylines = {};
  final StreamController<Place> _selectedPlace;
  final WeatherService weather = WeatherService();

  Location? currentLocationValue;
  Circle? targetCircle;
  bool passenger = true;
  bool showDeleteRideButton = false;
  bool showAddRideButton = false;
  static const _showHints = false;
  static const zoomHome = 16.0;
  static const _minimalDistance = 1000.0;
  static const _homeMarker = 'home';
  bool hasShownGotoPlaceHint = false;
  var _volumeLevel = 0.0;

  VoidCallback? _afterCameraMove;
  bool get canPlaceTargetCircle => markers.length == 1;
  String get _logSource => runtimeType.toString();
  LatLng get currentLatLng => currentLocationValue!.isEmpty
      ? const LatLng(0.0, 0.0)
      : GeoMath.latLng(currentLocationValue!);

  void _setCurrentPosition() async {
    try {
      currentLocation.sink
          .add(await _geolocatorService.getCurrentLocation().catchError((e) {
        developer.log('Failed to get current location',
            name: _logSource, error: e);
        return Location.empty();
      }));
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
  void _goToPlace(Place place) {
    _clearAll();

    final targetLatLng = GeoMath.latLng(place.geometry.location);
    final distance = GeoMath.distance(
        currentLocationValue!.lat,
        currentLocationValue!.lng,
        targetLatLng.latitude,
        targetLatLng.longitude);
    developer.log(
        '_goToPlace("${place.name}" $targetLatLng distance=$distance)',
        name: _logSource);
    if (distance < _minimalDistance) return;

    developer.log('viewport=${place.geometry.viewport.toJson()}',
        name: _logSource);

    var placeWidth = GeoMath.viewportWidth(place.geometry.viewport);
    if (placeWidth < 750.0) placeWidth = 750.0;

    final bound = GeoMath.bounds(targetLatLng, placeWidth / 2.0);
    _mapController.future.then((value) =>
        value.animateCamera(CameraUpdate.newLatLngBounds(bound, 0.0)));

    if (canPlaceTargetCircle) {
      _afterCameraMove = _recreateTargetCircle;
    }

    notifyListeners();

    if (!hasShownGotoPlaceHint && _showHints) {
      hasShownGotoPlaceHint = true;
      Get.snackbar('Hint'.tr, 'Tap on map to change circle position.'.tr,
          icon: const Icon(Icons.info_outline, color: Colors.greenAccent),
          duration: const Duration(seconds: 7),
          snackPosition: SnackPosition.BOTTOM);
    }
  }

  void goHome() {
    developer.log('goHome()', name: _logSource);
    panelController.close();
    if (showAddRideButton) {
      _clearAll();
      notifyListeners();
    }
    _mapController.future.then((value) => value.animateCamera(
        CameraUpdate.newCameraPosition(
            CameraPosition(target: currentLatLng, zoom: zoomHome))));
  }

  void onMapCreated(GoogleMapController controller) {
    developer.log('onMapCreated()', name: _logSource);
    _mapController.complete(controller);
    if (!currentLocationValue?.isEmpty) {
      markers.add(Marker(
          markerId: const MarkerId(_homeMarker), position: currentLatLng));
    }

    notifyListeners();
    if (_showHints) {
      Get.snackbar('Hint'.tr, 'Enter where to.'.tr,
          icon: const Icon(Icons.info_outlined, color: Colors.greenAccent),
          duration: const Duration(seconds: 7),
          snackPosition: SnackPosition.BOTTOM);
    }
  }

  void submitRide() {
    final ride = PassengerRide(
        userId: Globals().user.id,
        userType: Globals().user.type.index,
        fromLoc: currentLocationValue!,
        toLoc: GeoMath.location(targetCircle!.center),
        endRadius: targetCircle!.radius.round(),
        date: DateTime.now().millisecondsSinceEpoch,
        fromTime: DateTime.now().millisecondsSinceEpoch,
        toTime: DateTime.now().millisecondsSinceEpoch,
        price: Random().nextInt(500));

    _databaseService.setPassengerRide(ride);

    if (panelController.isPanelOpen) panelController.close();

    _afterCameraMove = null;
    markers.clear();
    markers.addAll([
      Marker(markerId: const MarkerId(_homeMarker), position: currentLatLng),
      Marker(
          markerId: const MarkerId('target'), position: targetCircle!.center),
    ]);

    polylines.add(Polyline(
        polylineId: const PolylineId('ride'),
        width: 2,
        geodesic: true,
        color: Colors.red,
        points:
            GeoMath.buildQuadraticBezier(currentLatLng, targetCircle!.center)));

    _mapController.future.then((value) => value.animateCamera(
        CameraUpdate.newLatLngBounds(
            GeoMath.boundsFromLatLngList(
                markers.map((e) => e.position).toList()),
            100)));

    if (_showHints) {
      Get.snackbar('Info'.tr, 'Your ride request has been submitted.'.tr,
          icon: const Icon(Icons.info_outlined, color: Colors.greenAccent),
          snackPosition: SnackPosition.BOTTOM);
    }
  }

  void onMapTap(LatLng point) async {
    developer.log('onMapTap()', name: _logSource);

    if (GeoMath.distanceLatLng(point, currentLatLng) < _minimalDistance && !Get.isSnackbarOpen) {
      Get.snackbar('Hint'.tr, 'Too close to origin.'.tr,
          icon: const Icon(Icons.info_outline, color: Colors.greenAccent),
          duration: const Duration(seconds: 1),
          snackPosition: SnackPosition.BOTTOM);

      return;
    }

    if (!panelController.isPanelOpen && canPlaceTargetCircle) {
      //panelController.open();
    }

    if (canPlaceTargetCircle) {
      _afterCameraMove = await _recreateTargetCircle(target: point);
    }
  }

  void _placeTargetCircle(LatLng point, {double radius = 275.0}) {
    assert(canPlaceTargetCircle);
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

  void _clearTargetSelection() {
    showAddRideButton = showDeleteRideButton = false;
    targetCircle = _afterCameraMove = null;
    circles.clear();
  }

  void _clearAll() {
    _clearTargetSelection();
    markers.removeWhere((element) => element.markerId.value != _homeMarker);
    polylines.clear();
  }

  void onCameraMoveStarted() {}

  void onCameraIdle() {
    developer.log('onCameraIdle()', name: _logSource);
    _afterCameraMove?.call();
  }

  Future<VoidCallback?> _recreateTargetCircle({LatLng? target}) async {
    developer.log('_recreateTargetCircle $target', name: _logSource);
    showAddRideButton = showDeleteRideButton = true;

    final GoogleMapController controller = await _mapController.future;
    final visibleRegion = await controller.getVisibleRegion();
    final distance = GeoMath.distance(
        visibleRegion.northeast.latitude,
        visibleRegion.northeast.longitude,
        visibleRegion.northeast.latitude,
        visibleRegion.southwest.longitude);

    var center = target ??
        LatLng(
            (visibleRegion.northeast.latitude +
                    visibleRegion.southwest.latitude) /
                2.0,
            (visibleRegion.northeast.longitude +
                    visibleRegion.southwest.longitude) /
                2.0);

    var radius = distance / 3;

    if (GeoMath.distanceLatLng(currentLatLng, center) <
        _minimalDistance + radius) {
      _clearAll();
      notifyListeners();
      return null;
    }

    _placeTargetCircle(center, radius: radius);
    notifyListeners();

    return _recreateTargetCircle;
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
        center: GeoMath.latLng(ride.toLoc));
    circles.clear();
    circles.add(c);
    if (targetCircle != null) circles.add(targetCircle!);
    notifyListeners();
  }

  void onSetUser(EqUser? user) {
    if (user == null) return;

    Globals().setUser(User(
        type: user == EqUser.driver ? UserType.driver : UserType.passenger,
        id: user.index,
        status: UserStatus.ok,
        name: user.name,
        created: DateTime.now(),
        updated: DateTime.now()));

    GetStorage().write('user', Globals().user);

    _clearAll();
    panelController.close();

    if (Globals().user.isDriver) {
      _loadDriverMap();
    } else {
      _loadPassengerMap();
    }

    Get.back();
    notifyListeners();
  }

  void _loadPassengerMap() async {
    List<PassengerRide> rides =
        await _databaseService.getUserRides(Globals().user.id);
    _loadRides(rides);
  }

  void _loadDriverMap() async {
    List<PassengerRide> rides = await _databaseService.getAllPassengerRides();
    _loadRides(rides);
  }

  void _loadRides(List<PassengerRide> rides) {
    List<LatLng> bounds = [];
    for (var ride in rides) {
      var start = GeoMath.latLng(ride.fromLoc);
      var stop = GeoMath.latLng(ride.toLoc);
      bounds.addAll([start, stop]);
      markers.addAll([
        Marker(markerId: MarkerId('userFrom${ride.userId}'), position: start),
        Marker(
            markerId: MarkerId('userTo${ride.userId}'),
            position: stop,
            infoWindow: InfoWindow(title: 'Цена: ${ride.price}'))
      ]);

      polylines.add(Polyline(
          polylineId: PolylineId('ride${ride.userId}'),
          width: 2,
          geodesic: true,
          color:
              RandomColor().randomColor(colorBrightness: ColorBrightness.dark),
          points: GeoMath.buildQuadraticBezier(start, stop)));

      circles.add(Circle(
          circleId: CircleId('target${ride.userId}'),
          fillColor: Colors.purple.withOpacity(0.3),
          strokeWidth: 1,
          strokeColor: Colors.purple,
          radius: ride.endRadius.toDouble(),
          center: stop));
    }
    if (bounds.isNotEmpty) {
      _mapController.future.then((value) => value.animateCamera(
          CameraUpdate.newLatLngBounds(
              GeoMath.boundsFromLatLngList(bounds), 100)));
      showDeleteRideButton = true;
      notifyListeners();
    }
  }

  void onDeleteRide() {
    _clearAll();
    notifyListeners();
  }

  void onAddRide() {
    showAddRideButton = false;
    submitRide();
    notifyListeners();
  }

  void onResetUserData(int userId) {
    developer.log('onResetUserData($userId)', name: _logSource);
    _databaseService.deleteAllPassengerRides(userId);
  }
}
