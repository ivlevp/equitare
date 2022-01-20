import 'package:badges/badges.dart';
import 'package:equitare/src/bloc/application_bloc.dart';
import 'package:equitare/src/bloc/search_bloc.dart';
import 'package:equitare/src/models/user.dart';
import 'package:equitare/src/service/globals.dart';
import 'package:equitare/src/ui/eq_chat.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:weather_icons/weather_icons.dart';

class Sidebar extends StatelessWidget {
  const Sidebar({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) => Consumer2<ApplicationBloc, SearchBloc>(
      builder: (_, appBloc, searchBloc, __) => DefaultTabController(
            length: 2,
            child: Column(children: [
              Expanded(
                  child: TabBarView(children: [
                Column(children: [
                  const SizedBox(height: 20),
                  BoxedIcon(appBloc.weather.icon(), size: 30),
                  const SizedBox(height: 10),
                  Text(appBloc.weather.description()),
                  const SizedBox(height: 10),
                  const Divider(),
                  Column(
                    children: [
                      for (var service in SearchServices.values)
                        RadioListTile<SearchServices>(
                          title: Text(service.name),
                          value: service,
                          groupValue: searchBloc.searchService,
                          onChanged: searchBloc.onSetSearchService,
                          visualDensity: const VisualDensity(
                              vertical: VisualDensity.minimumDensity),
                          controlAffinity: ListTileControlAffinity.trailing,
                        ),
                    ],
                  ),
                  const Divider(),
                  Container(
                      padding: const EdgeInsets.only(right: 10),
                      child: Column(children: [
                        for (var user in EqUser.values)
                          Row(children: [
                            Expanded(
                                child: RadioListTile<EqUser>(
                              title: Text(user.name),
                              visualDensity: const VisualDensity(
                                  vertical: VisualDensity.minimumDensity),
                              value: user,
                              groupValue: EqUser.values[Globals().user.id],
                              onChanged: appBloc.onSetUser,
                            )),
                            SizedBox(
                                width: 50,
                                child: TextButton(
                                    onPressed: () =>
                                        appBloc.onResetUserData(user.index),
                                    child: const Icon(Icons.delete,
                                        color: Colors.red)))
                          ])
                      ])),
                ]),
                EqChat()
              ])),
              SizedBox(
                  child: TabBar(
                      unselectedLabelColor: Colors.grey,
                      labelColor: Colors.blue,
                      tabs: [
                        const Tab(icon: Icon(Icons.settings_outlined)),
                        Tab(
                          icon: Badge(
                              shape: BadgeShape.circle,
                              position: BadgePosition.topEnd(),
                              borderRadius: BorderRadius.circular(100),
                              child: const Icon(Icons.message_outlined),
                              badgeContent: Container(
                                height: 5,
                                width: 5,
                                decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Colors.white),
                              )),
                        )
                      ])),
            ]),
          ));
}
