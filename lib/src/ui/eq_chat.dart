import 'package:dash_chat_2/dash_chat_2.dart';
import 'package:equitare/src/bloc/chat_bloc.dart';
import 'package:equitare/src/service/globals.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class EqChat extends StatelessWidget {
  const EqChat({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) => Consumer<ChatBloc>(
      builder: (_, chatBloc, __) => Scaffold(
              body: DashChat(
            onSend: chatBloc.onSendMessage,
            currentUser: ChatBloc.currentUser,
            messages: chatBloc.messages.isNotEmpty
                ? chatBloc.messages
                : chatBloc.emptyMessages,
            messageOptions: ChatBloc.messageOptions,
            quickReplyOptions:
                QuickReplyOptions(onTapQuickReply: chatBloc.quickReply),
            readOnly: Globals().userRide == null || chatBloc.needReply,
          )));
}
