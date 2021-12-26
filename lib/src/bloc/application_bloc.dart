import 'dart:async';
import 'dart:developer' as developer;
import 'dart:math';

import 'package:dart_geohash/dart_geohash.dart';
import 'package:equitare/src/models/location.dart';
import 'package:equitare/src/models/place.dart';
import 'package:equitare/src/models/user.dart';
import 'package:equitare/src/service/backendless_service.dart';
import 'package:equitare/src/service/geo_math.dart';
import 'package:equitare/src/service/geolocator_service.dart';
import 'package:equitare/src/service/globals.dart';
import 'package:equitare/src/service/map_service.dart';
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
        // ignore: avoid_catching_errors
      } on TypeError catch (e) {
        developer.log('Failed to load user, type error',
            error: e, name: _logSource);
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
  final MapService mapService = MapService();
  final StreamController<Place> _selectedPlace;
  final WeatherService weather = WeatherService();

  Location? currentLocationValue;
  Circle? targetCircle;
  bool passenger = true;
  bool showDeleteRideButton = false;
  bool showAddRideButton = false;
  static const _showHints = false;
  static const zoomHome = 15.5;
  static const _minimalDistance = 1000.0;
  bool hasShownGotoPlaceHint = false;
  var _volumeLevel = 0.0;

  VoidCallback? _afterCameraMove;
  bool get canPlaceTargetCircle => mapService.markers.length == 1;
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
    //mapService.init(controller.mapId, _updateMarkers);
    if (!currentLocationValue?.isEmpty) {
      mapService.addHomeMarker(currentLatLng);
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
        price: 100.0 + (Random().nextDouble() * 400.0).toPrecision(1));

    _databaseService.setPassengerRide(ride);

    if (panelController.isPanelOpen) panelController.close();

    _afterCameraMove = null;
    mapService.markers.clear();
    mapService.addHomeMarker(currentLatLng);
    mapService.addTargetMarker(targetCircle!.center);
    mapService.addPolyline(currentLatLng, targetCircle!.center);

    _mapController.future.then((value) => value.animateCamera(
        CameraUpdate.newLatLngBounds(
            GeoMath.boundsFromLatLngList(
                mapService.markers.map((e) => e.position).toList()),
            100)));

    if (_showHints) {
      Get.snackbar('Info'.tr, 'Your ride request has been submitted.'.tr,
          icon: const Icon(Icons.info_outlined, color: Colors.greenAccent),
          snackPosition: SnackPosition.BOTTOM);
    }
  }

  void onMapTap(LatLng point) async {
    developer.log('onMapTap()', name: _logSource);

    if (GeoMath.distanceLatLng(point, currentLatLng) < _minimalDistance &&
        !Get.isSnackbarOpen) {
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

    if (Globals().user.isDriver) {
      Globals().setLoading(true);
      _loadDriverMapWithFilter(point);
      notifyListeners();
    }
  }

  void _placeTargetCircle(LatLng point, {double radius = 275.0}) {
    //assert(canPlaceTargetCircle);
    targetCircle = Circle(
        circleId: const CircleId('target'),
        fillColor: Colors.blue.withOpacity(0.3),
        strokeWidth: 1,
        strokeColor: Colors.blue,
        radius: radius,
        center: point);
    mapService.circles.clear();
    mapService.circles.add(targetCircle!);
  }

  void _clearTargetSelection() {
    showAddRideButton = showDeleteRideButton = false;
    targetCircle = _afterCameraMove = null;
    mapService.circles.clear();
  }

  void _clearAll() {
    _clearTargetSelection();
    mapService.clearAll();
  }

  void onCameraMoveStarted() {}

  void onCameraMove(CameraPosition position) {
    mapService.onCameraMove(position);
  }

  void onCameraIdle() {
    developer.log('onCameraIdle()', name: _logSource);
    _afterCameraMove?.call();
    mapService.onCameraIdle();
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
    mapService.circles.clear();
    mapService.circles.add(c);
    if (targetCircle != null) mapService.circles.add(targetCircle!);
    notifyListeners();
  }

  void onSetUser(EqUser? user) {
    if (user == null) return;

    Globals().setUser(User(
        type: user == EqUser.driver ? EqUserType.driver : EqUserType.passenger,
        id: user.index,
        status: EqUserStatus.ok,
        name: user.name,
        created: DateTime.now(),
        updated: DateTime.now()));

    GetStorage().write('user', Globals().user.toJson());

    _clearAll();
    panelController.close();

    Globals().setLoading(true);
    notifyListeners();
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

  void _loadDriverMapWithFilter(LatLng point) async {
    mapService.clearAll();

    List<PassengerRide> allRides =
        await _databaseService.getAllPassengerRides();

    //if (targetCircle == null) return;

    String geoHash = GeoHasher().encode(point.longitude, point.latitude);
    developer.log('Original geoHash=$geoHash', name: _logSource);
    const int precision = 6;
    _placeTargetCircle(point, radius: 500);
    var neighbors = GeoHasher().neighbors(geoHash.substring(0, precision));
    developer.log('Neighbors=$neighbors', name: _logSource);
    Map<int, PassengerRide> redRides = {};
    Map<int, PassengerRide> closeRides = {};

    //for (var geoHash in geoHashes)
    {
      String closeHash = geoHash.substring(0, precision);
      developer.log('closeHash=$closeHash', name: _logSource);
      List<PassengerRide> close = await _databaseService.getAllPassengerRides(
          geoHashes: neighbors.values.toList());
      for (var ride in allRides) {
        if (close.any((element) => element.userId == ride.userId)) {
          closeRides[ride.userId] = ride;
        }
      }
    }
    for (var ride in allRides) {
      if (!closeRides.containsKey(ride.userId)) redRides[ride.userId] = ride;
    }
    void addMark(PassengerRide ride, int type) {
      final stop = GeoMath.latLng(ride.toLoc);
      mapService.circles.add(Circle(
          circleId: CircleId('userTo${ride.userId}'),
          fillColor: type == 0 ? Colors.red.withOpacity(0.3) : Colors.green.withOpacity(0.3),
          strokeWidth: 1,
          center: stop,
          radius: ride.endRadius.toDouble()));
    }
    for (var ride in redRides.values) {
      addMark(ride, 0);
    }
    for (var ride in closeRides.values) {
      addMark(ride, 1);
    }

    Globals().setLoading(false);
    notifyListeners();
  }

  void _loadRides(List<PassengerRide> rides) {
    List<LatLng> bounds = [];
    for (var ride in rides) {
      final start = GeoMath.latLng(ride.fromLoc);
      final stop = GeoMath.latLng(ride.toLoc);
      bounds.addAll([start, stop]);

      mapService.markers.addAll([
        Marker(markerId: MarkerId('userFrom${ride.userId}'), position: start),
        Marker(
            markerId: MarkerId('userTo${ride.userId}'),
            position: stop,
            infoWindow: InfoWindow(
                title: 'Цена: ${ride.price}', snippet: '${ride.userId}'))
      ]);

      mapService.polylines.add(Polyline(
          polylineId: PolylineId('ride${ride.userId}'),
          width: 2,
          geodesic: true,
          color:
              RandomColor().randomColor(colorBrightness: ColorBrightness.dark),
          points: GeoMath.buildQuadraticBezier(start, stop)));

      mapService.circles.add(Circle(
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
    }
    Globals().setLoading(false);
    notifyListeners();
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
