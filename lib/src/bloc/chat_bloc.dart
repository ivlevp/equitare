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
  notification,
  completer,
  style,
  normal,
  system,
  disabled,
  blue,
  green
}

class EqChatNotification {
  EqChatNotification(this.messageType,
      {this.ownerId = 0,
      this.rideId = 0,
      this.dbId,
      this.message,
      this.ride,
      this.acceptInvitation,
      this.cancelInvitation});

  final NotificationType messageType;
  final int ownerId;
  final int rideId;
  final int? dbId;
  final String? message;
  final UserRide? ride;
  final void Function(EqChatNotification)? acceptInvitation;
  final void Function(EqChatNotification)? cancelInvitation;
}

extension EqQuickReply on QuickReply {
  dynamic getProperty(CustomProperty property) =>
      customProperties?[property.name];
  void setProperty(CustomProperty property, dynamic value) =>
      customProperties![property.name] = value;
}

extension EqChatMessage on ChatMessage {
  dynamic getProperty(CustomProperty property) =>
      customProperties?[property.name];
  void setProperty(CustomProperty property, dynamic value) =>
      customProperties![property.name] = value;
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
  int _unreadMessages = 0;
  bool needReply = false;

  void markAllRead() {
    _unreadMessages = 0;
  }

  get hasUnreadMessages => _unreadMessages > 0;
  get unreadMessagesCount => _unreadMessages.toString();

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

  static const messageOptions = MessageOptions(
      showOtherUsersAvatar: false,
      showTime: true,
      messageTextBuilder: _messageTextBuilder);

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

  void onSendMessage(ChatMessage message) {
    _submitMessage(message.text, Globals().user.id.toString());
  }

  void quickReply(QuickReply r) {
    needReply = false;
    if (r.getProperty(CustomProperty.invite) == null) return;

    final ChatMessage chatMsg = ChatMessage(
        createdAt: DateTime.now(),
        user: _systemUser,
        customProperties: {},
        text: r.getProperty(CustomProperty.invite) == true
            ? (Globals().user.isDriver ? 'Invite has been sent.'.tr : 'Request has been sent.'.tr)
            : 'Rejected.'.tr);
    messages.insert(0, chatMsg);

    ChatMessage m = r.getProperty(CustomProperty.message);
    var notification =
        r.getProperty(CustomProperty.notification) as EqChatNotification;
    if (r.getProperty(CustomProperty.invite)) {
      notification.acceptInvitation!(notification);
      m.setProperty(CustomProperty.style, CustomProperty.green);
      chatMsg.setProperty(CustomProperty.style, CustomProperty.green);
    } else {
      m.setProperty(CustomProperty.style, CustomProperty.disabled);
      chatMsg.setProperty(CustomProperty.style, CustomProperty.disabled);
      notification.cancelInvitation!(notification);
    }
    notifyListeners();
  }

  void _onCompatibleRide(EqChatNotification notification) async {
    if (notification.ride == null) {
      developer.log('_onCompatibleRide',
          name: _logSource, error: 'Ride is null');
      return;
    }

    needReply = true;
    String ok = Globals().user.isPassenger ? 'Join'.tr : 'Invite'.tr;
    String cancel = 'Reject'.tr;

    List<QuickReply> replies = [
      QuickReply(title: ok, customProperties: {
        CustomProperty.invite.name: true,
        CustomProperty.notification.name: notification
      }),
      QuickReply(title: cancel, customProperties: {
        CustomProperty.invite.name: false,
        CustomProperty.notification.name: notification
      }),
    ];

    final ChatMessage chatMsg = ChatMessage(
        createdAt: DateTime.now(),
        quickReplies: replies,
        user: _systemUser,
        mentions: [currentUser],
        customProperties: {CustomProperty.style.name: CustomProperty.green},
        text: notification.message!);
    for (var r in replies) {
      r.setProperty(CustomProperty.message, chatMsg);
    }
    messages.insert(0, chatMsg);
    _unreadMessages++;
    notifyListeners();
  }

  void _onLoadChat(EqChatNotification notification) async {
    if (notification.ride == null) {
      developer.log('_onLoadChat', name: _logSource, error: 'Ride is null');
      return;
    }

    messages.clear();
    if (notification.message != null) {
      final ChatMessage chatMsg = ChatMessage(
          createdAt: DateTime.now(),
          user: _systemUser,
          text: notification.message!);
      messages.insert(0, chatMsg);
    }

    List<Message> m =
        await Globals().dbService.getMessages(notification.ride!.id);

    for (var message in m) {
      final ChatMessage chatMsg = ChatMessage(
          createdAt: DateTime.fromMillisecondsSinceEpoch(message.date),
          user: await _buildUser(message.ownerId),
          text: message.message);
      messages.insert(0, chatMsg);
    }
    _unreadMessages = messages.length;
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
      _unreadMessages = 0;
      notifyListeners();
      return;
    }

    final ChatMessage chatMsg = ChatMessage(
        createdAt: DateTime.now(),
        user: await _buildUser(notification.ownerId),
        text: notification.message!);
    int index = 0;
    if (messages.isNotEmpty && messages.first.quickReplies != null) {
      index = 1;
    }
    messages.insert(index, chatMsg);
    _unreadMessages++;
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
