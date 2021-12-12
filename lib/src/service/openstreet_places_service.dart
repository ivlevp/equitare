import 'dart:convert' as convert;
import 'dart:developer' as developer;

import 'package:equitare/src/models/geometry.dart';
import 'package:equitare/src/models/location.dart';
import 'package:equitare/src/models/place.dart';
import 'package:equitare/src/models/viewport.dart';
import 'package:equitare/src/service/search_service.dart';
import 'package:http/http.dart' as http;

class OpenStreetPlacesService implements SearchService {
  @override
  Future<List<Place>> getAutocomplete(String query, Location location) async {
    var url =
        'https://photon.komoot.io/api/?q=$query&lon=${location.lng.round()}&lat=${location.lat.round()}&zoom=12&location_bias_scale=0.1';
    var response = await http.get(Uri.parse(url));
    var json = convert.jsonDecode(response.body);
    developer.log(url.toString());
    developer.log(response.body);
    var jsonResults = json['features'] as List;
    // ignore: unnecessary_lambdas
    return jsonResults.map((dynamic place) => fromJson(place)).toList();
  }

  Place fromJson(Map<String, dynamic> map) {
    final props = map['properties'];
    final geometry = map['geometry'];
    Geometry getGeometry() {
      if (geometry == null) return Geometry.empty();
      final coordinates = geometry['coordinates'];
      if (coordinates == null) return Geometry.empty();
      return Geometry(
          location: Location(lng: coordinates[0], lat: coordinates[1]),
          viewport: Viewport.empty());
    }

    return Place(
        id: props['osm_id']?.toString() ?? '',
        name: props['name'] ?? '',
        vicinity: props['district'] ?? props['county'] ?? props['name'] ?? '',
        geometry: getGeometry(),
        type: PlaceType.locality);
  }

  @override
  Future<Place> getPlace(Place place) => Future.value(place);
}
