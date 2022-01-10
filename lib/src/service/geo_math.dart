import 'dart:math' as math;

import 'package:bezier/bezier.dart';
import 'package:dart_geohash/dart_geohash.dart';
import 'package:equitare/src/models/location.dart';
import 'package:equitare/src/models/viewport.dart';
import 'package:google_maps_cluster_manager/google_maps_cluster_manager.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:vector_math/vector_math.dart' as vector;

abstract class GeoMath {
  static const equatorRadius = 6378137.0;
  static double _degToRadian(double deg) => deg * (math.pi / 180.0);
  static double _radianToDeg(double rad) => rad * (180.0 / math.pi);

  static int hashLengthFromMeters(double m) {
    if (m < 600) return 7;
    if (m < 4500) return 6;
    if (m < 19000) return 5;
    if (m < 60000) return 4;
    return 3;
  }

  static LatLngBounds boundsFromGeoHash(String geohash) {
    final e = Geohash.getExtents(geohash);
    return LatLngBounds(
        southwest: LatLng(e.left, e.top), northeast: LatLng(e.right, e.bottom));
  }

  static String geohash(LatLng p, {int precision = 9}) =>
      Geohash.encode(p, codeLength: precision);
  static LatLng fromGeohash(String geohash) => Geohash.decode(geohash);
  static Map<String, String> geoNeighbors(String geohash) =>
      GeoHasher().neighbors(geohash);

  static LatLng _deviationCenter(LatLng p1, LatLng p2) {
    final xs = (p1.longitude + p2.longitude) / 2.0;
    final ys = (p1.latitude + p2.latitude) / 2.0;
    final x0 = p1.longitude;
    final y0 = p1.latitude;
    final phi = -(10 + math.Random().nextInt(25)) * math.pi / 180;
    final cosPhi = math.cos(phi);
    final sinPhi = math.sin(phi);

    final xs_ = (xs - x0) * cosPhi - (ys - y0) * sinPhi + x0;
    final ys_ = (xs - x0) * sinPhi + (ys - y0) * cosPhi + y0;

    return LatLng(ys_, xs_);
  }

  static List<String> buildTargetBounds(LatLng center, double radius) {
    final precision = GeoMath.hashLengthFromMeters(radius * 2.0);
    final targetBounds = GeoMath.bounds(center, radius);
    String nw = GeoMath.geohash(LatLng(
        targetBounds.northeast.latitude, targetBounds.southwest.longitude));
    String eastOrig = nw.substring(0, precision);
    List<String> result = [];
    for (var y = 0; y < 7; ++y) {
      GeoHash geohash = GeoHash(eastOrig);
      String east = eastOrig;
      var box = GeoMath.boundsFromGeoHash(east);
      if (box.northeast.latitude <= targetBounds.southwest.latitude) break;
      for (var x = 0; x < 7; ++x) {
        result.add(east);
        if (box.northeast.longitude >= targetBounds.northeast.longitude) break;
        var e = geohash.neighbor(Direction.EAST);
        if (e == null) break;
        east = e;
        geohash = GeoHash(east);
        box = GeoMath.boundsFromGeoHash(east);
      }
      var s = GeoHash(eastOrig).neighbor(Direction.SOUTH);
      if (s == null) return result;
      eastOrig = s;
    }
    return result;
  }

  static List<LatLng> buildQuadraticBezier(LatLng start, LatLng end) {
    final center = _deviationCenter(start, end);
    final quadraticCurve = QuadraticBezier([
      vector.Vector2(start.latitude, start.longitude),
      vector.Vector2(center.latitude, center.longitude),
      vector.Vector2(end.latitude, end.longitude)
    ]);

    List<LatLng> points = List.generate(10, (index) {
      final p = quadraticCurve.pointAt(index / 9);
      return LatLng(p.x, p.y);
    });

    return points;
  }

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
    final h = _degToRadian(bearing.toDouble());
    final latitudeInRad = _degToRadian(from.latitude);
    final a = distanceInMeter / equatorRadius;

    final lat2 = math.asin(math.sin(latitudeInRad) * math.cos(a) +
        math.cos(latitudeInRad) * math.sin(a) * math.cos(h));

    final lng2 = _degToRadian(from.longitude) +
        math.atan2(math.sin(h) * math.sin(a) * math.cos(latitudeInRad),
            math.cos(a) - math.sin(latitudeInRad) * math.sin(lat2));

    return LatLng(_radianToDeg(lat2), _radianToDeg(lng2));
  }

  static double viewportWidth(Viewport vp) => math.min(
      distance(vp.northeast.lat, vp.northeast.lng, vp.southwest.lat,
          vp.northeast.lng),
      distance(vp.northeast.lat, vp.northeast.lng, vp.northeast.lat,
          vp.southwest.lng));

  static double distance(double p1Latitude, double p1Longitude,
      double p2Latitude, double p2Longitude) {
    final p2latitudeInRad = _degToRadian(p2Latitude);
    final p2longitudeInRad = _degToRadian(p2Longitude);
    final p1latitudeInRad = _degToRadian(p1Latitude);
    final p1longitudeInRad = _degToRadian(p1Longitude);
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
