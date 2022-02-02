import 'dart:async';
import 'dart:developer' as developer;

import 'package:equitare/src/bloc/chat_bloc.dart';
import 'package:equitare/src/models/user.dart';
import 'package:equitare/src/models/user_ride.dart';
import 'package:equitare/src/service/geo_math.dart';
import 'package:equitare/src/service/globals.dart';
import 'package:intl/intl.dart';

class RideBloc {
  RideBloc(this._currentUser, this._chatNotifications) {
    _currentUser.stream.listen(_onCurrentUser);
  }

  final StreamController<int> _currentUser;
  final StreamController<EqChatNotification> _chatNotifications;
  final List<EqChatNotification> _deferredNotifications = [];
  String get _logSource => runtimeType.toString();

  void onUserRide(UserRide ride) async {
    await Globals().dbService.subscribeChat(ride.id, onNewMessage);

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
        final String text =
            'Найдена подходящая совместная поездка пользователя ${compatUser.name}. Выезд сегодня с $start по $end по цене ${compatRide.price.toStringAsFixed(0)} р.';
        developer.log(text, name: _logSource);
        _deferredNotifications.add(EqChatNotification(
            NotificationType.invite, text,
            ride: compatRide, acceptInvitation: _sendInvitation));
      }
    }
    _sendSelfRide(ride);
  }

  void _sendSelfRide(UserRide ride) async {
    _chatNotifications.add(EqChatNotification(NotificationType.clear, ''));

    final start = DateFormat.Hm()
        .format(DateTime.fromMillisecondsSinceEpoch(ride.fromTime));
    final end = DateFormat.Hm()
        .format(DateTime.fromMillisecondsSinceEpoch(ride.toTime));
    developer.log('Sending system message for new ride ${ride.id}',
        name: _logSource);

    final String text =
        'Запланирована новая поездка пользователем ${Globals().user.name}. Выезд сегодня с $start по $end по цене ${ride.price.toStringAsFixed(0)} р.';
    final msg = {
      EqDbColumn.eqMessage.name: text,
      EqDbColumn.eqOwnerId.name: EqUser.system.index,
      EqDbColumn.eqOppId.name: 0,
      EqDbColumn.eqDate.name: DateTime.now().millisecondsSinceEpoch,
      EqDbColumn.eqRideId.name: ride.id
    };
    await Globals().dbService.submitMessage(msg);
  }

  void onNewMessage(Map<String, dynamic> msg) {
    final notification = EqChatNotification(
        NotificationType.message, msg[EqDbColumn.eqMessage.name],
        ownerId: msg[EqDbColumn.eqOwnerId.name]);
    _chatNotifications.add(notification);

    if (_deferredNotifications.isEmpty) {
      developer.log('No deferred notifications', name: _logSource);
      return;
    }

    for (var n in _deferredNotifications) {
      _chatNotifications.add(n);
    }
    _deferredNotifications.clear();
  }

  void onNewInvitation(Map<String, dynamic> msg) async {
    developer.log('Got new invitation', name: _logSource);
    int rideId = msg[EqDbColumn.eqRideId.name];
    await Globals().dbService.subscribeChat(rideId, onNewMessage);
    try {
      final ride = await Globals().dbService.getUserRide(rideId);
      final notification = EqChatNotification(
          NotificationType.loadMessages, 'Получено приглашение',
          ride: ride);
      _chatNotifications.add(notification);
    } on Exception catch (e) {
      developer.log('Failed to get ride $rideId', name: _logSource, error: e);
    }
  }

  void _sendInvitation(EqChatNotification notification) {
    developer.log(
        'Sending new invitation to ${notification.ride!.userId} for ${Globals().userRide!.id}',
        name: _logSource);
    Globals()
        .dbService
        .submitInvitation(notification.ride!.userId, Globals().userRide!.id);
  }

  _onCurrentUser(int userId) {
    Globals().dbService.subscribeInvitation(userId, onNewInvitation);
  }
}
