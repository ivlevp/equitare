import 'dart:math' as math;
import 'dart:math';

import 'package:equitare/src/models/location.dart';
import 'package:equitare/src/models/viewport.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class GeoMath {
  static const equatorRadius = 6378137.0;
  static double degToRadian(double deg) => deg * (math.pi / 180.0);
  static double radianToDeg(double rad) => rad * (180.0 / math.pi);

  static LatLng latLng(Location l) => LatLng(l.lat, l.lng);
  static Location location(LatLng l) =>
      Location(lat: l.latitude, lng: l.longitude);

  static LatLngBounds boundsFromLatLngList(List<LatLng> list) {
    assert(list.isNotEmpty);
    double? x0, x1, y0, y1;
    for (LatLng latLng in list) {
      if (x0 == null) {
        x0 = x1 = latLng.latitude;
        y0 = y1 = latLng.longitude;
      } else {
        if (latLng.latitude > x1!) x1 = latLng.latitude;
        if (latLng.latitude < x0) x0 = latLng.latitude;
        if (latLng.longitude > y1!) y1 = latLng.longitude;
        if (latLng.longitude < y0!) y0 = latLng.longitude;
      }
    }
    return LatLngBounds(
        northeast: LatLng(x1!, y1!), southwest: LatLng(x0!, y0!));
  }

  static LatLngBounds bounds(LatLng point, double meters) {
    final southwest = LatLng(offset(point, meters, 180.0).latitude,
        offset(point, meters, 270.0).longitude);
    final northeast = LatLng(offset(point, meters, 0.0).latitude,
        offset(point, meters, 90.0).longitude);

    return LatLngBounds(southwest: southwest, northeast: northeast);
  }

  static Viewport viewport(Location point, double meters) {
    final b = bounds(latLng(point), meters);

    return Viewport(
        northeast: location(b.northeast), southwest: location(b.southwest));
  }

  static LatLng offset(LatLng from, double distanceInMeter, double bearing) {
    final h = degToRadian(bearing.toDouble());
    final latitudeInRad = degToRadian(from.latitude);
    final a = distanceInMeter / equatorRadius;

    final lat2 = math.asin(math.sin(latitudeInRad) * math.cos(a) +
        math.cos(latitudeInRad) * math.sin(a) * math.cos(h));

    final lng2 = degToRadian(from.longitude) +
        math.atan2(math.sin(h) * math.sin(a) * math.cos(latitudeInRad),
            math.cos(a) - math.sin(latitudeInRad) * math.sin(lat2));

    return LatLng(radianToDeg(lat2), radianToDeg(lng2));
  }

  static double viewportWidth(Viewport vp) => min(
      distance(vp.northeast.lat, vp.northeast.lng, vp.southwest.lat,
          vp.northeast.lng),
      distance(vp.northeast.lat, vp.northeast.lng, vp.northeast.lat,
          vp.southwest.lng));

  static double distance(double p1Latitude, double p1Longitude,
      double p2Latitude, double p2Longitude) {
    final p2latitudeInRad = degToRadian(p2Latitude);
    final p2longitudeInRad = degToRadian(p2Longitude);
    final p1latitudeInRad = degToRadian(p1Latitude);
    final p1longitudeInRad = degToRadian(p1Longitude);
    final sinDLat = math.sin((p2latitudeInRad - p1latitudeInRad) / 2.0);
    final sinDLng = math.sin((p2longitudeInRad - p1longitudeInRad) / 2.0);

    final a = sinDLat * sinDLat +
        sinDLng *
            sinDLng *
            math.cos(p1latitudeInRad) *
            math.cos(p2latitudeInRad);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));

    return equatorRadius * c;
  }

  static double distanceLatLng(LatLng p1, LatLng p2) =>
      distance(p1.latitude, p1.longitude, p2.latitude, p2.longitude);
  static double distanceLocation(Location p1, Location p2) =>
      distance(p1.lat, p1.lng, p2.lat, p2.lng);
}
