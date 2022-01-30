import 'dart:async';
import 'dart:developer' as developer;

import 'package:backendless_sdk/backendless_sdk.dart';
import 'package:equitare/src/models/user.dart';
import 'package:equitare/src/models/user_ride.dart';
import 'package:equitare/src/service/db_service.dart';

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
  Future<int> setPassengerRide(UserRide ride) async {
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
    return 0;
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
  Future<List<UserRide>> getAllPassengerRides(
      {List<String>? geoHashes, int limit = 20}) async {
    const int count = 99;
    List<UserRide> res = [];
    String where =
        '${EqDbColumn.eqUserType.name}=${EqUserType.passenger.index}';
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
    return res;
  }

  @override
  Future<List<UserRide>> getUserRides(int userId) async {
    DataQueryBuilder queryBuilder = DataQueryBuilder()
      ..whereClause = '${EqDbColumn.eqUserId.name}=$userId';

    return await _getRides(queryBuilder);
  }

  Future<List<UserRide>> _getRides(DataQueryBuilder queryBuilder) async {
    try {
      var list =
          await Backendless.data.of(DBService.rideTable).find(queryBuilder);
      if (list == null) return [];
      return list.map((e) => UserRide.fromJson(e!)).toList();
    } on Exception catch (e) {
      developer.log('Failed to load passenger rides',
          name: _logSource, error: e);
    }
    return [];
  }

  @override
  Future<int> submitRide(UserRide ride) {
    throw UnimplementedError();
  }

  @override
  Future<void> submitMessage(Map<String, dynamic> msg) {
    throw UnimplementedError();
  }

  @override
  Future<void> subscribeChat(int rideId, void Function(Map<String, dynamic> p1) callback) {
    throw UnimplementedError();
  }
}
