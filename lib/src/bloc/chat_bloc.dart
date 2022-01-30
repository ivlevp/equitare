import 'dart:async';
import 'dart:developer' as developer;

import 'package:dash_chat_2/dash_chat_2.dart';
import 'package:equitare/src/models/user.dart';
import 'package:equitare/src/models/user_ride.dart';
import 'package:equitare/src/service/globals.dart';
import 'package:flutter/material.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';
import 'package:intl/intl.dart';

enum QuickReplyType { system, invite }

class ChatBloc extends ChangeNotifier {
  ChatBloc(this._userRideStream) {
    _userRideStream.stream.listen(_onUserRide);
  }

  final StreamController<UserRide> _userRideStream;
  final messages = <ChatMessage>[];
  String get _logSource => runtimeType.toString();
  int unreadMessages = 0;
  bool needReply = false;

  void markAllRead() {
    unreadMessages = 0;
  }

  static ChatUser get user => ChatUser(
        firstName: Globals().user.name,
        id: Globals().user.id.toString(),
      );

  static final ChatUser _systemUser = ChatUser(
    firstName: 'System'.tr,
    id: EqUser.system.index.toString(),
  );

  static const messageOptions = MessageOptions(
      showOtherUsersAvatar: false,
      showTime: true,
      messageTextBuilder: _messageTextBuilder);

  void onSendMessage(ChatMessage message) {
    _submitMessage(message.text, Globals().user.id.toString());
  }

  static void sendSystemMessage(String message) {
    _submitMessage(message, _systemUser.id);
  }

  void sendInviteMessage(String message) {
    final msg = {
      EqDbColumn.eqMessage.name: message,
      EqDbColumn.eqOwnerId.name: 0,
      EqDbColumn.eqOppId.name: 1,
      EqDbColumn.eqDate.name: DateTime.now().millisecondsSinceEpoch,
      EqDbColumn.eqRideId.name: Globals().userRide!.id
    };
    Globals().dbService.submitMessage(msg);
  }

  static void _submitMessage(String message, String userId) {
    if (Globals().userRide == null) {
      Globals().showError('Submit a ride.'.tr);
      return;
    }
    final msg = {
      EqDbColumn.eqMessage.name: message,
      EqDbColumn.eqOwnerId.name: userId,
      EqDbColumn.eqDate.name: DateTime.now().millisecondsSinceEpoch,
      EqDbColumn.eqRideId.name: Globals().userRide!.id
    };
    Globals().dbService.submitMessage(msg);
  }

  void quickReply(QuickReply r) {
    needReply = false;
    if (r.customProperties == null || r.customProperties![QuickReplyType.invite.name] == null) return;

    final ChatMessage chatMsg = ChatMessage(
        createdAt: DateTime.now(),
        user: _systemUser,
        text: r.customProperties![QuickReplyType.invite.name] == true ? 'Приглашение отправлено.' : 'Отказано.'
    );
    messages.insert(0, chatMsg);
    notifyListeners();
  }

  static Widget _messageTextBuilder(ChatMessage message,
      ChatMessage? previousMessage, ChatMessage? nextMessage) {
    if (message.user.id != _systemUser.id) {
      return DefaultMessageText(
        message: message,
        isOwnMessage: message.user.id == user.id,
        messageOptions: messageOptions,
      );
    }
    return SystemMessageText(message);
  }

  void onNewMessage(Map<String, dynamic> msg) {
    //if (Globals().userRide == null) return;
    List<QuickReply> replies = [];
    if (msg[EqDbColumn.eqOppId.name] != null) {
      replies.add(QuickReply(title: 'Invite'.tr, customProperties: { QuickReplyType.invite.name: true }));
      replies.add(QuickReply(title: 'Reject'.tr, customProperties: { QuickReplyType.invite.name: false }));
      needReply = true;
    }
    final int ownerId = msg[EqDbColumn.eqOwnerId.name] as int;
    final ChatMessage chatMsg = ChatMessage(
        createdAt: DateTime.now(),
        quickReplies : replies.isNotEmpty ? replies : null,
        user: ChatUser(
          firstName: EqUserFriendly(EqUser.values[ownerId]).name,
          id: ownerId.toString(),
        ),
        text: msg[EqDbColumn.eqMessage.name]);
    messages.insert(0, chatMsg);
    unreadMessages++;
    notifyListeners();
  }

  void _onUserRide(UserRide ride) async {
    developer.log('Subscribing to ${ride.id}', name: _logSource);
    await Globals().dbService.subscribeChat(ride.id, onNewMessage);
    developer.log('Subscribed to ${ride.id}', name: _logSource);
    messages.clear();
    unreadMessages = 0;

    final start = DateFormat.Hm()
        .format(DateTime.fromMillisecondsSinceEpoch(ride.fromTime));
    final end = DateFormat.Hm()
        .format(DateTime.fromMillisecondsSinceEpoch(ride.toTime));
    developer.log('Sending system message for new ride ${ride.id}',
        name: _logSource);
    sendSystemMessage(
        'Запланирована новая поездка пользователем ${Globals().user.name}. Выезд сегодня с $start по $end по цене ${ride.price.toStringAsFixed(0)} р.');
    notifyListeners();

    Future.delayed(const Duration(seconds: 5), () {
      sendInviteMessage('Пассажир ${Globals().user.name} xочет присоединиться к поездке.');
    });
  }
}

class SystemMessageText extends DefaultMessageText {
  const SystemMessageText(ChatMessage message)
      : super(
            message: message,
            isOwnMessage: false,
            messageOptions: ChatBloc.messageOptions,
            key: null);

  @override
  Widget build(BuildContext context) => Column(children: [
        Text(
          message.text,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.red)
        )
      ]);
}
