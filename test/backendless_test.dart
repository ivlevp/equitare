// ignore_for_file: avoid_print

import 'dart:math';

import 'package:dart_geohash/dart_geohash.dart';
import 'package:equitare/src/models/user.dart';
import 'package:equitare/src/models/user_ride.dart';
// ignore: unused_import
import 'package:equitare/src/service/backendless_rest_service.dart';
import 'package:equitare/src/service/db_service.dart';
import 'package:equitare/src/service/supabase_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get_utils/src/extensions/double_extensions.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

final _testPassengerRide = UserRide(
    userId: 888888,
    userType: EqUserType.passenger.index,
    start: const LatLng(12, 13),
    finish: const LatLng(22, 23),
    endRadius: 777,
    date: DateTime.now().millisecondsSinceEpoch,
    fromTime: DateTime.now().millisecondsSinceEpoch,
    toTime: DateTime.now().millisecondsSinceEpoch,
    price: 1234.56);

final _testPassengerRide2 = UserRide(
    userId: 888888,
    userType: EqUserType.passenger.index,
    start: const LatLng(14, 15),
    finish: const LatLng(24, 24),
    endRadius: 555,
    date: DateTime.now().millisecondsSinceEpoch,
    fromTime: DateTime.now().millisecondsSinceEpoch,
    toTime: DateTime.now().millisecondsSinceEpoch,
    price: 567.8);

final _testDriverRide = UserRide(
    userId: 999999,
    userType: EqUserType.driver.index,
    start: const LatLng(12.0001, 13.0001),
    finish: const LatLng(22.001, 23.001),
    endRadius: 777,
    date: DateTime.now().millisecondsSinceEpoch,
    fromTime: DateTime.now().millisecondsSinceEpoch,
    toTime: DateTime.now().millisecondsSinceEpoch,
    price: 1234.56);

const _home = LatLng(55.9612917, 37.5230433);
final _permBounds = LatLngBounds(
    northeast: const LatLng(66.929090349231274, 46.053490489721305),
    southwest: const LatLng(46.773135086917215, 25.72314728051424));

void main() async {
  final backendless = BackendlessRestService();
  final supabase = SupabaseService();
  DBService dbService = backendless;
  dbService = supabase;

  setUp(() async {
    await generateRidesAround(dbService, _permBounds, 1000000, 1000000);
  });

  //await testCreateDelete(dbService);

  test('Test heartbeat', () {
    expect(1, 1);
  }, timeout: const Timeout(Duration(days: 5)));
}

Future<void> testCreateDelete(DBService dbService) async {
  await dbService.submitRide(_testPassengerRide);
  await dbService.submitRide(_testDriverRide);
  var newRides = await dbService.getUserRides(_testPassengerRide.userId);
  await dbService.setPassengerRide(_testPassengerRide2);
  var setRides = await dbService.getUserRides(_testPassengerRide.userId);
  var geohashRides = await dbService.getRides(EqUserType.passenger,
      geoHashes: GeoHasher()
          .neighbors(GeoHasher().encode(_testPassengerRide.finish.longitude,
              _testPassengerRide.finish.latitude,
              precision: 5))
          .values
          .toList());
  var geohashRides2 = await dbService.getRides(EqUserType.passenger,
      geoHashes: GeoHasher()
          .neighbors(GeoHasher().encode(_testPassengerRide2.finish.longitude,
              _testPassengerRide2.finish.latitude,
              precision: 5))
          .values
          .toList());
  await dbService.deleteUserRides(_testPassengerRide.userId);
  var newRidesAfterDelete =
      await dbService.getUserRides(_testPassengerRide.userId);
  await dbService.deleteUserRides(_testDriverRide.userId);
  //var rides = await dbService.getAllPassengerRides();
  //await generateDuplicateRides(dbService, rides.first, 100);

  group('Test Backendless', () {
    test('Check created ride', () {
      expect(newRides.length, 1);
      expect(newRides.first.toString(), _testPassengerRide.toString());
    });
    test('Check set ride', () {
      expect(setRides.length, 1);
      expect(setRides.first.toString(), _testPassengerRide2.toString());
    });
    test('Check geohash ride', () {
      expect(geohashRides.length, equals(0));
      expect(geohashRides2.length, equals(1));
    });
    test('Check deleting ride', () {
      expect(newRidesAfterDelete.length, 0);
    });
  });
}

Future<void> generateRidesAround(
    DBService db, LatLngBounds bounds, int count, int userId) async {
  for (var i = 0; i < count; ++i) {
    final lat = bounds.southwest.latitude +
        Random().nextDouble() *
            (bounds.northeast.latitude - bounds.southwest.latitude);
    final lng = bounds.southwest.longitude +
        Random().nextDouble() *
            (bounds.northeast.longitude - bounds.southwest.longitude);
    final ride = UserRide(
        userId: userId + i,
        userType: EqUserType.passenger.index,
        start: _home,
        finish: LatLng(lat, lng),
        endRadius: 500,
        date: DateTime.now().millisecondsSinceEpoch,
        fromTime: DateTime.now().millisecondsSinceEpoch,
        toTime: DateTime.now().millisecondsSinceEpoch,
        price: 100.0 + (Random().nextDouble() * 400.0).toPrecision(1));

    await db.submitRide(ride);
    if (i % 10 == 0) {
      print('$i ${DateTime.now()}');
      //group('Test heartbeat', ()
    }
  }
}

Future<bool> generateDuplicateRides(DBService db, UserRide r, int count) async {
  UserRide getRide(int userId, double lat, double lng) => UserRide(
      userId: userId,
      userType: r.userType,
      start: r.start,
      finish: LatLng(lat, lng),
      endRadius: r.endRadius,
      date: r.date,
      fromTime: r.fromTime,
      toTime: r.toTime,
      price: r.price);

  var u = 100;
  for (int i = 1; i < count; ++i) {
    var ride = getRide(u++, r.finish.latitude, r.finish.longitude + i / 60);
    await db.submitRide(ride);
  }
  for (int i = 1; i < count; ++i) {
    var ride = getRide(u++, r.finish.latitude, r.finish.longitude - i / 60);
    await db.submitRide(ride);
  }
  for (int i = 1; i < count; ++i) {
    var ride = getRide(u++, r.finish.latitude + i / 60, r.finish.longitude);
    await db.submitRide(ride);
  }
  for (int i = 1; i < count; ++i) {
    var ride = getRide(u++, r.finish.latitude - i / 60, r.finish.longitude);
    await db.submitRide(ride);
  }
  for (int i = 1; i < count; ++i) {
    var ride =
        getRide(u++, r.finish.latitude - i / 60, r.finish.longitude - i / 60);
    await db.submitRide(ride);
  }
  for (int i = 1; i < count; ++i) {
    var ride =
        getRide(u++, r.finish.latitude - i / 60, r.finish.longitude + i / 60);
    await db.submitRide(ride);
  }
  for (int i = 1; i < count; ++i) {
    var ride =
        getRide(u++, r.finish.latitude + i / 60, r.finish.longitude - i / 60);
    await db.submitRide(ride);
  }
  for (int i = 1; i < count; ++i) {
    var ride =
        getRide(u++, r.finish.latitude + i / 60, r.finish.longitude + i / 60);
    await db.submitRide(ride);
  }
  return true;
}
