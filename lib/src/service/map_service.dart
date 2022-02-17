import 'dart:math';
import 'dart:ui';

import 'package:equitare/src/models/map_place.dart';
import 'package:equitare/src/models/user.dart';
import 'package:equitare/src/service/geo_math.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:random_color/random_color.dart';

class MapService {
  void init(int mapId, void Function(Set<Marker>) _updateMarkers) {
    //_clusterManager = ClusterManager<MapPlace>(_places, _updateMarkers,
    //    markerBuilder: _markerBuilder);
    //_clusterManager.setMapId(mapId);
  }

  void setPlaces(List<MapPlace> places) {
    //_clusterManager.setItems(places);
  }

  void onCameraMove(CameraPosition position) {}

  void onCameraIdle() {}

  static const _homeMarker = 'home';
  static const _target = 'target';
  static const _notFound = 'notFound';
  static const maxRadius = 25000.0;
  static const minRadius = 275.0;
  //late ClusterManager _clusterManager;
  //final List<MapPlace> _places = [];
  final Set<Circle> circles = {};
  final Set<Marker> markers = {};
  final Set<Polygon> polygons = {};
  final Set<Polyline> polylines = {};
  final driverBitmapDescriptor = MarkerGenerator(100)
      .createBitmapDescriptorFromIconData(
      Icons.directions_car, Colors.white, Colors.white, Colors.blue);
  final driverBitmapDescriptorRed = MarkerGenerator(100)
      .createBitmapDescriptorFromIconData(
      Icons.directions_car, Colors.white, Colors.white, const Color.fromRGBO(234, 67, 53, 1.0));
  final passengerBitmapDescriptor = MarkerGenerator(100)
      .createBitmapDescriptorFromIconData(
      Icons.account_circle, Colors.white, Colors.white, Colors.blue);
  final passengerBitmapDescriptorRed = MarkerGenerator(100)
      .createBitmapDescriptorFromIconData(
      Icons.account_circle, Colors.white, Colors.white, const Color.fromRGBO(234, 67, 53, 1.0));
  final homeBitmapDescriptor = MarkerGenerator(100)
      .createBitmapDescriptorFromIconData(
      Icons.place, Colors.blue, Colors.transparent, Colors.transparent);
  final dropBitmapDescriptor = MarkerGenerator(150)
      .createBitmapDescriptorFromIconData(
      Icons.pin_drop, Colors.indigo, Colors.transparent, Colors.transparent);
  Circle? targetCircle;
  LatLngBounds boundFromMarkers() =>
      GeoMath.boundsFromLatLngList(markers.map((e) => e.position).toList());

  void clearAll() {
    //_places.clear();
    markers.removeWhere((element) => element.markerId.value != _homeMarker);
    polylines.clear();
    polygons.clear();
    circles.removeWhere((element) => element.circleId.value != _target);
  }

  void clearTargetSelection() {
    targetCircle = null;
    circles.clear();
  }

  void placeTargetCircle(LatLng point, {double radius = minRadius}) {
    clearAll();
    circles.clear();
    if (radius > maxRadius) radius = maxRadius;
    targetCircle = Circle(
        circleId: const CircleId(_target),
        fillColor: Colors.blue.withOpacity(0.3),
        strokeWidth: 1,
        strokeColor: Colors.blue,
        radius: radius,
        center: point,
        zIndex: 100);
    circles.add(targetCircle!);
  }

  void addHomeMarker(LatLng pos, bool isDriver) async {
    markers.removeWhere((element) => element.markerId.value == _homeMarker);
    markers.add(Marker(
        markerId: const MarkerId(_homeMarker),
        position: pos,
        anchor: const Offset(0.5, 0.5),
        icon: await (isDriver
            ? driverBitmapDescriptorRed
            : passengerBitmapDescriptorRed)));
  }

  Future<void> addDriverMarkers(List<LatLng> pos) async =>
      addUserMarkers(pos, EqUserType.driver);

  Future<void> addPassengerMarkers(List<LatLng> pos) async =>
      addUserMarkers(pos, EqUserType.passenger);

  Future<void> addUserMarkers(List<LatLng> pos, EqUserType type) async {
    final prefix = type == EqUserType.passenger ? 'passenger' : 'driver';
    markers.removeWhere(
        (element) => element.markerId.value.matchAsPrefix(prefix) != null);
    for (int i = 0; i < pos.length; ++i) {
      markers.add(Marker(
          markerId: MarkerId('$prefix$i'),
          position: pos[i],
          anchor: const Offset(0.5, 0.5),
          zIndex: 1,
          icon: await (type == EqUserType.driver
              ? driverBitmapDescriptor
              : passengerBitmapDescriptor)));
    }
  }

  void addTargetMarker(LatLng pos) {
    markers.add(Marker(markerId: const MarkerId('target'), position: pos));
  }

  void addPolygon(LatLng start, LatLng end) {
    final LatLngBounds b = LatLngBounds(southwest: start, northeast: end);

    polygons.add(Polygon(
        polygonId: PolygonId('hash.${polygons.length}'),
        points: [
          LatLng(b.southwest.latitude, b.southwest.longitude),
          LatLng(b.southwest.latitude, b.northeast.longitude),
          LatLng(b.northeast.latitude, b.northeast.longitude),
          LatLng(b.northeast.latitude, b.southwest.longitude),
        ],
        fillColor: Colors.green.withOpacity(0.3),
        strokeWidth: 2));
  }

  void addPolyline(int userId, LatLng start, LatLng end) {
    polylines.add(Polyline(
        polylineId: PolylineId('ride$userId'),
        width: 2,
        geodesic: false,
        color: RandomColor().randomColor(colorBrightness: ColorBrightness.primary),
        points: GeoMath.buildQuadraticBezier(start, end)));
  }

  void setCircleNotFound(LatLng center, double radius) {
    circles.removeWhere((element) => element.circleId.value == _notFound);
    circles.add(Circle(
        circleId: const CircleId(_notFound),
        fillColor: Colors.red.withOpacity(0.2),
        strokeWidth: 1,
        strokeColor: Colors.red,
        radius: radius,
        center: center));
  }

  void addRide(
      int userId, LatLng start, LatLng stop, int radius, double price) {
    markers.addAll([
      Marker(markerId: MarkerId('userFrom$userId'), position: start),
      Marker(
          markerId: MarkerId('userTo$userId'),
          position: stop,
          infoWindow: InfoWindow(title: 'Цена: $price', snippet: '$userId'))
    ]);

    polylines.add(Polyline(
        polylineId: PolylineId('ride$userId'),
        width: 2,
        geodesic: false,
        color: RandomColor().randomColor(colorBrightness: ColorBrightness.dark),
        points: GeoMath.buildQuadraticBezier(start, stop)));

    circles.add(Circle(
        circleId: CircleId('target$userId'),
        fillColor: Colors.purple.withOpacity(0.3),
        strokeWidth: 1,
        strokeColor: Colors.purple,
        radius: radius.toDouble(),
        center: stop));
  }
/*
  void onNewPassengerRide(PassengerRide ride) {
    var c = Circle(
        circleId: const CircleId('ride'),
        fillColor: Colors.purple.withOpacity(0.3),
        strokeWidth: 1,
        strokeColor: Colors.purple,
        radius: ride.endRadius.toDouble(),
        center: GeoMath.latLng(ride.toLoc));
    mapService.circles.clear();
    mapService.circles.add(c);
    if (mapService.targetCircle != null) {
      mapService.circles.add(mapService.targetCircle!);
    }
*/
  /*
  Future<Marker> _markerBuilder(Cluster<MapPlace> cluster) async => Marker(
        markerId: MarkerId(cluster.getId()),
        position: cluster.location,
        onTap: () {
          for (var item in cluster.items) {
            developer.log(item.toString(), name: 'ClusterManagerService');
          }
        },
        icon: await _getMarkerBitmap(cluster.isMultiple ? 125 : 75,
            text: cluster.isMultiple ? cluster.count.toString() : null),
      );

  Future<BitmapDescriptor> _getMarkerBitmap(int size, {String? text}) async {
    final PictureRecorder pictureRecorder = PictureRecorder();
    final Canvas canvas = Canvas(pictureRecorder);
    final Paint paint1 = Paint()..color = Colors.orange;
    final Paint paint2 = Paint()..color = Colors.white;

    canvas.drawCircle(Offset(size / 2, size / 2), size / 2.0, paint1);
    canvas.drawCircle(Offset(size / 2, size / 2), size / 2.2, paint2);
    canvas.drawCircle(Offset(size / 2, size / 2), size / 2.8, paint1);

    if (text != null) {
      TextPainter painter = TextPainter(textDirection: TextDirection.ltr);
      painter.text = TextSpan(
        text: text,
        style: TextStyle(
            fontSize: size / 3,
            color: Colors.white,
            fontWeight: FontWeight.normal),
      );
      painter.layout();
      painter.paint(
        canvas,
        Offset(size / 2 - painter.width / 2, size / 2 - painter.height / 2),
      );
    }

    final img = await pictureRecorder.endRecording().toImage(size, size);
    final data = await img.toByteData(format: ImageByteFormat.png) as ByteData;

    return BitmapDescriptor.fromBytes(data.buffer.asUint8List());
  }
  */
}

/*
  void _showViewportRectanglesDebug(Place place) {
    LatLngBounds _latLngBounds(equitare.Viewport viewport) => LatLngBounds(
      southwest: _latLng(viewport.southwest),
      northeast: _latLng(viewport.northeast));


    polygons.clear();
    var b = _latLngBounds(place.geometry.viewport);

    {
      Polyline p =
          Polyline(polylineId: const PolylineId('asd'), width: 3, points: [
        LatLng(b.southwest.latitude, b.southwest.longitude),
        LatLng(b.southwest.latitude, b.northeast.longitude),
        LatLng(b.northeast.latitude, b.northeast.longitude),
        LatLng(b.northeast.latitude, b.southwest.longitude),
        LatLng(b.southwest.latitude, b.southwest.longitude),
      ]);
      polygons.add(p);
    }
    {
      final placeSize = _placeWidth(place.geometry.viewport);
      b = GeoMath.bounds(_latLng(place.geometry.location), placeSize / 2.0);
      Polyline p = Polyline(
          polylineId: const PolylineId('asd2'),
          width: 3,
          color: Colors.purple,
          points: [
            LatLng(b.southwest.latitude, b.southwest.longitude),
            LatLng(b.southwest.latitude, b.northeast.longitude),
            LatLng(b.northeast.latitude, b.northeast.longitude),
            LatLng(b.northeast.latitude, b.southwest.longitude),
            LatLng(b.southwest.latitude, b.southwest.longitude),
          ]);
      polygons.add(p);
    }
  }
*/

class MarkerGenerator {
  MarkerGenerator(this._markerSize) {
    // calculate marker dimensions
    _circleStrokeWidth = _markerSize / 10.0;
    _circleOffset = _markerSize / 2;
    _outlineCircleWidth = _circleOffset - (_circleStrokeWidth / 2);
    _fillCircleWidth = _markerSize / 2;
    final outlineCircleInnerWidth = _markerSize - (2 * _circleStrokeWidth);
    _iconSize = sqrt(pow(outlineCircleInnerWidth, 2) / 2);
    final rectDiagonal = sqrt(2 * pow(_markerSize, 2));
    final circleDistanceToCorners =
        (rectDiagonal - outlineCircleInnerWidth) / 2;
    _iconOffset = sqrt(pow(circleDistanceToCorners, 2) / 2);
  }

  final int _markerSize;
  late double _circleStrokeWidth;
  late double _circleOffset;
  late double _outlineCircleWidth;
  late double _fillCircleWidth;
  late double _iconSize;
  late double _iconOffset;

  /// Creates a BitmapDescriptor from an IconData
  Future<BitmapDescriptor> createBitmapDescriptorFromIconData(IconData iconData,
      Color iconColor, Color circleColor, Color backgroundColor) async {
    final pictureRecorder = PictureRecorder();
    final canvas = Canvas(pictureRecorder);

    _paintCircleFill(canvas, backgroundColor);
    _paintCircleStroke(canvas, circleColor);
    _paintIcon(canvas, iconColor, iconData);

    final picture = pictureRecorder.endRecording();
    final image =
        await picture.toImage(_markerSize.round(), _markerSize.round());
    final bytes = await image.toByteData(format: ImageByteFormat.png);

    return BitmapDescriptor.fromBytes(bytes!.buffer.asUint8List());
  }

  /// Paints the icon background
  void _paintCircleFill(Canvas canvas, Color color) {
    final paint = Paint()
      ..style = PaintingStyle.fill
      ..color = color;
    canvas.drawCircle(
        Offset(_circleOffset, _circleOffset), _fillCircleWidth, paint);
  }

  /// Paints a circle around the icon
  void _paintCircleStroke(Canvas canvas, Color color) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..color = color
      ..strokeWidth = _circleStrokeWidth;
    canvas.drawCircle(
        Offset(_circleOffset, _circleOffset), _outlineCircleWidth, paint);
  }

  /// Paints the icon
  void _paintIcon(Canvas canvas, Color color, IconData iconData) {
    final textPainter = TextPainter(textDirection: TextDirection.ltr);
    textPainter.text = TextSpan(
        text: String.fromCharCode(iconData.codePoint),
        style: TextStyle(
          letterSpacing: 0.0,
          fontSize: _iconSize,
          fontFamily: iconData.fontFamily,
          package: iconData.fontPackage,
          color: color,
        ));
    textPainter.layout();
    textPainter.paint(canvas, Offset(_iconOffset, _iconOffset));
  }
}
