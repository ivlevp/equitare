import 'package:equitare/src/models/location.dart';
import 'package:equitare/src/service/backendless_rest_service.dart';
import 'package:equitare/src/service/backendless_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() async {
  BackendlessRestService rest = BackendlessRestService();
  var rides = await rest.getAllPassengerRides();
  //await generateDuplicateRides(rest, rides.first, 4);

  group('Test Backendless', () {
    testWidgets('Create table', (tester) async {
      for (var ride in rides) {
        tester.printToConsole(ride.toString());
      }
    });
  });
}

Future<bool> generateDuplicateRides(
    BackendlessRestService rest, PassengerRide r, int count) async {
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
    await rest.submitPassengerRides(ride);
  }
  for (int i = 1; i < count; ++i) {
    var ride = getRide(u++, r.toLoc.lat, r.toLoc.lng - i / 60);
    await rest.submitPassengerRides(ride);
  }
  for (int i = 1; i < count; ++i) {
    var ride = getRide(u++, r.toLoc.lat + i / 60, r.toLoc.lng);
    await rest.submitPassengerRides(ride);
  }
  for (int i = 1; i < count; ++i) {
    var ride = getRide(u++, r.toLoc.lat - i / 60, r.toLoc.lng);
    await rest.submitPassengerRides(ride);
  }
  for (int i = 1; i < count; ++i) {
    var ride = getRide(u++, r.toLoc.lat - i / 60, r.toLoc.lng - i / 60);
    await rest.submitPassengerRides(ride);
  }
  for (int i = 1; i < count; ++i) {
    var ride = getRide(u++, r.toLoc.lat - i / 60, r.toLoc.lng + i / 60);
    await rest.submitPassengerRides(ride);
  }
  for (int i = 1; i < count; ++i) {
    var ride = getRide(u++, r.toLoc.lat + i / 60, r.toLoc.lng - i / 60);
    await rest.submitPassengerRides(ride);
  }
  for (int i = 1; i < count; ++i) {
    var ride = getRide(u++, r.toLoc.lat + i / 60, r.toLoc.lng + i / 60);
    await rest.submitPassengerRides(ride);
  }
  return true;
}
