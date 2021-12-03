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

  factory Place.fromJson(Map<dynamic, dynamic> parsedJson) {
    return Place(
        id: parsedJson['id'],
        name: parsedJson['name'],
        vicinity: parsedJson['vicinity'],
        geometry: Geometry.fromJson(parsedJson['geometry']));
  }

  Object toJson() => <String, dynamic>{
        'id': id,
        'name': name,
        'vicinity': vicinity,
        'geometry': geometry.toJson()
      };

  String get level2Address => vicinity;
}
