import 'dart:developer' as developer;

import 'package:equitare/src/models/location.dart';
import 'package:flutter/cupertino.dart';
import 'package:weather/weather.dart';
// ignore: implementation_imports
import 'package:weather_icons/src/util/wi_data.dart';
import 'package:weather_icons/weather_icons.dart';

class WeatherService {
  final WeatherFactory wf = WeatherFactory('9c788130902eff3656a80582bbc7f496',
      language: Language.RUSSIAN);
  Weather? _forecast;
  DateTime _lastCheck = DateTime.now().subtract(const Duration(days: 1));

  void init(Location location) async {
    if (DateTime.now().difference(_lastCheck) < const Duration(minutes: 10)) return;
    _lastCheck = DateTime.now();

    if (!location.isEmpty && _forecast == null) {
      try {
        _forecast =
            await wf.currentWeatherByLocation(location.lat, location.lng);
      } on Exception catch (e) {
        developer.log('Failed to get weather data',
            name: runtimeType.toString(), error: e);
      }
    }
  }

  String description() {
    if (_forecast == null) return '';
    return '${_forecast!.temperature!.celsius!.toStringAsFixed(1)} ${_forecast!.weatherDescription!}';
  }

  IconData icon() {
    if (_forecast == null) return WeatherIcons.day_sunny;
    final day = DateTime.now().isAfter(_forecast!.sunrise!) &&
        DateTime.now().isBefore(_forecast!.sunset!);
    developer.log(_forecast!.toString(), name: runtimeType.toString());

    return day
        ? _mapOpenWeatherCodeDay(_forecast!.weatherConditionCode!)
        : _mapOpenWeatherCodeNight(_forecast!.weatherConditionCode!);
  }

  static IconData _mapOpenWeatherCodeDay(int code) {
    switch (code) {
      case 200:
        return const WIData(0xf010);
      case 201:
        return const WIData(0xf010);
      case 202:
        return const WIData(0xf010);
      case 210:
        return const WIData(0xf005);
      case 211:
        return const WIData(0xf005);
      case 212:
        return const WIData(0xf005);
      case 221:
        return const WIData(0xf005);
      case 230:
        return const WIData(0xf010);
      case 231:
        return const WIData(0xf010);
      case 232:
        return const WIData(0xf010);
      case 300:
        return const WIData(0xf00b);
      case 301:
        return const WIData(0xf00b);
      case 302:
        return const WIData(0xf008);
      case 310:
        return const WIData(0xf008);
      case 311:
        return const WIData(0xf008);
      case 312:
        return const WIData(0xf008);
      case 313:
        return const WIData(0xf008);
      case 314:
        return const WIData(0xf008);
      case 321:
        return const WIData(0xf00b);
      case 500:
        return const WIData(0xf00b);
      case 501:
        return const WIData(0xf008);
      case 502:
        return const WIData(0xf008);
      case 503:
        return const WIData(0xf008);
      case 504:
        return const WIData(0xf008);
      case 511:
        return const WIData(0xf006);
      case 520:
        return const WIData(0xf009);
      case 521:
        return const WIData(0xf009);
      case 522:
        return const WIData(0xf009);
      case 531:
        return const WIData(0xf00e);
      case 600:
        return const WIData(0xf00a);
      case 601:
        return const WIData(0xf0b2);
      case 602:
        return const WIData(0xf00a);
      case 611:
        return const WIData(0xf006);
      case 612:
        return const WIData(0xf006);
      case 615:
        return const WIData(0xf006);
      case 616:
        return const WIData(0xf006);
      case 620:
        return const WIData(0xf006);
      case 621:
        return const WIData(0xf00a);
      case 622:
        return const WIData(0xf00a);
      case 701:
        return const WIData(0xf003);
      case 711:
        return const WIData(0xf062);
      case 721:
        return const WIData(0xf0b6);
      case 731:
        return const WIData(0xf063);
      case 741:
        return const WIData(0xf003);
      case 761:
        return const WIData(0xf063);
      case 762:
        return const WIData(0xf063);
      case 781:
        return const WIData(0xf056);
      case 800:
        return const WIData(0xf00d);
      case 801:
        return const WIData(0xf002);
      case 802:
        return const WIData(0xf002);
      case 803:
        return const WIData(0xf013);
      case 804:
        return const WIData(0xf013);
      case 900:
        return const WIData(0xf056);
      case 902:
        return const WIData(0xf073);
      case 903:
        return const WIData(0xf076);
      case 904:
        return const WIData(0xf072);
      case 906:
        return const WIData(0xf004);
      case 957:
        return const WIData(0xf050);
    }
    return const WIData(0xf00d);
  }

  static IconData _mapOpenWeatherCodeNight(int code) {
    switch (code) {
      case 200:
        return const WIData(0xf02d);
      case 201:
        return const WIData(0xf02d);
      case 202:
        return const WIData(0xf02d);
      case 210:
        return const WIData(0xf025);
      case 211:
        return const WIData(0xf025);
      case 212:
        return const WIData(0xf025);
      case 221:
        return const WIData(0xf025);
      case 230:
        return const WIData(0xf02d);
      case 231:
        return const WIData(0xf02d);
      case 232:
        return const WIData(0xf02d);
      case 300:
        return const WIData(0xf02b);
      case 301:
        return const WIData(0xf02b);
      case 302:
        return const WIData(0xf028);
      case 310:
        return const WIData(0xf028);
      case 311:
        return const WIData(0xf028);
      case 312:
        return const WIData(0xf028);
      case 313:
        return const WIData(0xf028);
      case 314:
        return const WIData(0xf028);
      case 321:
        return const WIData(0xf02b);
      case 500:
        return const WIData(0xf02b);
      case 501:
        return const WIData(0xf028);
      case 502:
        return const WIData(0xf028);
      case 503:
        return const WIData(0xf028);
      case 504:
        return const WIData(0xf028);
      case 511:
        return const WIData(0xf026);
      case 520:
        return const WIData(0xf029);
      case 521:
        return const WIData(0xf029);
      case 522:
        return const WIData(0xf029);
      case 531:
        return const WIData(0xf02c);
      case 600:
        return const WIData(0xf02a);
      case 601:
        return const WIData(0xf0b4);
      case 602:
        return const WIData(0xf02a);
      case 611:
        return const WIData(0xf026);
      case 612:
        return const WIData(0xf026);
      case 615:
        return const WIData(0xf026);
      case 616:
        return const WIData(0xf026);
      case 620:
        return const WIData(0xf026);
      case 621:
        return const WIData(0xf02a);
      case 622:
        return const WIData(0xf02a);
      case 701:
        return const WIData(0xf04a);
      case 711:
        return const WIData(0xf062);
      case 721:
        return const WIData(0xf0b6);
      case 731:
        return const WIData(0xf063);
      case 741:
        return const WIData(0xf04a);
      case 761:
        return const WIData(0xf063);
      case 762:
        return const WIData(0xf063);
      case 781:
        return const WIData(0xf056);
      case 800:
        return const WIData(0xf02e);
      case 801:
        return const WIData(0xf081);
      case 802:
        return const WIData(0xf086);
      case 803:
        return const WIData(0xf013);
      case 804:
        return const WIData(0xf013);
      case 900:
        return const WIData(0xf056);
      case 902:
        return const WIData(0xf073);
      case 903:
        return const WIData(0xf076);
      case 904:
        return const WIData(0xf072);
      case 906:
        return const WIData(0xf024);
      case 957:
        return const WIData(0xf050);
    }
    return const WIData(0xf02e);
  }
}
