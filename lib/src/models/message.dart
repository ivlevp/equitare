import 'dart:convert' as convert;

import 'package:equitare/src/models/user.dart';

class Message {
  Message(
      {required this.ownerId,
      required this.oppId,
      required this.date,
      required this.rideId,
      required this.message});

  Message.fromJson(Map ride)
      : ownerId = fromMap(EqDbColumn.eqOwnerId, ride),
        oppId = fromMap(EqDbColumn.eqOppId, ride),
        date = dateOrInt(fromMap(EqDbColumn.eqDate, ride)),
        rideId = fromMap(EqDbColumn.eqRideId, ride),
        message = fromMap(EqDbColumn.eqMessage, ride);

  Map toJson() => {
        EqDbColumn.eqOwnerId.name: ownerId,
        EqDbColumn.eqOppId.name: oppId,
        EqDbColumn.eqDate.name: date,
        EqDbColumn.eqRideId.name: rideId,
        EqDbColumn.eqMessage.name: message,
      };

  @override
  String toString() => convert.jsonEncode(toJson());

  final int ownerId;
  final int oppId;
  final int date;
  final int rideId;
  final String message;

  static V? fromMap<V>(EqDbColumn col, Map m) => m[col.name];
}
