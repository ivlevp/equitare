import 'dart:async';

import 'package:equitare/src/service/google_places_service.dart';
import 'package:equitare/src/service/openstreet_places_service.dart';
import 'package:flutter/material.dart';

import '../models/place.dart';

class SearchBloc extends ChangeNotifier {
  final _searchService = OpenStreetPlacesService();//GooglePlacesService();
  final StreamController<Place> selectedPlace;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  List<Place> suggestions = [];
  List<Place> history = [];

  String query = '';
  String hint = 'Куда?';

  SearchBloc(this.selectedPlace);

  void onQueryChanged(String query) async {
    if (query == this.query || query.trim().isEmpty) return;

    this.query = query;
    _isLoading = true;
    notifyListeners();

    suggestions = await _searchService.getAutocomplete(query);

    _isLoading = false;
    notifyListeners();
  }

  void clear() {
    suggestions = history;
    notifyListeners();
  }

  setSelectedPlace(Place place) async {
    var p = await _searchService.getPlace(place);
    hint = p.vicinity;
    selectedPlace.sink.add(p);
    notifyListeners();
  }

  @override
  void dispose() {
    selectedPlace.close();
    super.dispose();
  }
}
