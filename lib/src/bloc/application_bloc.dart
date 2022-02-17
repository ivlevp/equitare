import 'dart:async';
import 'dart:developer' as developer;

import 'package:equitare/src/bloc/chat_bloc.dart';
import 'package:equitare/src/bloc/ride_bloc.dart';
import 'package:equitare/src/models/location.dart';
import 'package:equitare/src/models/place.dart';
import 'package:equitare/src/models/user.dart';
import 'package:equitare/src/models/user_ride.dart';
import 'package:equitare/src/service/geo_math.dart';
import 'package:equitare/src/service/geolocator_service.dart';
import 'package:equitare/src/service/globals.dart';
import 'package:equitare/src/service/map_service.dart';
import 'package:equitare/src/service/weather_service.dart';
import 'package:equitare/src/ui/ride_details.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

enum OthersRidesAction { show, clear }

class ApplicationBloc with ChangeNotifier {
  ApplicationBloc(this._selectedPlaceStream, this.currentLocation,
      StreamController<EqChatNotification> chatNotifications)
      : _rideBloc = RideBloc(chatNotifications) {
    _rideBloc.updateLocations = _updateLocations;
    var u = GetStorage().read('user');
    if (u != null) {
      try {
        Globals().setUser(User.fromJson(u));
        _loadCurrentUser();
        // ignore: avoid_catching_errors
      } on TypeError catch (e) {
        developer.log('Failed to load user, type error',
            error: e, name: _logSource);
      } on Exception catch (e) {
        developer.log('Failed to load user', error: e, name: _logSource);
      }
    }

    _selectedPlaceStream.stream.listen(_goToPlace);
    currentLocation.stream.listen(_updateCurrentLocation);

    _setCurrentPosition();
  }

  final _geolocatorService = GeolocatorService();
  final StreamController<Location> currentLocation;
  final Completer<GoogleMapController> _mapController =
      Completer<GoogleMapController>();
  final MapService mapService = MapService();
  final StreamController<Place> _selectedPlaceStream;
  final WeatherService weather = WeatherService();
  final RideBloc _rideBloc;

  Location? currentLocationValue;
  bool passenger = true;
  bool showDeleteRideButton = false;
  bool showAddRideButton = false;
  bool get showOthersButton => !(showAddRideButton || showDeleteRideButton);
  String debugData = '';
  static const _showHints = false;
  static const zoomHome = 15.5;
  static const _minimalDistance = 1000.0;
  bool hasShownGotoPlaceHint = false;
  var _volumeLevel = 0.0;
  int bottomNavIndex = 0;
  OthersRidesAction othersRidesAction = OthersRidesAction.show;

  void setBottomIndex(int i) {
    bottomNavIndex = i;
    notifyListeners();
  }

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
    _geolocatorService.subscribeLocationChange(
        currentLocation.sink, Globals().user.isDriver ? 60 : 180);

    notifyListeners();
  }

  void _goToPlace(Place place) {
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
      mapService.addHomeMarker(currentLatLng, Globals().user.isDriver);
    }

    notifyListeners();
    if (_showHints) {
      Get.snackbar('Hint'.tr, 'Enter where to.'.tr,
          icon: const Icon(Icons.info_outlined, color: Colors.greenAccent),
          duration: const Duration(seconds: 7),
          snackPosition: SnackPosition.BOTTOM);
    }
  }

  void submitRide() async {
    Globals().userRide!.id =
        await Globals().dbService.setPassengerRide(Globals().userRide!);
    _onUserRide(Globals().userRide!);
    _rideBloc.onUserRideSubmitted(Globals().userRide!);
  }

  void _onUserRide(UserRide ride) {
    developer.log('New user ride ${ride.id}', name: _logSource);

    _afterCameraMove = null;
    mapService.clearAll();
    mapService.addHomeMarker(currentLatLng, Globals().user.isDriver);
    mapService.addTargetMarker(mapService.targetCircle!.center);
    mapService.addPolyline(
        ride.userId, currentLatLng, mapService.targetCircle!.center);

    _mapController.future.then((value) => value.animateCamera(
        CameraUpdate.newLatLngBounds(mapService.boundFromMarkers(), 100)));

    if (_showHints) {
      Get.snackbar('Info'.tr, 'Your ride request has been submitted.'.tr,
          icon: const Icon(Icons.info_outlined, color: Colors.greenAccent),
          snackPosition: SnackPosition.BOTTOM);
    }
    Globals().setLoading(false);
    notifyListeners();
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

    //if (canPlaceTargetCircle)
    {
      _afterCameraMove = await _recreateTargetCircle(target: point);
    }
/*
    if (Globals().user.isDriver) {
      Globals().setLoading(true);
      _loadDriverMapWithFilter(point);
      notifyListeners();
    }
*/
  }

  void _clearTargetSelection() {
    showAddRideButton = showDeleteRideButton = false;
    _afterCameraMove = null;
    mapService.clearTargetSelection();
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

  Future<double> getViewportWidth() async {
    final GoogleMapController controller = await _mapController.future;
    final visibleRegion = await controller.getVisibleRegion();
    return GeoMath.distance(
        visibleRegion.northeast.latitude,
        visibleRegion.northeast.longitude,
        visibleRegion.northeast.latitude,
        visibleRegion.southwest.longitude);
  }

  Future<VoidCallback?> _recreateTargetCircle({LatLng? target}) async {
    developer.log('_recreateTargetCircle $target', name: _logSource);
    if (Globals().userRide != null) return null;

    showAddRideButton = showDeleteRideButton = true;

    final GoogleMapController controller = await _mapController.future;
    final visibleRegion = await controller.getVisibleRegion();
    final width = GeoMath.distance(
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

    var radius = width / 3;
    if (radius > MapService.maxRadius) radius = MapService.maxRadius;
    final distance = GeoMath.distanceLatLng(currentLatLng, center);
    if (distance < _minimalDistance + radius) {
      radius = distance - _minimalDistance;
      if (radius < MapService.minRadius) return _recreateTargetCircle;
      //_clearAll();
      //notifyListeners();
      //return null;
    }

    mapService.placeTargetCircle(center, radius: radius);
    if (Globals().user.isDriver) {
      Globals().setLoading(true);
      _findPassengersForDriver();
    }
    notifyListeners();

    return _recreateTargetCircle;
  }

  void onVolumeChanged(double v) {
    var oldV = _volumeLevel;
    _volumeLevel = v;
    if (v < oldV) throw Error();
  }

  void onNewPassengerRide(UserRide ride) {}

  Future<void> _loadCurrentUser() async {
    Globals().setLoading(true);
    notifyListeners();
    List<UserRide> rides = [];
    try {
      rides = await Globals().dbService.getUserRides(Globals().user.id);
      if (rides.isNotEmpty) {
        UserRide ride = rides.first;
        if (ride.driverRideId != 0) {
          ride = await Globals().dbService.getUserRide(ride.driverRideId);
        }
        Globals().userRide = ride;
      }
    } on Exception catch (_) {
      developer.log('Ride not found.', name: _logSource);
    }

    _clearAll();

    _drawRides(rides);
    await _rideBloc.setCurrentUser(Globals().user.id);
    await _updateLocations();
  }

  void onSetUser(EqUser? user) async {
    if (user == null) return;
    Globals().userRide = null;
    Globals().setUser(User(
        type: isDriver(user) ? EqUserType.driver : EqUserType.passenger,
        id: user.index,
        status: EqUserStatus.ok,
        name: Globals().getUser(user.index).name,
        created: DateTime.now(),
        updated: DateTime.now()));

    GetStorage().write('user', Globals().user.toJson());
    _loadCurrentUser();
    Get.back();
  }

  // ignore: unused_element
  void _loadDriverMapWithFilter(LatLng point) async {
    mapService.clearAll();

    String geoHash = GeoMath.geohash(point);
    developer.log('Original geoHash=$geoHash', name: _logSource);
    const int precision = 6;
    mapService.placeTargetCircle(point, radius: 500);
    var neighbors = GeoMath.geoNeighbors(geoHash.substring(0, precision));
    developer.log('Neighbors=$neighbors', name: _logSource);

    String closeHash = geoHash.substring(0, precision);
    developer.log('closeHash=$closeHash', name: _logSource);
    List<UserRide> close = await Globals()
        .dbService
        .getRides(EqUserType.passenger, geoHashes: neighbors.values.toList());

    void addMark(UserRide ride, int type) {
      mapService.circles.add(Circle(
          circleId: CircleId('userTo${ride.userId}'),
          fillColor: type == 0
              ? Colors.red.withOpacity(0.3)
              : Colors.green.withOpacity(0.3),
          strokeWidth: 1,
          center: ride.finish,
          radius: ride.endRadius.toDouble()));
    }

    for (var ride in close) {
      addMark(ride, 1);
    }

    for (var n in neighbors.values) {
      final b = GeoMath.boundsFromGeoHash(n.substring(0, precision));
      mapService.addPolygon(b.southwest, b.northeast);
    }

    Globals().setLoading(false);
    notifyListeners();
  }

  Future<void> _findPassengersForDriver() async {
    mapService.clearAll();
    List<String> result = GeoMath.buildTargetBounds(
        mapService.targetCircle!.center, mapService.targetCircle!.radius);
    List<UserRide> close = await Globals()
        .dbService
        .getRides(EqUserType.passenger, geoHashes: result, limit: 40);

    void addCircle(UserRide ride, int type) {
      mapService.circles.add(Circle(
          circleId: CircleId('userTo${ride.userId}'),
          fillColor: type == 0
              ? Colors.red.withOpacity(0.2)
              : Colors.green.withOpacity(0.2),
          strokeWidth: 1,
          strokeColor: Colors.green,
          center: ride.finish,
          radius: ride.endRadius.toDouble()));
    }

    for (var ride in close) {
      addCircle(ride, 1);
    }
/*
    for (var g in result) {
      final b = GeoMath.boundsFromGeoHash(g);
      mapService.addPolygon(b.southwest, b.northeast);
    }

 */
    Globals().setLoading(false);
    notifyListeners();
  }

  void _drawRides(List<UserRide> rides) {
    List<LatLng> bounds = [];
    for (var ride in rides) {
      bounds.addAll([ride.start, ride.finish]);
      mapService.addRide(
          ride.userId, ride.start, ride.finish, ride.endRadius, ride.price);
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

  void onAddRide() {
    final rideDetails = RideDetails(
        start: currentLatLng,
        finish: mapService.targetCircle!.center,
        userId: Globals().user.id,
        userType: Globals().user.type.index,
        endRadius: mapService.targetCircle!.radius.round());
    Get.defaultDialog(
        title: 'Ride details'.tr,
        textConfirm: 'Submit'.tr,
        textCancel: 'Cancel'.tr,
        content: rideDetails,
        radius: 10,
        barrierDismissible: false,
        onCancel: () {
          Get.back();
          onDeleteRide();
        },
        onConfirm: () {
          Globals().userRide = rideDetails.model.userRide;
          showAddRideButton = false;
          Globals().setLoading(true);
          Get.back();
          submitRide();
        });
  }

  void onDeleteRide() async {
    if (Globals().userRide == null) {
      _clearAll();
      notifyListeners();
      return;
    }
    String text = 'Your ride will be deleted.'.tr;
    if (Globals().userRide!.userId != Globals().user.id) {
      User driver = Globals().getUser(Globals().userRide!.userId);
      text = 'You will be removed from ride scheduled by driver %s.'
          .trArgs([driver.name]);
    }
    Get.defaultDialog(
      title: 'Confirmation'.tr,
      textConfirm: 'Submit'.tr,
      textCancel: 'Cancel'.tr,
      content: Text(text),
      onConfirm: () async {
        Get.back();
        await _rideBloc.onDeleteRide();
        await _loadCurrentUser();
      },
      onCancel: Get.back,
    );
  }

  void onShowOthersRides() async {
    othersRidesAction = othersRidesAction == OthersRidesAction.show ? OthersRidesAction.clear : OthersRidesAction.show;
    mapService.clearAll();
    if (othersRidesAction == OthersRidesAction.show) {
      notifyListeners();
      return;
    }

    Globals().setLoading(true);
    notifyListeners();
    LatLng latLng = currentLatLng;
    var radius = await getViewportWidth() / 3;
    if (radius > 10000) radius = 10000;
    List<UserRide> close = await _rideBloc.getOthersRides(latLng, radius);
    if (close.isEmpty) {
      mapService.setCircleNotFound(latLng, radius);
      if (!Get.isSnackbarOpen) {
        final user = Globals().user.isDriver ? 'passengers'.tr : 'drivers'.tr;
        Get.snackbar(
            'Hint'.tr,
            'In %s meters there are no %s.'
                .trArgs([radius.toStringAsFixed(0), user]),
            icon: const Icon(Icons.info_outline, color: Colors.greenAccent),
            duration: const Duration(seconds: 3),
            snackPosition: SnackPosition.BOTTOM);
      }
      othersRidesAction = OthersRidesAction.show;
      Globals().setLoading(false);
      notifyListeners();
      return;
    }
    await mapService.addUserMarkers(close.map((e) => e.start).toList(),
        Globals().user.isDriver ? EqUserType.passenger : EqUserType.driver);

    Future<void> addRide(UserRide ride) async {
      mapService.circles.add(Circle(
          circleId: CircleId('userTo${ride.userId}'),
          fillColor: Colors.green.withOpacity(0.2),
          strokeWidth: 1,
          strokeColor: Colors.green,
          center: ride.finish,
          radius: ride.endRadius.toDouble()));
      mapService.markers.add(Marker(
          markerId: MarkerId('userTo${ride.userId}'),
          position: ride.finish,
          zIndex: 1,
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen)));

      mapService.addPolyline(ride.userId, ride.start, ride.finish);
    }

    for (var ride in close) {
      await addRide(ride);
    }
    if (Globals().userRide != null) await addRide(Globals().userRide!);
    Globals().setLoading(false);
    notifyListeners();
  }

  void onResetUserData(int userId) {
    developer.log('onResetUserData($userId)', name: _logSource);
    Globals().dbService.deleteUserRides(userId);
  }

  void _updateCurrentLocation(Location location) {
    currentLocationValue = location;
    _updateLocations();
  }

  Future<void> _updateLocations() async {
    developer.log('_updateLocations() $currentLocationValue');
    if (currentLocationValue != null) {
      weather.init(currentLocationValue!);
      final latLng = GeoMath.latLng(currentLocationValue!);
      mapService.addHomeMarker(latLng, Globals().user.isDriver);
      await Globals().dbService.submitLocation(GeoMath.geohash(latLng));
    }
    if (Globals().isPassengerHasDriver()) {
      final driverGeohash =
          await Globals().dbService.getUserLocation(Globals().userRide!.userId);
      mapService
          .addDriverMarkers([GeoMath.fromGeohash(driverGeohash.fromGeohash)]);
    }
    if (Globals().user.isDriver && Globals().userRide != null) {
      final passengers = await Globals()
          .dbService
          .getPassengersForRide(Globals().userRide!.id);
      final locations = await Globals()
          .dbService
          .getUserLocations(passengers.map((e) => e.userId).toList());
      mapService.addPassengerMarkers(
          locations.map((e) => GeoMath.fromGeohash(e.fromGeohash)).toList());
    }
    notifyListeners();
  }
}
