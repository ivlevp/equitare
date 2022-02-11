import 'dart:async';
import 'dart:developer' as developer;

import 'package:equitare/src/bloc/chat_bloc.dart';
import 'package:equitare/src/models/user.dart';
import 'package:equitare/src/models/user_ride.dart';
import 'package:equitare/src/service/geo_math.dart';
import 'package:equitare/src/service/globals.dart';
import 'package:flutter/material.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:intl/intl.dart';

class RideBloc extends ChangeNotifier {
  RideBloc(this._chatNotifications) {
    Globals().dbService.subscribeChatGlobal(-1, _onDbNewMessage);
    Globals().dbService.subscribeInvitationGlobal(-1, _onDbNewInvitation);
  }

  final StreamController<EqChatNotification> _chatNotifications;
  final List<EqChatNotification> _deferredNotifications = [];
  late VoidCallback updateLocations;
  bool _canSendDeferred = true;

  String get _logSource => runtimeType.toString();

  void onUserRideSubmitted(UserRide ride) async {
    final List<String> result = GeoMath.buildTargetBounds(
        GeoMath.fromGeohash(ride.toGeohash), ride.endRadius.toDouble());
    final List<UserRide> close = await Globals().dbService.getRides(
        ride.userType == EqUserType.passenger.index
            ? EqUserType.driver
            : EqUserType.passenger,
        geoHashes: result,
        limit: 40);

    for (var compatRide in close) {
      if (compatRide.userType != ride.userType) {
        final start = DateFormat.Hm()
            .format(DateTime.fromMillisecondsSinceEpoch(compatRide.fromTime));
        final end = DateFormat.Hm()
            .format(DateTime.fromMillisecondsSinceEpoch(compatRide.toTime));

        final compatUser = Globals().getUser(compatRide.userId);
        final userType =
            compatUser.isPassenger ? 'with passenger'.tr : 'with driver'.tr;
        final String text =
            'Найдена подходящая совместная поездка $userType ${compatUser.name}. Выезд сегодня с $start по $end по цене ${compatRide.price.toStringAsFixed(0)} р.';
        developer.log(text, name: _logSource);
        _deferredNotifications.add(EqChatNotification(NotificationType.invite,
            ownerId: compatRide.userId,
            message: text,
            ride: compatRide,
            acceptInvitation: _sendInvitation,
            cancelInvitation: _cancelInvitation));
      }
    }
    _sendSelfRide(ride);
  }

  Future<void> onDeleteRide() async {
    if (Globals().userRide == null) return;
    final oldRide = Globals().userRide!;
    Globals().userRide = null;
    if (Globals().user.isDriver) {
      _submitMessage(Globals().user.id, oldRide.id,
          'Sorry, the ride is cancelled.'.tr);
      await Globals()
          .dbService
          .resetPassengerRidesForDriver(oldRide.id);
      await Globals().dbService.deleteUserRides(Globals().user.id);
    } else {
      if (Globals().user.id != oldRide.userId) {
        final driverRideId = oldRide.id;
        _submitSystemMessage(driverRideId,
            'Passenger %s has left the ride.'.trArgs([Globals().user.name]));
        await Globals().dbService.updatePassengerRide(Globals().user.id, 0);
      } else {
        await Globals().dbService.deleteUserRides(Globals().user.id);
      }
    }
    _chatNotifications.add(EqChatNotification(NotificationType.clear));
  }

  void _sendSelfRide(UserRide ride) async {
    _chatNotifications.add(EqChatNotification(NotificationType.clear));
    _canSendDeferred = true;

    final start = DateFormat.Hm()
        .format(DateTime.fromMillisecondsSinceEpoch(ride.fromTime));
    final end = DateFormat.Hm()
        .format(DateTime.fromMillisecondsSinceEpoch(ride.toTime));
    developer.log('Sending system message for new ride ${ride.id}',
        name: _logSource);

    String message = Globals().user.isPassenger
        ? 'Запланирована поездка пассажира ${Globals().user.name}.'
            'Выезд сегодня с $start по $end по цене ${ride.price.toStringAsFixed(0)} р.'
        : 'Детали поездки водителя ${Globals().user.name}:'
            '\n'
            'Выезд сегодня с $start по $end'
            '\n'
            'Цена ${ride.price.toStringAsFixed(0)} р.';
    _submitSystemMessage(ride.id, message);
  }

  void _onDbNewMessage(Map<String, dynamic> msg) {
    if (Globals().userRide == null) return;
    final rideId = msg[EqDbColumn.eqRideId.name];
    if (rideId != Globals().userRide!.id) return;

    final notification = EqChatNotification(NotificationType.message,
        message: msg[EqDbColumn.eqMessage.name],
        ownerId: msg[EqDbColumn.eqOwnerId.name]);
    _chatNotifications.add(notification);

    //_testChatNotification(0);

    _sendDeferredIfNeeded();
  }

  /*
  void _testChatNotification(int cnt) {
    Future.delayed(const Duration(seconds: 1), () {
      final notification = EqChatNotification(NotificationType.message,
          message: 'asd', ownerId: math.Random().nextInt(5));
      _chatNotifications.add(notification);
      _testChatNotification(cnt + 1);
    });
  }
  */

  Future<void> _onDbNewInvitation(Map<String, dynamic> msg) async {
    int oppId = msg[EqDbColumn.eqOppId.name];
    if (oppId != Globals().user.id) return;
    int dbId = msg[EqDbColumn.eqId.name];
    int rideId = msg[EqDbColumn.eqRideId.name];
    int ownerId = msg[EqDbColumn.eqOwnerId.name];
    int rideIdOrig = msg[EqDbColumn.eqRideIdOrig.name];
    final compatUser = Globals().getUser(ownerId);
    developer.log(
        'Got new invitation from ${compatUser.id} ${compatUser.type.name}',
        name: _logSource);
    compatUser.isPassenger
        ? _onInvitationFromPassenger(compatUser, rideId, rideIdOrig, dbId)
        : _onInvitationFromDriver(compatUser, rideId, dbId);
  }

  void _onInvitationFromPassenger(
      User passenger, int rideId, int rideIdOrig, int dbId) async {
    if (rideId != Globals().userRide!.id) return;

    final String text =
        'Пассажир ${passenger.name} хочет присоединиться к поездке.';
    developer.log(text, name: _logSource);
    _pushDeferredNotifications(EqChatNotification(NotificationType.invite,
        ownerId: passenger.id,
        rideId: rideIdOrig,
        dbId: dbId,
        message: text,
        ride: Globals().userRide,
        acceptInvitation: _acceptPassengerRequest,
        cancelInvitation: _cancelPassengerRequest));
  }

  void _pushDeferredNotifications(EqChatNotification notification) {
    _deferredNotifications.add(notification);
    _sendDeferredIfNeeded();
  }

  void _onInvitationFromDriver(User driver, int rideId, int dbId) async {
    //Global now: await Globals().dbService.subscribeChat(rideId, onNewMessage);
    try {
      await Globals().dbService.updatePassengerRide(Globals().user.id, rideId);
      await Globals().dbService.deleteInvitation(dbId);
      final ride = await Globals().dbService.getUserRide(rideId);
      Globals().userRide = ride;
      updateLocations();
      final notification = EqChatNotification(NotificationType.loadMessages,
          message:
              'Received invitation from driver %s. Track driver position on a map.'
                  .trArgs([driver.name]),
          ride: ride);
      _chatNotifications.add(notification);
      Future.delayed(const Duration(seconds: 2), () {
        _submitSystemMessage(rideId,
            'Passenger %s has joined the ride.'.trArgs([Globals().user.name]));
      });
    } on Exception catch (e) {
      developer.log('Failed to get ride $rideId', name: _logSource, error: e);
    }
    _sendDeferredIfNeeded();
  }

  void _sendDeferredIfNeeded() {
    if (_deferredNotifications.isEmpty || !_canSendDeferred) return;
    _canSendDeferred = false;
    _chatNotifications.add(_deferredNotifications.removeLast());
  }

  void _sendInvitation(EqChatNotification notification) {
    _canSendDeferred = true;
    int originalRideId = Globals().user.isDriver
        ? Globals().userRide!.id
        : notification.ride!.id;
    developer.log(
        'Sending new invitation to ${notification.ownerId} for $originalRideId',
        name: _logSource);
    try {
      Globals().dbService.submitInvitation(
          notification.ownerId, originalRideId, Globals().userRide!.id);
    } on Exception catch (e) {
      developer.log('Failed to submit invitation', name: _logSource, error: e);
    }
    _sendDeferredIfNeeded();
  }

  void _cancelInvitation(EqChatNotification notification) {
    _canSendDeferred = true;
    _sendDeferredIfNeeded();
  }

  void _acceptPassengerRequest(EqChatNotification notification) {
    _canSendDeferred = true;
    developer.log(
        'Sending requested invitation to ${notification.ownerId} for ${Globals().userRide!.id}',
        name: _logSource);
    try {
      Globals().dbService.submitInvitation(
          notification.ownerId, Globals().userRide!.id, Globals().userRide!.id);
      if (notification.dbId != null) {
        Globals().dbService.deleteInvitation(notification.dbId!);
      }
    } on Exception catch (e) {
      developer.log('Failed to submit invitation', name: _logSource, error: e);
    }
    _sendDeferredIfNeeded();
  }

  void _cancelPassengerRequest(EqChatNotification notification) {
    if (notification.dbId != null) {
      Globals().dbService.deleteInvitation(notification.dbId!);
    }
    _submitMessage(Globals().user.id, notification.rideId,
        'Sorry, the ride is cancelled.'.tr);
    _canSendDeferred = true;
    _sendDeferredIfNeeded();
  }

  Future<void> setCurrentUser(int userId) async {
    _deferredNotifications.clear();
    _canSendDeferred = true;
    _chatNotifications.add(EqChatNotification(NotificationType.clear));
    if (Globals().userRide != null) {
      _chatNotifications.add(EqChatNotification(NotificationType.loadMessages,
          ride: Globals().userRide));

      final invitations =
          await Globals().dbService.getInvitations(Globals().user.id);
      for (var i in invitations) {
        try {
          await Globals().dbService.getUserRide(i.rideIdOrig);
          await _onDbNewInvitation(i.toJson());
          return;
        } on Exception catch (_) {
          await Globals().dbService.deleteInvitation(i.dbId);
        }
      }
    }
  }

  void _submitSystemMessage(int rideId, String message) {
    _submitMessage(EqUser.system.index, rideId, message);
  }

  void _submitMessage(int userId, int rideId, String message) async {
    final msg = {
      EqDbColumn.eqMessage.name: message,
      EqDbColumn.eqOwnerId.name: userId,
      EqDbColumn.eqOppId.name: 0,
      EqDbColumn.eqDate.name: DateTime.now().millisecondsSinceEpoch,
      EqDbColumn.eqRideId.name: rideId
    };
    await Globals().dbService.submitMessage(msg);
  }

  Future<List<UserRide>> getOthersRides(LatLng currentLocation, double radius) async {
    List<String> result = GeoMath.buildTargetBounds(currentLocation, radius);
    return await Globals().dbService.getRides(
        Globals().user.isPassenger ? EqUserType.driver : EqUserType.passenger,
        geoHashes: result,
        toGeohash: false,
        limit: 40);
  }
}
