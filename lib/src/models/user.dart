import 'package:get/get_utils/src/extensions/internacionalization.dart';

enum EqDbColumn {
  eqId,
  eqDate,
  eqEndRadius,
  eqFromGeohash,
  eqFromTime,
  eqPrice,
  eqStatus,
  eqToGeohash,
  eqToTime,
  eqType,
  eqName,
  eqCreated,
  eqUpdated,
  eqUserId,
  eqUserType,
  eqMessage,
  eqOwnerId,
  eqOppId,
  eqRideId,
  eqDriverRideId,
  eqRideIdOrig,
}

int dateOrInt(var v) => v is DateTime ? v.millisecondsSinceEpoch : v;

enum EqUser { system, sofia, pasha, alex, alice, driver }

extension EqUserFriendly on EqUser {
  get name {
    switch (this) {
      case EqUser.system:
        return 'System'.tr;
      case EqUser.driver:
        return 'Driver'.tr;
      case EqUser.sofia:
        return 'Соня';
      case EqUser.pasha:
        return 'Паша';
      case EqUser.alex:
        return 'Алёша';
      case EqUser.alice:
        return 'Алиса';
    }
  }
}

enum EqUserStatus { ok, disabled }
enum EqUserType { passenger, driver }

class User {
  User(
      {required this.id,
      required this.type,
      required this.status,
      required this.name,
      required this.created,
      required this.updated});

  User.empty()
      : id = EqUser.sofia.index,
        type = EqUserType.passenger,
        name = EqUser.sofia.name,
        created = DateTime.now(),
        updated = DateTime.now();

  factory User.fromJson(Map map) => User(
      id: map[EqDbColumn.eqId.name],
      type: EqUserType.values[map[EqDbColumn.eqType.name]],
      name: map[EqDbColumn.eqName.name],
      status: EqUserStatus.values[map[EqDbColumn.eqStatus.name]],
      created:
          DateTime.fromMicrosecondsSinceEpoch(map[EqDbColumn.eqCreated.name]),
      updated:
          DateTime.fromMicrosecondsSinceEpoch(map[EqDbColumn.eqUpdated.name]));

  Map toJson() => {
        EqDbColumn.eqId.name: id,
        EqDbColumn.eqType.name: type.index,
        EqDbColumn.eqName.name: name,
        EqDbColumn.eqStatus.name: status.index,
        EqDbColumn.eqCreated.name: created.millisecondsSinceEpoch,
        EqDbColumn.eqUpdated.name: updated.millisecondsSinceEpoch,
      };

  bool get isDriver => type == EqUserType.driver;
  bool get isPassenger => type == EqUserType.passenger;

  @override
  String toString() => toJson().toString();

  int id;
  EqUserType type;
  EqUserStatus status = EqUserStatus.ok;
  String name;
  DateTime created;
  DateTime updated;
}

class UserLocation {
  UserLocation(
      {required this.date, required this.fromGeohash, required this.userId});

  factory UserLocation.fromJson(Map map) => UserLocation(
      userId: map[EqDbColumn.eqUserId.name],
      fromGeohash: map[EqDbColumn.eqFromGeohash.name],
      date: DateTime.fromMicrosecondsSinceEpoch(map[EqDbColumn.eqDate.name]));

  Map toJson() => {
        EqDbColumn.eqUserId.name: userId,
        EqDbColumn.eqFromGeohash.name: fromGeohash,
        EqDbColumn.eqDate.name: date.millisecondsSinceEpoch,
      };

  @override
  String toString() => toJson().toString();

  final int userId;
  final String fromGeohash;
  final DateTime date;
}

class Invitation {
  Invitation({
    required this.dbId,
    required this.ownerId,
    required this.oppId,
    required this.rideId,
    required this.rideIdOrig,
  });

  factory Invitation.fromJson(Map map) => Invitation(
        dbId: map[EqDbColumn.eqId.name],
        ownerId: map[EqDbColumn.eqOwnerId.name],
        oppId: map[EqDbColumn.eqOppId.name],
        rideId: map[EqDbColumn.eqRideId.name],
        rideIdOrig: map[EqDbColumn.eqRideIdOrig.name],
      );

  Map<String, dynamic> toJson() => {
        EqDbColumn.eqId.name: dbId,
        EqDbColumn.eqOwnerId.name: ownerId,
        EqDbColumn.eqOppId.name: oppId,
        EqDbColumn.eqRideId.name: rideId,
        EqDbColumn.eqRideIdOrig.name: rideIdOrig,
      };

  @override
  String toString() => toJson().toString();

  final int dbId;
  final int ownerId;
  final int oppId;
  final int rideId;
  final int rideIdOrig;
}
