import 'package:equitare/src/models/geometry.dart';

import 'place.dart';

class GooglePlace extends Place {
  const GooglePlace(
      {required String id,
      required String vicinity,
      required String name,
      required Geometry geometry,
      required PlaceType type})
      : super(
            id: id,
            vicinity: vicinity,
            name: name,
            geometry: geometry,
            type: type);

  factory GooglePlace.fromJson(Map<String, dynamic> json) => GooglePlace(
      geometry: Geometry.fromJson(json['geometry']),
      id: json['place_id'],
      vicinity: json['vicinity'],
      name: json['name'],
      type: placeType(json['types']));

  static GooglePlace fromAutocomplete(Map<String, dynamic> json) =>
      GooglePlace(
          geometry: Geometry.empty(),
          id: json['place_id'],
          name: json['structured_formatting']['main_text'],
          vicinity: json['structured_formatting']['secondary_text'],
          type: placeType(json['types']));


  static PlaceType placeType(dynamic types) {
    var type = PlaceType.place;

    for (final t in types) {
      var v = Place.types[t];
      if (v != null) {
        return v;
      }
    }
    return type;
  }
}
