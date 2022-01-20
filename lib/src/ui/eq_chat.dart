import 'package:dash_chat/dash_chat.dart';
import 'package:equitare/src/bloc/chat_bloc.dart';
import 'package:flutter/material.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';
import 'package:provider/provider.dart';

class EqChat extends StatelessWidget {
  EqChat({Key? key}) : super(key: key);

  final GlobalKey<DashChatState> _chatViewKey = GlobalKey<DashChatState>();

  @override
  Widget build(BuildContext context) => Consumer<ChatBloc>(
      builder: (_, chatBloc, __) => Scaffold(
          body: DashChat(
              key: _chatViewKey,
              inputDecoration:
                  InputDecoration.collapsed(hintText: 'Type a message'.tr),
              onSend: chatBloc.onSendMessage,
              user: chatBloc.user,
              messages: chatBloc.messages,
              onQuickReply: chatBloc.onQuickReply)));
}
