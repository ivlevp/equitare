import 'dart:convert' as convert;

import 'package:equitare/src/models/google_place_search.dart';
import 'package:equitare/src/models/place.dart';
import 'package:equitare/src/service/search_service.dart';
import 'package:http/http.dart' as http;

class GooglePlacesService implements SearchService {
  final key = 'AIzaSyA93PE08sHn6UiDtt0AP8OlcYzPEaW8mnA';

  @override
  Future<List<Place>> getAutocomplete(String query) async {
    var url =
        'https://maps.googleapis.com/maps/api/place/autocomplete/json?language=ru&key=$key&input=$query';
    var response = await http.get(Uri.parse(url));
    var json = convert.jsonDecode(response.body);
    var jsonResults = json['predictions'] as List;
    return jsonResults
        .map((place) => GooglePlaceSearch.fromAutocomplete(place))
        .toList();
  }

  @override
  Future<Place> getPlace(Place place) async {
    var url =
        'https://maps.googleapis.com/maps/api/place/details/json?language=ru&key=$key&place_id=${place.id}';
    var response = await http.get(Uri.parse(url));
    var json = convert.jsonDecode(response.body);
    var jsonResult = json['result'] as Map<String, dynamic>;
    return GooglePlaceSearch.fromJson(jsonResult);
  }
}
