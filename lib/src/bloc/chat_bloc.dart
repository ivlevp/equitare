import 'package:dash_chat/dash_chat.dart';
import 'package:equitare/src/models/user.dart';
import 'package:equitare/src/service/globals.dart';
import 'package:flutter/material.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';

class ChatBloc extends ChangeNotifier {
  ChatBloc() {
    Globals().dbService.subscribeChat(onNewMessage);
  }

  final messages = <ChatMessage>[];

  ChatUser get user => ChatUser(
        name: Globals().user.name,
        uid: Globals().user.id.toString(),
      );

  final ChatUser driverUser = ChatUser(
    name: 'Driver'.tr,
    uid: EqUser.driver.index.toString(),
  );

  void onSendMessage(ChatMessage message) {
    final msg = {
      EqDbColumn.eqMessage.name: message.text,
      EqDbColumn.eqOwnerId.name: Globals().user.id.toString()
    };
    Globals().dbService.submitMessage(msg);
  }

  void onNewMessage(Map<String, dynamic> msg) {
    final int ownerId = msg[EqDbColumn.eqOwnerId.name] as int;
    ChatMessage chatMsg = ChatMessage(
        user: ChatUser(
          name: EqUser.values[ownerId].name,
          firstName: EqUser.values[ownerId].name,
          lastName: EqUser.values[ownerId].name,
          uid: ownerId.toString(),
        ),
        text: msg[EqDbColumn.eqMessage.name]);
    messages.add(chatMsg);
    notifyListeners();
  }

  void onQuickReply(Reply reply) {

  }
}
