import 'dart:async';
import 'dart:convert' as convert;
import 'dart:developer' as developer;

import 'package:backendless_sdk/backendless_sdk.dart';
import 'package:equitare/src/models/location.dart';
import 'package:equitare/src/models/user.dart';
import 'package:equitare/src/service/db_service.dart';
import 'package:equitare/src/service/geo_math.dart';
import 'package:google_maps_cluster_manager/google_maps_cluster_manager.dart';

enum RideStatus { inactive, active }

class PassengerRide {
  const PassengerRide(
      {this.status = RideStatus.active,
      required this.userId,
      required this.userType,
      required this.fromLoc,
      required this.toLoc,
      required this.endRadius,
      required this.date,
      required this.fromTime,
      required this.toTime,
      required this.price});

  factory PassengerRide.fromJson(Map ride) => PassengerRide(
      status: RideStatus.values[fromMap(EqDbColumn.eqStatus, ride)],
      userId: fromMap(EqDbColumn.eqUserId, ride),
      userType: fromMap(EqDbColumn.eqUserType, ride),
      fromLoc: Location.fromJson(
          convert.jsonDecode(fromMap(EqDbColumn.eqFromLoc, ride))),
      toLoc: Location.fromJson(
          convert.jsonDecode(fromMap(EqDbColumn.eqToLoc, ride))),
      endRadius: fromMap(EqDbColumn.eqEndRadius, ride),
      date: dateOrInt(fromMap(EqDbColumn.eqDate, ride)),
      fromTime: dateOrInt(fromMap(EqDbColumn.eqFromTime, ride)),
      toTime: dateOrInt(fromMap(EqDbColumn.eqToTime, ride)),
      price: fromMap(EqDbColumn.eqPrice, ride));

  Map toJson() => {
        EqDbColumn.eqStatus.name: status.index,
        EqDbColumn.eqUserId.name: userId,
        EqDbColumn.eqUserType.name: userType,
        EqDbColumn.eqFromLoc.name: convert.jsonEncode(fromLoc.toJson()),
        EqDbColumn.eqToLoc.name: convert.jsonEncode(toLoc.toJson()),
        EqDbColumn.eqEndRadius.name: endRadius,
        EqDbColumn.eqDate.name: date,
        EqDbColumn.eqFromTime.name: fromTime,
        EqDbColumn.eqToTime.name: toTime,
        EqDbColumn.eqFromGeohash.name: fromGeohash,
        EqDbColumn.eqToGeohash.name: toGeohash,
        EqDbColumn.eqPrice.name: price,
      };

  @override
  String toString() => convert.jsonEncode(toJson());

  final RideStatus status;
  final int id = 0;
  final int userId;
  final int userType;
  final Location fromLoc;
  final Location toLoc;
  final int endRadius;
  final int date;
  final int fromTime;
  final int toTime;
  final double price;

  String get fromGeohash =>
      Geohash.encode(GeoMath.latLng(fromLoc), codeLength: 7);

  String get toGeohash => Geohash.encode(GeoMath.latLng(toLoc), codeLength: 7);

  static V? fromMap<V>(EqDbColumn col, Map m) => m[col.name];
}

class BackendlessService implements DBService {
  BackendlessService() {
    Backendless.initApp(
        applicationId: _applicationId,
        androidApiKey: _androidApiKey,
        iosApiKey: _iosApiKey);
    Backendless.setUrl(_serverUrl);

    _createTablesIfAbsent();

    Backendless.data.of(DBService.rideTable).rt().addCreateListener((response) {
      developer.log('Created ride record $response', name: _logSource);
      try {
        //var ride = PassengerRide.fromJson(response);
        //passengerRides.add(ride);
      } on Exception catch (e) {
        developer.log('Created ride parse error', name: _logSource, error: e);
      }
    });
  }

  void _createTablesIfAbsent() async {
    if (!await _ifTableExists(DBService.userTable)) {
      _saveUsers();
    }
  }

  Future<bool> _ifTableExists(String name) async {
    try {
      int? count = await Backendless.data.of(name).getObjectCount();
      if (count == null || count == 0) return false;
      developer.log('Table "$name" is not empty', name: _logSource);
      return true;
    } on Exception catch (e) {
      developer.log('Table "$name" does not exist', error: e, name: _logSource);
      return false;
    }
  }

  void _saveUsers() async {
    for (var user in EqUser.values) {
      User u = User(
          id: user.index,
          type:
              user == EqUser.driver ? EqUserType.driver : EqUserType.passenger,
          status: EqUserStatus.ok,
          name: user.name,
          created: DateTime.now(),
          updated: DateTime.now());
      developer.log('Creating user ${u.toJson()}', name: _logSource);
      try {
        await Backendless.data.of(DBService.userTable).save(u.toJson());
        developer.log('User created', name: _logSource);
      } on Exception catch (e) {
        developer.log('Failed to save user $user', name: _logSource, error: e);
      }
    }
  }

  static const _serverUrl = 'https://eu-api.backendless.com';
  static const _applicationId = '5515B768-7702-2402-FFEF-1899C3291D00';
  static const _androidApiKey = 'DAE45943-F3CB-4F4F-B3B7-8DFA0D3FA288';
  static const _iosApiKey = '18077DC6-0D20-428F-969E-06B51F7AE557';

  String get _logSource => runtimeType.toString();

  //final StreamSink<PassengerRide> passengerRides;

  @override
  Future<void> setPassengerRide(PassengerRide ride) async {
    try {
      await Backendless.data
          .of(DBService.rideTable)
          .remove(whereClause: '${EqDbColumn.eqUserId.name}=${ride.userId}')
          .then((response) {
        developer.log('PassengerRide deleted $response', name: _logSource);
      });
    } on Exception catch (e) {
      developer.log('Failed to delete PassengerRide $ride',
          name: _logSource, error: e);
    }
    try {
      await Backendless.data
          .of(DBService.rideTable)
          .save(ride.toJson())
          .then((response) {
        developer.log('PassengerRide saved $response', name: _logSource);
      });
    } on Exception catch (e) {
      developer.log('Failed to save PassengerRide $ride',
          name: _logSource, error: e);
    }
  }

  @override
  Future<void> deleteUserRides(int userId) async {
    try {
      await Backendless.data
          .of(DBService.rideTable)
          .remove(whereClause: '${EqDbColumn.eqUserId.name}=$userId')
          .then((response) {
        developer.log('All passenger rides deleted $response for user $userId',
            name: _logSource);
      });
    } on Exception catch (e) {
      developer.log('Failed to delete all passenger rides for user $userId',
          name: _logSource, error: e);
    }
  }

  @override
  Future<List<PassengerRide>> getAllPassengerRides({List<String>? geoHashes}) async {
    DateTime n = DateTime.now();
    const int count = 99;
    List<PassengerRide> res = [];
    String where = '${EqDbColumn.eqUserType.name}=${EqUserType.passenger.index}';
    if (geoHashes != null) {
      var s = geoHashes.join('%\' OR eqToGeohash like \'');
      where += ' AND (eqToGeohash like \'$s%\')';
    }
    for (int i = 0; i < count / 100 + 1; ++i) {
      DataQueryBuilder queryBuilder = DataQueryBuilder()
        ..pageSize = 100
        ..offset = 100 * i
        ..whereClause = where;

      res.addAll(await _getRides(queryBuilder));
    }
    developer.log('Call duration ${DateTime.now().difference(n)}');
    return res;
  }

  @override
  Future<List<PassengerRide>> getUserRides(int userId) async {
    DataQueryBuilder queryBuilder = DataQueryBuilder()
      ..whereClause = '${EqDbColumn.eqUserId.name}=$userId';

    return await _getRides(queryBuilder);
  }

  Future<List<PassengerRide>> _getRides(DataQueryBuilder queryBuilder) async {
    try {
      var list = await Backendless.data.of(DBService.rideTable).find(queryBuilder);
      if (list == null) return [];
      return list.map((e) => PassengerRide.fromJson(e!)).toList();
    } on Exception catch (e) {
      developer.log('Failed to load passenger rides',
          name: _logSource, error: e);
    }
    return [];
  }

  @override
  Future<void> submitRide(PassengerRide ride) {
    // TODO: implement submitPassengerRides
    throw UnimplementedError();
  }
}
