import 'dart:convert' as convert;
import 'dart:developer' as developer;

import 'package:equitare/src/models/google_place_search.dart';
import 'package:equitare/src/models/location.dart';
import 'package:equitare/src/models/place.dart';
import 'package:equitare/src/service/search_service.dart';
import 'package:http/http.dart' as http;

class GooglePlacesService implements SearchService {
  final key = 'AIzaSyA93PE08sHn6UiDtt0AP8OlcYzPEaW8mnA';

  @override
  Future<List<Place>> getAutocomplete(String query, Location location) async {
    final queryParameters = {
      'key': key,
      'input': query,
      'location':
          '${location.lat.toStringAsFixed(4)},${location.lng.toStringAsFixed(4)}',
      'radius': '1000',
      'language': 'ru',
      'components': 'country:ru',
    };
    var url = Uri.https('maps.googleapis.com',
        '/maps/api/place/autocomplete/json', queryParameters);
    var response = await http.get(url);
    var json = convert.jsonDecode(response.body);
    developer.log(response.body);
    var jsonResults = json['predictions'] as List;
    return jsonResults
        .map((place) => GooglePlaceSearch.fromAutocomplete(place))
        .toList();
  }

  @override
  Future<Place> getPlace(Place place) async {
    final queryParameters = {
      'key': key,
      'place_id': place.id,
      'language': 'ru',
      'fields': 'name,geometry,place_id,vicinity',
    };
    var url = Uri.https(
        'maps.googleapis.com', '/maps/api/place/details/json', queryParameters);
    var response = await http.get(url);
    developer.log(response.body);
    var json = convert.jsonDecode(response.body);
    var jsonResult = json['result'] as Map<String, dynamic>;
    return GooglePlaceSearch.fromJson(jsonResult);
  }
}
