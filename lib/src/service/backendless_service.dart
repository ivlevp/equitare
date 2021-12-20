import 'dart:async';
import 'dart:convert' as convert;
import 'dart:developer' as developer;

import 'package:backendless_sdk/backendless_sdk.dart';
import 'package:equitare/src/models/location.dart';
import 'package:equitare/src/models/user.dart' as eq;
import 'package:equitare/src/models/user.dart';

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
      status: RideStatus.values[ride['status']],
      userId: ride['userId'],
      userType: ride['userType'],
      fromLoc: Location.fromJson(convert.jsonDecode(ride['fromLoc'])),
      toLoc: Location.fromJson(convert.jsonDecode(ride['toLoc'])),
      endRadius: ride['endRadius'],
      date: (ride['date'] as double).toInt(),
      fromTime: (ride['fromTime'] as double).toInt(),
      toTime: (ride['toTime'] as double).toInt(),
      price: ride['price']);

  Map toJson() => {
        'status': status.index,
        'userId': userId,
        'userType': userType,
        'fromLoc': convert.jsonEncode(fromLoc.toJson()),
        'toLoc': convert.jsonEncode(toLoc.toJson()),
        'endRadius': endRadius,
        'date': date,
        'fromTime': fromTime,
        'toTime': toTime,
        'price': price,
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
  final int price;
}

class BackendlessService {
  BackendlessService({required this.passengerRides}) {
    Backendless.initApp(
        applicationId: _applicationId,
        androidApiKey: _androidApiKey,
        iosApiKey: _iosApiKey);
    Backendless.setUrl(_serverUrl);

    _createTablesIfAbsent();

    Backendless.data.of(_rideTable).rt().addCreateListener((response) {
      developer.log('Created ride record $response', name: _logSource);
      try {
        var ride = PassengerRide.fromJson(response);
        passengerRides.add(ride);
      } on Exception catch (e) {
        developer.log('Created ride parse error', name: _logSource, error: e);
      }
    });
  }

  void _createTablesIfAbsent() async {
    if (!await _ifTableExists(_userTable)) {
      _saveUsers();
    }
  }

  Future<bool> _ifTableExists(String name) async {
    try {
      await Backendless.data.of(name).findFirst();
      developer.log('Table "$name" exists', name: _logSource);
      return true;
    } on Exception catch (e) {
      developer.log('Table "$name" does not exist', error: e, name: _logSource);
      return false;
    }
  }

  void _saveUsers() async {
    for (var user in eq.EqUser.values) {
      eq.User u = eq.User(
          id: user.index,
          type: user == eq.EqUser.driver
              ? eq.UserType.driver
              : eq.UserType.passenger,
          status: eq.UserStatus.ok,
          name: user.name,
          created: DateTime.now(),
          updated: DateTime.now());
      developer.log('Creating user ${u.toJson()}', name: _logSource);
      try {
        await Backendless.data.of(_userTable).save(u.toJson());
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

  static const _rideTable = 'eqRides';
  static const _userTable = 'eqUsers';

  String get _logSource => runtimeType.toString();

  final StreamSink<PassengerRide> passengerRides;

  void setPassengerRide(PassengerRide ride) async {
    try {
      await Backendless.data
          .of(_rideTable)
          .remove(whereClause: 'userId=${ride.userId}')
          .then((response) {
        developer.log('PassengerRide deleted $response', name: _logSource);
      });
    } on Exception catch (e) {
      developer.log('Failed to delete PassengerRide $ride',
          name: _logSource, error: e);
    }
    try {
      await Backendless.data
          .of(_rideTable)
          .save(ride.toJson())
          .then((response) {
        developer.log('PassengerRide saved $response', name: _logSource);
      });
    } on Exception catch (e) {
      developer.log('Failed to save PassengerRide $ride',
          name: _logSource, error: e);
    }
  }

  void deleteAllPassengerRides(int userId) async {
    try {
      await Backendless.data
          .of(_rideTable)
          .remove(whereClause: 'userId=$userId')
          .then((response) {
        developer.log('All passenger rides deleted $response for user $userId',
            name: _logSource);
      });
    } on Exception catch (e) {
      developer.log('Failed to delete all passenger rides for user $userId',
          name: _logSource, error: e);
    }
  }

  Future<List<PassengerRide>> getAllPassengerRides() async {
    DataQueryBuilder queryBuilder = DataQueryBuilder()
      ..whereClause = 'userType=${UserType.passenger.index}';

    return await _getRides(queryBuilder);
  }

  Future<List<PassengerRide>> getUserRides(int userId) async {
    DataQueryBuilder queryBuilder = DataQueryBuilder()
      ..whereClause = 'userId=$userId';

    return await _getRides(queryBuilder);
  }

  Future<List<PassengerRide>> _getRides(DataQueryBuilder queryBuilder) async {
    try {
      var list = await Backendless.data.of(_rideTable).find(queryBuilder);
      if (list == null) return [];
      return list.map((e) => PassengerRide.fromJson(e!)).toList();
    } on Exception catch (e) {
      developer.log('Failed to load passenger rides',
          name: _logSource, error: e);
    }
    return [];
  }
}
