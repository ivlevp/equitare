import 'dart:async';
import 'dart:developer' as developer;

import 'package:dash_chat_2/dash_chat_2.dart';
import 'package:equitare/src/models/message.dart';
import 'package:equitare/src/models/user.dart';
import 'package:equitare/src/models/user_ride.dart';
import 'package:equitare/src/service/globals.dart';
import 'package:flutter/material.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';

enum NotificationType { message, system, loadMessages, invite, clear }
enum CustomProperty {
  message,
  invite,
  inviteCallback,
  style,
  normal,
  system,
  disabled,
  blue,
  green
}

class EqChatNotification {
  EqChatNotification(this.messageType, this.message,
      {this.ownerId = 0, this.ride, this.acceptInvitation});

  final NotificationType messageType;
  final int ownerId;
  final String message;
  final UserRide? ride;
  final void Function(EqChatNotification)? acceptInvitation;
}

extension EqQuickReply on QuickReply {
  dynamic getProperty(CustomProperty property) => customProperties?[property.name];
  void setProperty(CustomProperty property, dynamic value) => customProperties![property.name] = value;
}

extension EqChatMessage on ChatMessage {
  dynamic getProperty(CustomProperty property) => customProperties?[property.name];
  void setProperty(CustomProperty property, dynamic value) => customProperties![property.name] = value;
}

class ChatBloc extends ChangeNotifier {
  ChatBloc(this._chatNotificationStream) {
    _chatNotificationStream.stream.listen(_onChatNotification);
  }

  final StreamController<EqChatNotification> _chatNotificationStream;
  final messages = <ChatMessage>[];
  final emptyMessages = <ChatMessage>[
    ChatMessage(
        createdAt: DateTime.now(),
        user: _systemUser,
        text: 'No rides has been scheduled.'.tr)
  ];
  String get _logSource => runtimeType.toString();
  int unreadMessages = 0;
  bool needReply = false;

  void markAllRead() {
    unreadMessages = 0;
  }

  static ChatUser get currentUser => ChatUser(
        firstName: Globals().user.name,
        id: Globals().user.id.toString(),
      );

  static final ChatUser _systemUser = ChatUser(
    firstName: 'System'.tr,
    id: EqUser.system.index.toString(),
  );

  static Future<ChatUser> _buildUser(int userId) async {
    if (userId == EqUser.system.index) return _systemUser;
    User user = await Globals().getUser(userId);
    return ChatUser(
      firstName: user.name,
      id: user.id.toString(),
    );
  }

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
      EqDbColumn.eqOppId.name: 0,
      EqDbColumn.eqDate.name: DateTime.now().millisecondsSinceEpoch,
      EqDbColumn.eqRideId.name: Globals().userRide!.id
    };
    Globals().dbService.submitMessage(msg);
  }

  void quickReply(QuickReply r) {
    needReply = false;
    if (r.getProperty(CustomProperty.invite) == null) return;

    final ChatMessage chatMsg = ChatMessage(
        createdAt: DateTime.now(),
        user: _systemUser,
        customProperties: {},
        text: r.getProperty(CustomProperty.invite) == true
            ? 'Приглашение отправлено.'
            : 'Отказано.');
    messages.insert(0, chatMsg);

    ChatMessage m = r.getProperty(CustomProperty.message);
    if (r.getProperty(CustomProperty.invite)) {
      var callback = r.getProperty(CustomProperty.inviteCallback)
          as EqChatNotification;
      callback.acceptInvitation!(callback);
      m.setProperty(CustomProperty.style, CustomProperty.green);
      chatMsg.setProperty(CustomProperty.style, CustomProperty.green);
    } else {
      m.setProperty(CustomProperty.style, CustomProperty.disabled);
      chatMsg.setProperty(CustomProperty.style, CustomProperty.disabled);
    }
    notifyListeners();
  }

  static Widget _messageTextBuilder(ChatMessage message,
      ChatMessage? previousMessage, ChatMessage? nextMessage) {
    if (message.user.id != _systemUser.id) {
      return DefaultMessageText(
        message: message,
        isOwnMessage: message.user.id == currentUser.id,
        messageOptions: messageOptions,
      );
    }
    return SystemMessageText(message);
  }

  void _onCompatibleRide(EqChatNotification notification) {
    if (notification.ride == null) {
      developer.log('_onCompatibleRide',
          name: _logSource, error: 'Ride is null');
      return;
    }

    List<QuickReply> replies = [
      QuickReply(title: 'Invite'.tr, customProperties: {
        CustomProperty.invite.name: true,
        CustomProperty.inviteCallback.name: notification
      }),
      QuickReply(title: 'Reject'.tr, customProperties: {
        CustomProperty.invite.name: false,
        CustomProperty.inviteCallback.name: notification
      }),
    ];

    needReply = true;
    final ChatMessage chatMsg = ChatMessage(
        createdAt: DateTime.now(),
        quickReplies: replies,
        user: _systemUser,
        mentions: [ currentUser ],
        customProperties: {
          CustomProperty.style.name: CustomProperty.blue
        },
        text: notification.message);
    for (var r in replies) {
      r.setProperty(CustomProperty.message, chatMsg);
    }
    messages.insert(0, chatMsg);
    unreadMessages++;
    notifyListeners();
  }

  void _onLoadChat(EqChatNotification notification) async {
    if (notification.ride == null) {
      developer.log('_onLoadChat', name: _logSource, error: 'Ride is null');
      return;
    }

    final ChatMessage chatMsg = ChatMessage(
        createdAt: DateTime.now(),
        user: _systemUser,
        text: notification.message);
    messages.clear();
    messages.insert(0, chatMsg);
    unreadMessages++;

    List<Message> m =
        await Globals().dbService.getMessages(notification.ride!.id);

    for (var message in m) {
      final ChatMessage chatMsg = ChatMessage(
          createdAt: DateTime.fromMillisecondsSinceEpoch(message.date),
          user: await _buildUser(message.ownerId),
          text: message.message);
      messages.insert(0, chatMsg);
      unreadMessages++;
    }
    notifyListeners();
  }

  void _onChatNotification(EqChatNotification notification) async {
    if (notification.messageType == NotificationType.invite) {
      return _onCompatibleRide(notification);
    }
    if (notification.messageType == NotificationType.loadMessages) {
      return _onLoadChat(notification);
    }
    if (notification.messageType == NotificationType.clear) {
      messages.clear();
      needReply = false;
      unreadMessages = 0;
      notifyListeners();
      return;
    }

    final ChatMessage chatMsg = ChatMessage(
        createdAt: DateTime.now(),
        user: await _buildUser(notification.ownerId),
        text: notification.message);
    messages.insert(0, chatMsg);
    unreadMessages++;
    notifyListeners();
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
        Text(message.text,
            textAlign: TextAlign.center, style: _buildTextStyle(message))
      ]);

  static TextStyle _buildTextStyle(ChatMessage message) {
    const defaultStyle = TextStyle(color: Colors.red);
    if (message.customProperties?.isEmpty ?? true) return defaultStyle;
    CustomProperty style = message.getProperty(CustomProperty.style);
    switch (style) {
      case CustomProperty.disabled:
        return const TextStyle(color: Colors.grey);
      case CustomProperty.green:
        return const TextStyle(color: Colors.green);
      case CustomProperty.blue:
        return const TextStyle(color: Colors.blue);
      default:
        return defaultStyle;
    }
  }
}
