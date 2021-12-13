import 'dart:convert' as convert;
import 'dart:developer' as developer;

import 'package:equitare/src/models/geometry.dart';
import 'package:equitare/src/models/location.dart';
import 'package:equitare/src/models/place.dart';
import 'package:equitare/src/models/viewport.dart';
import 'package:equitare/src/service/search_service.dart';
import 'package:http/http.dart' as http;

class YandexPlacesService implements SearchService {
  final _key = '513aaedb-6b59-4f11-bf6d-88cb3ab13979';

  @override
  Future<List<Place>> getAutocomplete(String query, Location location) async {
    final queryParameters = {
      'apikey': _key,
      'll':
          '${location.lng.toStringAsFixed(4)},${location.lat.toStringAsFixed(4)}',
      'text': query,
      'lang': 'ru_RU',
    };
    var url = Uri.https('search-maps.yandex.ru', 'v1', queryParameters);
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
    final props = map['properties'];

    return Place(
        id: props['name'],
        name: props['name'],
        vicinity: props['description'],
        geometry: getGeometry(),
        type: PlaceType.locality);
  }

  @override
  Future<Place> getPlace(Place place) => Future.value(place);
}
