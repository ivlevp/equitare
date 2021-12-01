import 'dart:async';

import 'package:equitare/src/models/location.dart';
import 'package:equitare/src/models/place.dart';
import 'package:equitare/src/service/google_places_service.dart';
//import 'package:equitare/src/service/openstreet_places_service.dart';
import 'package:flutter/material.dart';

class SearchBloc extends ChangeNotifier {
  final _searchService = GooglePlacesService(); /*OpenStreetPlacesService();*/
  final StreamController<Place> _selectedPlace;
  final Completer<Location> _currentLocation;

  bool isLoading = false;

  List<Place> suggestions = [];
  List<Place> history = [];

  static const _where = 'Куда?';
  String hint = _where;
  String _query = '';

  SearchBloc(this._selectedPlace, this._currentLocation);

  void onQueryChanged(String query) async {
    if (query == _query || query.trim().isEmpty) return;

    _query = query;
    isLoading = true;
    notifyListeners();

    suggestions = await _searchService.getAutocomplete(
        query, await _currentLocation.future);

    isLoading = false;
    notifyListeners();
  }

  setSelectedPlace(Place place) async {
    var p = await _searchService.getPlace(place);
    hint = p.name;
    _selectedPlace.sink.add(p);
    history.removeWhere((element) => element.id == p.id);
    history.insert(0, p);
    if (history.length > 5) history.removeLast();
    suggestions = history;
    notifyListeners();
  }

  void clear() {
    hint = _where;
    suggestions = history;
    notifyListeners();
  }
}
