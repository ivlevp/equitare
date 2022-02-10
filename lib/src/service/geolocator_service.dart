import 'dart:async';
import 'dart:developer' as developer;

import 'package:background_location/background_location.dart' as bl;
import 'package:equitare/src/models/location.dart';
import 'package:flutter/services.dart';
import 'package:get/utils.dart';
import 'package:location/location.dart' as service;

class GeolocatorService {
  GeolocatorService() {
    startBackgroundLocation();
  }

  void startBackgroundLocation() async {
    await bl.BackgroundLocation.setAndroidNotification(
      title: 'title'.tr,
      message: 'Application is running.'.tr,
    );
    await bl.BackgroundLocation.setAndroidConfiguration(60 * 1000);
    await bl.BackgroundLocation.startLocationService();
  }

  final service.Location location = service.Location();
  String get _logSource => runtimeType.toString();
  Timer? _checkServiceStatus;

  Future<Location> getCurrentLocation() async {
    var enabled = await serviceEnabled();
    if (!enabled) {
      enabled = await location.requestService();
      if (!enabled) {
        throw Exception('Location services are disabled.');
      }
    }

    var permissionGranted = await location.hasPermission();
    if (permissionGranted == service.PermissionStatus.denied) {
      permissionGranted = await location.requestPermission();
      if (permissionGranted != service.PermissionStatus.granted) {
        throw Exception(
            'Location permissions are permanently denied, we cannot request permissions.');
      }
    }

    final service.LocationData ld = await location.getLocation();

    return Location(lat: ld.latitude!, lng: ld.longitude!);
  }

  void subscribeLocationChange(StreamSink<Location> stream, int intervalSeconds) {
    _checkServiceStatus ??=
        Timer.periodic(Duration(seconds: intervalSeconds), (timer) async {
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
