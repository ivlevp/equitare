import 'package:equitare/src/models/geometry.dart';
import 'package:flutter/widgets.dart';

class Place {
  const Place(
      {required this.id,
      required this.name,
      required this.vicinity,
      required this.geometry,
      required this.type});

  factory Place.fromJson(Map<dynamic, dynamic> parsedJson) => Place(
        id: parsedJson['id'],
        name: parsedJson['name'],
        vicinity: parsedJson['vicinity'],
        geometry: Geometry.fromJson(parsedJson['geometry']),
        type: types[parsedJson['type']] ?? PlaceType.place,
      );

  String get level2Address => vicinity;

  Object toJson() => <String, dynamic>{
        'id': id,
        'name': name,
        'vicinity': vicinity,
        'geometry': geometry.toJson(),
        'type': type.toString().split('.').last
      };

  static final Map<String, PlaceType> types = {
    for (var item in PlaceType.values) item.toString().split('.').last: item
  };

  final String id;
  final String name;
  final String vicinity;
  final Geometry geometry;
  final PlaceType type;
  static const Key scaffoldKey = Key('EquitareScaffoldKey');

}

enum PlaceType {
  place,
  locality,
  // ignore: constant_identifier_names
  bus_station,
  // ignore: constant_identifier_names
  light_rail_station,
  // ignore: constant_identifier_names
  subway_station,
  // ignore: constant_identifier_names
  train_station,
  // ignore: constant_identifier_names
  transit_station,
  airport,
  // ignore: constant_identifier_names
  local_government_office,
  park,
  establishment,
  lodging,
  // ignore: constant_identifier_names
  post_office,
  zoo,
  // ignore: constant_identifier_names
  tourist_attraction,
  // ignore: constant_identifier_names
  point_of_interest,
}
