import 'package:equitare/src/models/geometry.dart';

import 'place.dart';

class GooglePlaceSearch extends Place {
  const GooglePlaceSearch(
      {required String id,
      required String vicinity,
      required String name,
      required Geometry geometry})
      : super(id: id, vicinity: vicinity, name: name, geometry: geometry);

  factory GooglePlaceSearch.fromAutocomplete(Map<String, dynamic> json) {
    return GooglePlaceSearch(
      geometry: Geometry.empty(),
      id: json['place_id'],
      vicinity: json['description'],
      name: '',
    );
  }

  factory GooglePlaceSearch.fromJson(Map<String, dynamic> json) {
    return GooglePlaceSearch(
      geometry: Geometry.fromJson(json['geometry']),
      id: json['place_id'],
      vicinity: json['vicinity'],
      name: json['formatted_address'],
    );
  }
}
