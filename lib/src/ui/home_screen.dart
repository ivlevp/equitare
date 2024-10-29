import 'package:badges/badges.dart' as badges;
import 'package:equitare/src/bloc/application_bloc.dart';
import 'package:equitare/src/bloc/chat_bloc.dart';
import 'package:equitare/src/service/globals.dart';
import 'package:equitare/src/ui/eq_chat.dart';
import 'package:equitare/src/ui/map.dart';
import 'package:equitare/src/ui/search_bar.dart';
import 'package:equitare/src/ui/sidebar.dart';
import 'package:flutter/material.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';
import 'package:provider/provider.dart';
import 'package:volume_watcher/volume_watcher.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({Key? key}) : super(key: key);

  void _changeBottomTab(int index, ApplicationBloc appBloc, ChatBloc chatBloc) {
    if (appBloc.bottomNavIndex == index) return;
    if (index == 1 || appBloc.bottomNavIndex == 1) {
      chatBloc.markAllRead();
    }
    appBloc.setBottomIndex(index);
  }

  @override
  Widget build(BuildContext context) => Consumer2<ApplicationBloc, ChatBloc>(
      builder: (_, appBloc, chatBloc, __) => WillPopScope(
          onWillPop: () => _onBackPressed(appBloc, chatBloc),
          child: Scaffold(
            body: IndexedStack(
                index: appBloc.bottomNavIndex,
                children: [_firstPage(appBloc), const EqChat()]),
            bottomNavigationBar: BottomNavigationBar(
                currentIndex: appBloc.bottomNavIndex,
                onTap: (index) => _changeBottomTab(index, appBloc, chatBloc),
                items: [
                  BottomNavigationBarItem(
                    icon: const Icon(Icons.map_outlined),
                    label: 'Map'.tr,
                  ),
                  BottomNavigationBarItem(
                    icon: chatBloc.hasUnreadMessages &&
                            appBloc.bottomNavIndex != 1
                        ? badges.Badge(
                            badgeContent: Text(chatBloc.unreadMessagesCount),
                            position: badges.BadgePosition.topEnd(),
                            //XXX05badgeColor: Colors.green,
                            child: const Icon(Icons.message_outlined),
                          )
                        : const Icon(Icons.message_outlined),
                    label: 'Chat'.tr,
                  ),
                ]),
          )));

  Widget _firstPage(ApplicationBloc appBloc) => Scaffold(
      resizeToAvoidBottomInset: true,
      drawer: const Drawer(child: Sidebar()),
      body: (appBloc.currentLocationValue == null)
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : Stack(
              fit: StackFit.expand,
              children: [
                const Map(),
                SearchBar(onGoHome: appBloc.goHome),
                VolumeWatcher(onVolumeChangeListener: appBloc.onVolumeChanged),
              ],
            ),
      floatingActionButton:
          Column(mainAxisAlignment: MainAxisAlignment.end, children: [
        if (appBloc.showOthersButton)
          FloatingActionButton(
            backgroundColor: Colors.grey,
            child: getShowOthersButtonIcon(appBloc.othersRidesAction),
            onPressed: appBloc.onShowOthersRides,
            heroTag: null,
          ),
        if (appBloc.showAddRideButton)
          FloatingActionButton(
            child: const Icon(Icons.check_outlined),
            onPressed: appBloc.onAddRide,
            heroTag: null,
          ),
        if (appBloc.showDeleteRideButton)
          const SizedBox(
            height: 10,
          ),
        if (appBloc.showDeleteRideButton)
          FloatingActionButton(
            child: const Icon(Icons.delete),
            onPressed: appBloc.onDeleteRide,
            heroTag: null,
          ),
//              Text(appBloc.debugData),
      ]),
      floatingActionButtonLocation: FloatingActionButtonLocation.startFloat);

  Future<bool> _onBackPressed(ApplicationBloc appBloc, ChatBloc chatBloc) {
    _changeBottomTab(appBloc.bottomNavIndex == 0 ? 1 : 0, appBloc, chatBloc);
    return Future.value(false);
  }

  static Icon getShowOthersButtonIcon(OthersRidesAction action) {
    if (action == OthersRidesAction.clear) return const Icon(Icons.clear);
    return Icon(Globals().user.isPassenger ? Icons.directions_car : Icons.hail);
  }
}
