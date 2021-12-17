import 'dart:async';
import 'dart:developer' as developer;

import 'package:equitare/src/models/location.dart';
import 'package:flutter/services.dart';
import 'package:location/location.dart' as service;

class GeolocatorService {
  final service.Location location = service.Location();
  String get _logSource => runtimeType.toString();
  Timer? _checkServiceStatus;

  Future<Location> getCurrentLocation() async {
    var enabled = await serviceEnabled();
    if (!enabled) {
      enabled = await location.requestService();
      if (!enabled) {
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
        Timer.periodic(const Duration(seconds: 30), (timer) async {
      try {
        var enabled = await serviceEnabled();
        if (!enabled) {
          throw const FormatException('Location service disabled');
        }

        var data = await location.getLocation();
        stream.add(Location(lat: data.latitude!, lng: data.longitude!));
      } on Exception catch (e) {
        developer.log('Geolocator error', name: _logSource, error: e);
        stream.add(Location.empty());
      }
    });
  }

  Future<bool> serviceEnabled({int limit = 10}) async {
    for (int i = 0; i < limit; i++) {
      try {
        return await location.serviceEnabled();
      } on PlatformException {
        await Future.delayed(const Duration(milliseconds: 100));
      }
    }
    return false;
  }
}
