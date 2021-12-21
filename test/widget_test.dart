import 'dart:convert' as convert;

import 'package:dart_geohash/dart_geohash.dart';
import 'package:equitare/src/models/location.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_maps_cluster_manager/google_maps_cluster_manager.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

void main() {
  group('GeoHash', () {
    testWidgets('Test GeoHasher', (WidgetTester tester) async {
      /*
      [ClusterManagerService] Place LatLng(55.878272619047955, 37.48076783493161) ucftuukdt0ypu184bh81
      [ClusterManagerService] Place 3 ucftuukdt0ypu184bh81
      [ClusterManagerService] Place LatLng(55.89903364720287, 37.58647268638015) ucfwp21ekr1khj0024bj
      [ClusterManagerService] Place 1 ucfwp21ekr1khj0024bj
      [ClusterManagerService] Place LatLng(55.864272678211655, 37.60506575927138) ucftz9z0vx1quhb10p85
      [ClusterManagerService] Place 0 ucftz9z0vx1quhb10p85
      */
      var geoHasher = GeoHasher();
      LatLng hovrino = const LatLng(55.878272619047955, 37.48076783493161);
      tester.printToConsole('hovrino ${Geohash.encode(hovrino)}');
      LatLng altuf = const LatLng(55.89903364720287, 37.58647268638015);
      tester.printToConsole('altuf ${Geohash.encode(altuf)}');
      LatLng otradnoe = const LatLng(55.864272678211655, 37.60506575927138);
      tester.printToConsole('otradnoe ${Geohash.encode(otradnoe)}');

      tester.printToConsole('altuf ${geoHasher.encode(altuf.longitude, altuf.latitude)}');
      tester.printToConsole('hovrino ${geoHasher.encode(hovrino.longitude, hovrino.latitude)}');
      var neigbOtradnoe = geoHasher.neighbors(Geohash.encode(otradnoe));
      tester.printToConsole('neigbOtradnoe $neigbOtradnoe');
    });
  });

  testWidgets('Test Location', (WidgetTester tester) async {
  {
      var e = Geohash.encode(const LatLng(55.901821, 37.556155));
      var d = Geohash.decode(e);
      tester.printToConsole(e.toString());
      tester.printToConsole(d.toString());
      e = Geohash.encode(const LatLng(55.901822, 37.556156));
      d = Geohash.decode(e);
      tester.printToConsole(e.toString());
      tester.printToConsole(d.toString());
    }
    {
      Location l = Location.empty();
      var j = l.toJson();
      var jsonEnc = convert.jsonEncode(j);
      tester.printToConsole(jsonEnc.toString());
      var jsonDec = convert.jsonDecode(jsonEnc);
      Location lj = Location.fromJson(jsonDec);
      tester.printToConsole(lj.toString());
    }
    {
      Location l = Location(lat: 10, lng: 0);
      var j = l.toJson();
      var jsonEnc = convert.jsonEncode(j);
      tester.printToConsole(jsonEnc.toString());
      var jsonDec = convert.jsonDecode(jsonEnc);
      Location lj = Location.fromJson(jsonDec);
      tester.printToConsole(lj.toString());
    }
  });
}
