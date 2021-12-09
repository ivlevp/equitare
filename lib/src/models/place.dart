// ignore_for_file: constant_identifier_names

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
  bus_station,
  light_rail_station,
  subway_station,
  train_station,
  transit_station,
  airport,
  local_government_office,
  police,
  park,
  spa,
  bar,
  school,
  shopping_mall,
  bank,
  cafe,
  restaurant,
  supermarket,
  sport,
  stadium,
  establishment,
  lodging,
  post_office,
  zoo,
  university,
  tourist_attraction,
  point_of_interest,
}
