import 'dart:async';
import 'dart:developer' as developer;

import 'package:equitare/src/models/location.dart';
import 'package:location/location.dart' as service;

class GeolocatorService {
  final service.Location location = service.Location();
  Timer? _checkServiceStatus;

  Future<Location> getCurrentLocation() async {
    var serviceEnabled = await location.serviceEnabled();
    if (!serviceEnabled) {
      serviceEnabled = await location.requestService();
      if (!serviceEnabled) {
        return Future.error('Location services are disabled.');
      }
    }

    var permissionGranted = await location.hasPermission();
    if (permissionGranted == service.PermissionStatus.denied) {
      permissionGranted = await location.requestPermission();
      if (permissionGranted != service.PermissionStatus.granted) {
        return Future.error(
            'Location permissions are permanently denied, we cannot request permissions.');
      }
    }

    final service.LocationData ld = await location.getLocation();

    return Location(lat: ld.latitude!, lng: ld.longitude!);
  }

  void subscribeLocationChange(StreamSink<Location> stream) {
    _checkServiceStatus ??=
        Timer.periodic(const Duration(seconds: 10), (timer) async {
      try {
        var serviceEnabled = await location.serviceEnabled();
        if (!serviceEnabled) throw const FormatException('Location service disabled');

        var data = await location.getLocation();
        stream.add(Location(lat: data.latitude!, lng: data.longitude!));
      }
      on Exception catch (e) {
        developer.log('Geolocator error $e');
        stream.add(Location.empty());
      }
    });
  }
}
