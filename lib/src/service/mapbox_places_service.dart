import 'dart:convert' as convert;
import 'dart:developer' as developer;

import 'package:equitare/src/models/geometry.dart';
import 'package:equitare/src/models/location.dart';
import 'package:equitare/src/models/place.dart';
import 'package:equitare/src/models/viewport.dart';
import 'package:equitare/src/service/search_service.dart';
import 'package:http/http.dart' as http;

class MapBoxPlacesService implements SearchService {
  final _key =
      'pk.eyJ1IjoiaXZsZXZwIiwiYSI6ImNreDF3dG9jMjBuN3oyd3BhM2F5dWVzcHIifQ.KaKa6l4jBvlcnqc0kwQLHg';

  @override
  Future<List<Place>> getAutocomplete(String query, Location location) async {
    final queryParameters = {
      'access_token': _key,
      'proximity':
          '${location.lng.toStringAsFixed(4)},${location.lat.toStringAsFixed(4)}',
      'country': 'RU',
    };
    var url = Uri.https('api.mapbox.com',
        'geocoding/v5/mapbox.places/$query.json', queryParameters);
    var response = await http.get(url);
    var json = convert.jsonDecode(response.body);
    developer.log(url.toString());
    developer.log(response.body);
    var jsonResults = json['features'] as List;
    // ignore: unnecessary_lambdas
    return jsonResults.map((e) => fromJson(e)).toList();
  }

  Place fromJson(Map<String, dynamic> map) {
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
        id: map['id']?.toString() ?? '',
        name: map['place_name'] ?? '',
        vicinity: map['text'],
        geometry: getGeometry(),
        type: PlaceType.locality);
  }

  @override
  Future<Place> getPlace(Place place) => Future.value(place);
}
