import 'dart:async';
import 'dart:developer' as developer;
import 'dart:math' as math;

import 'package:equitare/src/bloc/chat_bloc.dart';
import 'package:equitare/src/models/user.dart';
import 'package:equitare/src/models/user_ride.dart';
import 'package:equitare/src/service/geo_math.dart';
import 'package:equitare/src/service/globals.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';
import 'package:intl/intl.dart';

class RideBloc {
  RideBloc(this._currentUser, this._chatNotifications) {
    _currentUser.stream.listen(_onSetCurrentUser);
    Globals().dbService.subscribeChatGlobal(-1, onDbNewMessage);
    Globals().dbService.subscribeInvitationGlobal(-1, onDbNewInvitation);
  }

  final StreamController<int> _currentUser;
  final StreamController<EqChatNotification> _chatNotifications;
  final List<EqChatNotification> _deferredNotifications = [];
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

        final compatUser = await Globals().getUser(compatRide.userId);
        final userType =
            compatUser.isPassenger ? 'with passenger'.tr : 'with driver'.tr;
        final String text =
            'Найдена подходящая совместная поездка $userType ${compatUser.name}. Выезд сегодня с $start по $end по цене ${compatRide.price.toStringAsFixed(0)} р.';
        developer.log(text, name: _logSource);
        _deferredNotifications.add(EqChatNotification(NotificationType.invite,
            message: text,
            ride: compatRide,
            acceptInvitation: _sendInvitation,
            cancelInvitation: _cancelInvitation));
      }
    }
    _sendSelfRide(ride);
  }

  void _sendSelfRide(UserRide ride) async {
    _chatNotifications.add(EqChatNotification(NotificationType.clear));

    final start = DateFormat.Hm()
        .format(DateTime.fromMillisecondsSinceEpoch(ride.fromTime));
    final end = DateFormat.Hm()
        .format(DateTime.fromMillisecondsSinceEpoch(ride.toTime));
    developer.log('Sending system message for new ride ${ride.id}',
        name: _logSource);

    final String message =
        'Запланирована новая поездка пользователем ${Globals().user.name}. Выезд сегодня с $start по $end по цене ${ride.price.toStringAsFixed(0)} р.';
    _submitSystemMessage(ride.id, message);
  }

  void onDbNewMessage(Map<String, dynamic> msg) {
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

  void _testChatNotification(int cnt) {
    Future.delayed(const Duration(seconds: 1), () {
      final notification = EqChatNotification(NotificationType.message,
          message: 'asd', ownerId: math.Random().nextInt(5));
      _chatNotifications.add(notification);
      _testChatNotification(cnt + 1);
    });
  }

  void onDbNewInvitation(Map<String, dynamic> msg) async {
    int oppId = msg[EqDbColumn.eqOppId.name];
    if (oppId != Globals().user.id) return;

    int ownerId = msg[EqDbColumn.eqOwnerId.name];
    int rideId = msg[EqDbColumn.eqRideId.name];
    final compatUser = await Globals().getUser(ownerId);
    developer.log(
        'Got new invitation from ${compatUser.name} ${compatUser.type}',
        name: _logSource);
    compatUser.isPassenger
        ? onInvitationFromPassenger(rideId)
        : onInvitationFromDriver(compatUser, rideId);
  }

  void onInvitationFromPassenger(int rideId) async {}

  void onInvitationFromDriver(User driver, int rideId) async {
    //Global now: await Globals().dbService.subscribeChat(rideId, onNewMessage);
    try {
      final ride = await Globals().dbService.getUserRide(rideId);
      final notification = EqChatNotification(NotificationType.loadMessages,
          message: 'Received invitation from driver %s'.trArgs([driver.name]),
          ride: ride);
      Globals().userRide = ride;
      _chatNotifications.add(notification);
      Future.delayed(const Duration(seconds: 3), () {
        _submitSystemMessage(
            rideId,
            'Passenger %s has joined the ride.'
                .trArgs([Globals().user.name]));
      });
    } on Exception catch (e) {
      developer.log('Failed to get ride $rideId', name: _logSource, error: e);
    }
  }

  void _sendDeferredIfNeeded() {
    if (_deferredNotifications.isEmpty) return;
    _chatNotifications.add(_deferredNotifications.removeLast());
  }

  void _sendInvitation(EqChatNotification notification) {
    developer.log(
        'Sending new invitation to ${notification.ride!.userId} for ${Globals().userRide!.id}',
        name: _logSource);
    try {
      Globals()
          .dbService
          .submitInvitation(notification.ride!.userId, Globals().userRide!.id);
    } on Exception catch (e) {
      developer.log('Failed to submit invitation', name: _logSource, error: e);
    }
    _sendDeferredIfNeeded();
  }

  void _cancelInvitation(EqChatNotification notification) {
    _sendDeferredIfNeeded();
  }

  void _onSetCurrentUser(int userId) async {
    _deferredNotifications.clear();
    _chatNotifications.add(EqChatNotification(NotificationType.clear));
    if (Globals().userRide != null) {
      _chatNotifications.add(EqChatNotification(NotificationType.loadMessages,
          ride: Globals().userRide));
    }
  }

  void _submitSystemMessage(int rideId, String message) async {
    final msg = {
      EqDbColumn.eqMessage.name: message,
      EqDbColumn.eqOwnerId.name: EqUser.system.index,
      EqDbColumn.eqOppId.name: 0,
      EqDbColumn.eqDate.name: DateTime.now().millisecondsSinceEpoch,
      EqDbColumn.eqRideId.name: rideId
    };
    await Globals().dbService.submitMessage(msg);
  }
}
