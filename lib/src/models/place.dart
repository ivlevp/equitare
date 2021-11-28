import 'package:equitare/src/models/geometry.dart';

class Place {
  final String id;
  final String name;
  final String vicinity;
  final Geometry geometry;

  const Place(
      {required this.id,
      required this.name,
      required this.vicinity,
      required this.geometry});

  String get level2Address => vicinity;
}
