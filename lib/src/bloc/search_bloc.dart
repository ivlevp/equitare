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

  String query = '';
  String hint = 'Куда?';

  SearchBloc(this._selectedPlace, this._currentLocation);

  void onQueryChanged(String query) async {
    if (query == this.query || query.trim().isEmpty) return;

    this.query = query;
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
    notifyListeners();
  }
}
