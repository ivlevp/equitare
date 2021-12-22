import 'package:equitare/src/models/map_place.dart';
import 'package:equitare/src/service/geo_math.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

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
  //late ClusterManager _clusterManager;
  //final List<MapPlace> _places = [];
  final Set<Circle> circles = {};
  final Set<Marker> markers = {};
  final Set<Polyline> polylines = {};

  void clearAll() {
    //_places.clear();
    markers.removeWhere((element) => element.markerId.value != _homeMarker);
    polylines.clear();
  }

  void addHomeMarker(LatLng pos) {
    markers.add(Marker(markerId: const MarkerId(_homeMarker), position: pos));
  }

  void addTargetMarker(LatLng pos) {
    markers.add(Marker(markerId: const MarkerId('target'), position: pos));
  }

  void addPolyline(LatLng start, LatLng end) {
    polylines.add(Polyline(
        polylineId: const PolylineId('ride'),
        width: 2,
        geodesic: false,
        color: Colors.red,
        points: GeoMath.buildQuadraticBezier(start, end)));
  }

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
