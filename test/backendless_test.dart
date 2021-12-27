import 'package:dart_geohash/dart_geohash.dart';
import 'package:equitare/src/models/location.dart';
import 'package:equitare/src/models/user.dart';
// ignore: unused_import
import 'package:equitare/src/service/backendless_rest_service.dart';
import 'package:equitare/src/service/backendless_service.dart';
import 'package:equitare/src/service/db_service.dart';
import 'package:equitare/src/service/supabase_service.dart';
import 'package:flutter_test/flutter_test.dart';

final _testPassengerRide = PassengerRide(
    userId: 888888,
    userType: EqUserType.passenger.index,
    fromLoc: Location(lat: 12, lng: 13),
    toLoc: Location(lat: 22, lng: 23),
    endRadius: 777,
    date: DateTime.now().millisecondsSinceEpoch,
    fromTime: DateTime.now().millisecondsSinceEpoch,
    toTime: DateTime.now().millisecondsSinceEpoch,
    price: 1234.56);

final _testPassengerRide2 = PassengerRide(
    userId: 888888,
    userType: EqUserType.passenger.index,
    fromLoc: Location(lat: 14, lng: 15),
    toLoc: Location(lat: 24, lng: 24),
    endRadius: 555,
    date: DateTime.now().millisecondsSinceEpoch,
    fromTime: DateTime.now().millisecondsSinceEpoch,
    toTime: DateTime.now().millisecondsSinceEpoch,
    price: 567.8);

final _testDriverRide = PassengerRide(
    userId: 999999,
    userType: EqUserType.driver.index,
    fromLoc: Location(lat: 12.0001, lng: 13.0001),
    toLoc: Location(lat: 22.001, lng: 23.001),
    endRadius: 777,
    date: DateTime.now().millisecondsSinceEpoch,
    fromTime: DateTime.now().millisecondsSinceEpoch,
    toTime: DateTime.now().millisecondsSinceEpoch,
    price: 1234.56);

void main() async {
  final backendless = BackendlessRestService();
  final supabase = SupabaseService();
  DBService dbService = backendless;
  dbService = supabase;

  await testCreateDelete(dbService);
}

Future<void> testCreateDelete(DBService dbService) async {
  await dbService.submitRide(_testPassengerRide);
  await dbService.submitRide(_testDriverRide);
  var newRides = await dbService.getUserRides(_testPassengerRide.userId);
  await dbService.setPassengerRide(_testPassengerRide2);
  var setRides = await dbService.getUserRides(_testPassengerRide.userId);
  var geohashRides = await dbService.getAllPassengerRides(
      geoHashes: GeoHasher()
          .neighbors(GeoHasher().encode(
          _testPassengerRide.toLoc.lng, _testPassengerRide.toLoc.lat,
          precision: 5))
          .values
          .toList());
  var geohashRides2 = await dbService.getAllPassengerRides(
      geoHashes: GeoHasher()
          .neighbors(GeoHasher().encode(
          _testPassengerRide2.toLoc.lng, _testPassengerRide2.toLoc.lat,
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

Future<bool> generateDuplicateRides(
    DBService db, PassengerRide r, int count) async {
  PassengerRide getRide(int userId, double lat, double lng) => PassengerRide(
      userId: userId,
      userType: r.userType,
      fromLoc: r.fromLoc,
      toLoc: Location(lat: lat, lng: lng),
      endRadius: r.endRadius,
      date: r.date,
      fromTime: r.fromTime,
      toTime: r.toTime,
      price: r.price);

  var u = 100;
  for (int i = 1; i < count; ++i) {
    var ride = getRide(u++, r.toLoc.lat, r.toLoc.lng + i / 60);
    await db.submitRide(ride);
  }
  for (int i = 1; i < count; ++i) {
    var ride = getRide(u++, r.toLoc.lat, r.toLoc.lng - i / 60);
    await db.submitRide(ride);
  }
  for (int i = 1; i < count; ++i) {
    var ride = getRide(u++, r.toLoc.lat + i / 60, r.toLoc.lng);
    await db.submitRide(ride);
  }
  for (int i = 1; i < count; ++i) {
    var ride = getRide(u++, r.toLoc.lat - i / 60, r.toLoc.lng);
    await db.submitRide(ride);
  }
  for (int i = 1; i < count; ++i) {
    var ride = getRide(u++, r.toLoc.lat - i / 60, r.toLoc.lng - i / 60);
    await db.submitRide(ride);
  }
  for (int i = 1; i < count; ++i) {
    var ride = getRide(u++, r.toLoc.lat - i / 60, r.toLoc.lng + i / 60);
    await db.submitRide(ride);
  }
  for (int i = 1; i < count; ++i) {
    var ride = getRide(u++, r.toLoc.lat + i / 60, r.toLoc.lng - i / 60);
    await db.submitRide(ride);
  }
  for (int i = 1; i < count; ++i) {
    var ride = getRide(u++, r.toLoc.lat + i / 60, r.toLoc.lng + i / 60);
    await db.submitRide(ride);
  }
  return true;
}
