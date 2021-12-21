import 'package:google_maps_cluster_manager/google_maps_cluster_manager.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class MapPlace with ClusterItem {
  MapPlace({required this.name, required this.latLng, this.isClosed = false});

  @override
  String toString() => 'Place $name (closed : $isClosed) (geohash : $geohash)';

  @override
  LatLng get location => latLng;

  final String name;
  final bool isClosed;
  final LatLng latLng;
}
