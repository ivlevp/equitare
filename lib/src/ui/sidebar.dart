import 'package:badges/badges.dart' as badges;
import 'package:equitare/src/bloc/application_bloc.dart';
import 'package:equitare/src/bloc/search_bloc.dart';
import 'package:equitare/src/models/user.dart';
import 'package:equitare/src/service/globals.dart';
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
                  Expanded(
                      child: ListView.builder(
                          itemBuilder: (context, index) => Row(children: [
                                Expanded(
                                    child: RadioListTile<EqUser>(
                                  title: Text(Globals().getUser(index + 1).name),
                                  visualDensity: const VisualDensity(
                                      vertical: VisualDensity.minimumDensity),
                                  value: EqUser.values[index + 1],
                                  groupValue: EqUser.values[Globals().user.id],
                                  onChanged: appBloc.onSetUser,
                                )),
                                SizedBox(
                                    width: 50,
                                    child: TextButton(
                                        onPressed: () =>
                                            appBloc.onResetUserData(index + 1),
                                        child: const Icon(Icons.delete,
                                            color: Colors.red)))
                              ]),
                          itemCount: EqUser.values.length - 1)),
                ]),
                const Text('test')
              ])),
              SizedBox(
                  child: TabBar(
                      unselectedLabelColor: Colors.grey,
                      labelColor: Colors.blue,
                      tabs: [
                    const Tab(icon: Icon(Icons.settings_outlined)),
                    Tab(
                      icon: badges.Badge(
                        //XXX05shape: BadgeShape.circle,
                          position: badges.BadgePosition.topEnd(),
                          //XXX05borderRadius: BorderRadius.circular(100),
                          child: const Icon(Icons.message_outlined),
                          badgeContent: Container(
                            height: 5,
                            width: 5,
                            decoration: const BoxDecoration(
                                shape: BoxShape.circle, color: Colors.white),
                          )),
                    )
                  ])),
            ]),
          ));
}
