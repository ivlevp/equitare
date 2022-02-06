import 'dart:convert' as convert;

import 'package:equitare/src/models/user.dart';
import 'package:equitare/src/service/geo_math.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' show LatLng;

enum RideStatus { inactive, active }

class UserRide {
  UserRide(
      {this.status = RideStatus.active,
      required LatLng start,
      required LatLng finish,
      required this.userId,
      required this.userType,
      required this.endRadius,
      required this.date,
      required this.fromTime,
      required this.toTime,
      required this.price,
      this.driverRideId = 0})
      : fromGeohash = GeoMath.geohash(start),
        toGeohash = GeoMath.geohash(finish);

  UserRide.fromJson(Map ride)
      : id = fromMap(EqDbColumn.eqId, ride),
        status = RideStatus.values[fromMap(EqDbColumn.eqStatus, ride)],
        userId = fromMap(EqDbColumn.eqUserId, ride),
        userType = fromMap(EqDbColumn.eqUserType, ride),
        fromGeohash = fromMap(EqDbColumn.eqFromGeohash, ride),
        toGeohash = fromMap(EqDbColumn.eqToGeohash, ride),
        endRadius = fromMap(EqDbColumn.eqEndRadius, ride),
        date = dateOrInt(fromMap(EqDbColumn.eqDate, ride)),
        fromTime = dateOrInt(fromMap(EqDbColumn.eqFromTime, ride)),
        toTime = dateOrInt(fromMap(EqDbColumn.eqToTime, ride)),
        driverRideId = fromMap(EqDbColumn.eqDriverRideId, ride),
        price = fromMap(EqDbColumn.eqPrice, ride) / 1.0;

  Map toJson() => {
        EqDbColumn.eqStatus.name: status.index,
        EqDbColumn.eqUserId.name: userId,
        EqDbColumn.eqUserType.name: userType,
        EqDbColumn.eqEndRadius.name: endRadius,
        EqDbColumn.eqDate.name: date,
        EqDbColumn.eqFromTime.name: fromTime,
        EqDbColumn.eqToTime.name: toTime,
        EqDbColumn.eqFromGeohash.name: fromGeohash,
        EqDbColumn.eqToGeohash.name: toGeohash,
        EqDbColumn.eqPrice.name: price,
        EqDbColumn.eqDriverRideId.name: driverRideId,
      };

  @override
  String toString() => convert.jsonEncode(toJson());

  final RideStatus status;
  int id = 0;
  final int userId;
  final int userType;
  final String fromGeohash;
  final String toGeohash;
  final int endRadius;
  final int date;
  final int fromTime;
  final int toTime;
  final int driverRideId;
  final double price;

  LatLng get start => GeoMath.fromGeohash(fromGeohash);

  LatLng get finish => GeoMath.fromGeohash(toGeohash);

  static V? fromMap<V>(EqDbColumn col, Map m) => m[col.name];
}
