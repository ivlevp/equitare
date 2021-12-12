import 'dart:convert' as convert;
import 'dart:developer' as developer;

import 'package:equitare/src/models/geometry.dart';
import 'package:equitare/src/models/location.dart';
import 'package:equitare/src/models/place.dart';
import 'package:equitare/src/models/viewport.dart';
import 'package:equitare/src/service/search_service.dart';
import 'package:http/http.dart' as http;

class DadataPlacesService implements SearchService {
  final _key = '895590281d3c9f1110ebc7725ccae0b60434d628';

  @override
  Future<List<Place>> getAutocomplete(String query, Location location) async {
    final headers = {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      'Authorization': 'Token $_key',
    };
    final body = {
      'query': query,
      'count': 7,
      'locations_boost': [
        {'kladr_id': '77'}
      ]
    };
    var url = Uri.https(
        'suggestions.dadata.ru', 'suggestions/api/4_1/rs/suggest/address');
    var response =
        await http.post(url, body: convert.jsonEncode(body), headers: headers);
    var json = convert.jsonDecode(response.body);
    developer.log(url.toString());
    developer.log(response.body);
    var jsonResults = json['suggestions'] as List;
    // ignore: unnecessary_lambdas
    return jsonResults.map((dynamic place) => fromJson(place)).toList();
  }

  Place fromJson(Map<String, dynamic> map) {
    final props = map['data'];
    Geometry getGeometry() {
      final lat = props['geo_lat'];
      final lng = props['geo_lon'];
      if (lat == null || lng == null) return Geometry.empty();
      return Geometry(
          location: Location(lat: double.parse(lat), lng: double.parse(lng)),
          viewport: Viewport.empty());
    }

    return Place(
        id: map['value'] ?? '',
        name: map['value'] ?? '',
        vicinity: props['region_with_type'] ??
            props['city'] ??
            props['country'] ??
            '',
        geometry: getGeometry(),
        type: PlaceType.locality);
  }

  @override
  Future<Place> getPlace(Place place) => Future.value(place);
}
