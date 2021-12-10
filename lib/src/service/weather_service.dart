import 'package:equitare/src/models/location.dart';
import 'package:flutter/cupertino.dart';
import 'package:weather/weather.dart';
import 'package:weather_icons/weather_icons.dart';

class WeatherService {
  static const String fontFamily = 'WeatherIcons';
  static const String fontPackage = 'weather_icons';
  final WeatherFactory wf = WeatherFactory('9c788130902eff3656a80582bbc7f496',
      language: Language.RUSSIAN);
  Weather? forecast;

  void init(Location location) async {
    if (!location.isEmpty && forecast == null) {
      forecast = await wf.currentWeatherByLocation(location.lat, location.lng);
    }
  }

  String description() {
    if (forecast == null) return '';
    return '${forecast!.temperature!.celsius!.toStringAsFixed(1)} ${forecast!.weatherDescription!}';
  }

  IconData icon() {
    if (forecast == null) return WeatherIcons.day_sunny;
    return IconData(_mapOpenWeatherCode(forecast!.weatherConditionCode!),
        fontFamily: fontFamily, fontPackage: fontPackage);
  }

  static int _mapOpenWeatherCode(int code) {
    switch (code) {
      case 200:
        return 0xf01e;

      case 201:
        return 0xf01e;

      case 202:
        return 0xf01e;

      case 210:
        return 0xf016;

      case 211:
        return 0xf016;

      case 212:
        return 0xf016;

      case 221:
        return 0xf016;

      case 230:
        return 0xf01e;

      case 231:
        return 0xf01e;

      case 232:
        return 0xf01e;

      case 300:
        return 0xf01c;

      case 301:
        return 0xf01c;

      case 302:
        return 0xf019;

      case 310:
        return 0xf017;

      case 311:
        return 0xf019;

      case 312:
        return 0xf019;

      case 313:
        return 0xf01a;

      case 314:
        return 0xf019;

      case 321:
        return 0xf01c;

      case 500:
        return 0xf01c;

      case 501:
        return 0xf019;

      case 502:
        return 0xf019;

      case 503:
        return 0xf019;

      case 504:
        return 0xf019;

      case 511:
        return 0xf017;

      case 520:
        return 0xf01a;

      case 521:
        return 0xf01a;

      case 522:
        return 0xf01a;

      case 531:
        return 0xf01d;

      case 600:
        return 0xf01b;

      case 601:
        return 0xf01b;

      case 602:
        return 0xf0b5;

      case 611:
        return 0xf017;

      case 612:
        return 0xf017;

      case 615:
        return 0xf017;

      case 616:
        return 0xf017;

      case 620:
        return 0xf017;

      case 621:
        return 0xf01b;

      case 622:
        return 0xf01b;

      case 701:
        return 0xf014;

      case 711:
        return 0xf062;

      case 721:
        return 0xf0b6;

      case 731:
        return 0xf063;

      case 741:
        return 0xf014;

      case 761:
        return 0xf063;

      case 762:
        return 0xf063;

      case 771:
        return 0xf011;

      case 781:
        return 0xf056;

      case 800:
        return 0xf00d;

      case 801:
        return 0xf041;

      case 802:
        return 0xf041;

      case 803:
        return 0xf013;

      case 804:
        return 0xf013;

      case 900:
        return 0xf056;

      case 901:
        return 0xf01d;

      case 902:
        return 0xf073;

      case 903:
        return 0xf076;

      case 904:
        return 0xf072;

      case 905:
        return 0xf021;

      case 906:
        return 0xf015;

      case 957:
        return 0xf050;
    }
    return 0xf00d;
  }
}
