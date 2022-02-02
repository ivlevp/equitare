import 'dart:async';

import 'package:catcher/catcher.dart';
import 'package:equitare/src/bloc/chat_bloc.dart';
import 'package:equitare/src/models/location.dart';
import 'package:equitare/src/models/place.dart';
import 'package:equitare/src/service/eq_translations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import 'bloc/application_bloc.dart';
import 'bloc/search_bloc.dart';
import 'ui/home_screen.dart';

class App extends StatelessWidget {
  App({Key? key}) : super(key: key);

  final StreamController<Place> _selectedPlace = StreamController<Place>();
  final StreamController<Location> _currentLocation =
      StreamController<Location>.broadcast();

  final StreamController<EqChatNotification> _chatNotifications =
      StreamController<EqChatNotification>.broadcast();

  final StreamController<int> _currentUser = StreamController<int>.broadcast();

  @override
  Widget build(BuildContext context) => MultiProvider(
          providers: [
            ChangeNotifierProvider(
                create: (_) => ApplicationBloc(_selectedPlace, _currentLocation,
                    _currentUser, _chatNotifications)),
            ChangeNotifierProvider(
                create: (_) =>
                    SearchBloc(_selectedPlace, _currentLocation.stream)),
            ChangeNotifierProvider(create: (_) => ChatBloc(_chatNotifications)),
          ],
          child: GetMaterialApp(
            title: 'Equitare'.tr,
            navigatorKey: Catcher.navigatorKey,
            translations: EqTranslations(),
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
            ],
            locale: Get.deviceLocale,
            fallbackLocale: const Locale('ru', 'RU'),
            supportedLocales: const [
              Locale('en', 'US'),
              Locale('ru', 'RU'),
            ],
            theme: ThemeData(
              primarySwatch: Colors.blue,
            ),
            home: CatcherScreenshot(
                catcher: Catcher.getInstance(), child: const HomeScreen()),
          ));
}
